import { encodeBase64 } from 'https://deno.land/std@0.224.0/encoding/base64.ts';

export type GeminiLectureResult = {
  transcript: string;
  summary: string;
  bulletPoints: string[];
  keyConcepts: string[];
};

export async function processWithGemini(
  audioBytes: Uint8Array,
  mimeType: string,
  apiKey: string,
): Promise<GeminiLectureResult> {
  const model = 'gemini-2.0-flash';
  // Never use String.fromCharCode(...bytes) — huge spreads exceed call stack limits.
  const base64Audio = encodeBase64(audioBytes);

  const response = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        generationConfig: {
          temperature: 0.2,
          responseMimeType: 'application/json',
        },
        contents: [
          {
            role: 'user',
            parts: [
              { text: 'Transcribe this lecture audio and return JSON keys: transcript, summary, bulletPoints, keyConcepts.' },
              {
                inlineData: {
                  mimeType,
                  data: base64Audio,
                },
              },
            ],
          },
        ],
      }),
    },
  );

  if (!response.ok) {
    throw new Error(`Gemini request failed: ${await response.text()}`);
  }

  const payload = await response.json();
  const raw = payload?.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!raw) {
    throw new Error('Gemini returned empty content.');
  }

  const parsed = JSON.parse(raw);
  return {
    transcript: String(parsed.transcript ?? ''),
    summary: String(parsed.summary ?? ''),
    bulletPoints: Array.isArray(parsed.bulletPoints) ? parsed.bulletPoints.map(String) : [],
    keyConcepts: Array.isArray(parsed.keyConcepts) ? parsed.keyConcepts.map(String) : [],
  };
}
