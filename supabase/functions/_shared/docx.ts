export function buildDocxBuffer(input: {
  title: string;
  transcript: string;
  summary: string;
  bulletPoints: string[];
  keyConcepts: string[];
}): Uint8Array {
  // Template helper: replace with a robust DOCX builder package in production.
  const content = [
    `Title: ${input.title}`,
    '',
    'Summary',
    input.summary,
    '',
    'Bullet Points',
    ...input.bulletPoints.map((item) => `- ${item}`),
    '',
    'Key Concepts',
    ...input.keyConcepts.map((item) => `- ${item}`),
    '',
    'Transcript',
    input.transcript,
  ].join('\n');

  return new TextEncoder().encode(content);
}
