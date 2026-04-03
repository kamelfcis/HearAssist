import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.57.4';

import { buildDocxBuffer } from '../_shared/docx.ts';
import { processWithGemini } from '../_shared/gemini.ts';

const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
const supabaseServiceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const geminiApiKey = Deno.env.get('GEMINI_API_KEY')!;

const admin = createClient(supabaseUrl, supabaseServiceRoleKey);

Deno.serve(async (req) => {
  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405 });
  }

  const { lectureId } = await req.json();
  if (!lectureId) {
    return new Response('Missing lectureId', { status: 400 });
  }

  const markFailed = async (reason: string) => {
    await admin
      .from('lectures')
      .update({ status: 'failed', error_message: reason })
      .eq('id', lectureId);
  };

  try {
    const { data: lecture, error: lectureError } = await admin
      .from('lectures')
      .select('*')
      .eq('id', lectureId)
      .single();

    if (lectureError || !lecture) {
      throw new Error(`Lecture not found: ${lectureError?.message ?? 'unknown'}`);
    }

    if (!lecture.audio_url || lecture.status === 'draft') {
      return Response.json(
        { ok: false, error: 'Lecture has no audio yet (draft or missing file).' },
        { status: 400 },
      );
    }

    const audioPath = String(lecture.audio_url).replace('lectures/', '');
    const { data: signedAudio, error: audioUrlError } = await admin.storage
      .from('lectures')
      .createSignedUrl(audioPath, 60 * 20);

    if (audioUrlError || !signedAudio) {
      throw new Error(`Could not read audio: ${audioUrlError?.message ?? 'unknown'}`);
    }

    const audioResponse = await fetch(signedAudio.signedUrl);
    if (!audioResponse.ok) {
      throw new Error(`Audio download failed: ${audioResponse.statusText}`);
    }

    const audioBuffer = new Uint8Array(await audioResponse.arrayBuffer());
    const geminiResult = await processWithGemini(audioBuffer, 'audio/mpeg', geminiApiKey);

    const docxBytes = buildDocxBuffer({
      title: lecture.title,
      transcript: geminiResult.transcript,
      summary: geminiResult.summary,
      bulletPoints: geminiResult.bulletPoints,
      keyConcepts: geminiResult.keyConcepts,
    });

    const docxPath = `${lecture.user_id}/${lecture.id}.docx`;
    const { error: uploadError } = await admin.storage.from('lectures').upload(
      docxPath,
      docxBytes,
      {
        contentType:
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        upsert: true,
      },
    );

    if (uploadError) {
      throw new Error(`DOCX upload failed: ${uploadError.message}`);
    }

    const { data: signedDocx } = await admin.storage
      .from('lectures')
      .createSignedUrl(docxPath, 60 * 60 * 24 * 7);

    await admin
      .from('lectures')
      .update({
        transcript: geminiResult.transcript,
        summary: geminiResult.summary,
        bullet_points: geminiResult.bulletPoints,
        key_concepts: geminiResult.keyConcepts,
        word_url: signedDocx?.signedUrl,
        status: 'completed',
        error_message: null,
      })
      .eq('id', lecture.id);

    return Response.json({ ok: true, lectureId });
  } catch (error) {
    await markFailed(error instanceof Error ? error.message : 'Unknown processing error');
    return Response.json({ ok: false, error: String(error) }, { status: 500 });
  }
});
