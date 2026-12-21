import { env } from '../../config/env.config';

/**
 * Minimal Gemini JSON helper. Tries the configured model first, then backups, with one quick
 * retry on overload (503) / rate limit (429). Throws if nothing works so callers can fall back.
 */
export async function geminiJson<T>(opts: {
  system: string;
  prompt: string;
  schema: Record<string, unknown>;
  temperature?: number;
  timeoutMs?: number;
}): Promise<T> {
  if (!env.GEMINI_API_KEY) throw new Error('GEMINI_API_KEY not set');

  const body = JSON.stringify({
    systemInstruction: { parts: [{ text: opts.system }] },
    contents: [{ role: 'user', parts: [{ text: opts.prompt }] }],
    generationConfig: {
      temperature: opts.temperature ?? 0.8,
      maxOutputTokens: 4096,
      responseMimeType: 'application/json',
      responseSchema: opts.schema,
    },
  });

  const models = [env.GEMINI_MODEL, 'gemini-3-flash-preview', 'gemini-3.5-flash'].filter((m, i, a) => a.indexOf(m) === i);
  let lastErr = '';
  for (const model of models) {
    for (let attempt = 0; attempt < 2; attempt++) {
      const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'x-goog-api-key': env.GEMINI_API_KEY },
        signal: AbortSignal.timeout(opts.timeoutMs ?? 12000),
        body,
      }).catch((e: Error) => {
        lastErr = `Gemini ${model}: ${e.message}`;
        return null;
      });
      if (!res) break;
      if (res.ok) {
        const data: any = await res.json();
        const text = data?.candidates?.[0]?.content?.parts?.map((p: any) => p.text || '').join('');
        if (!text) throw new Error('Empty Gemini response');
        return JSON.parse(text) as T;
      }
      lastErr = `Gemini ${model} HTTP ${res.status}`;
      if (res.status !== 503 && res.status !== 429) break;
      await new Promise((r) => setTimeout(r, 600));
    }
  }
  throw new Error(lastErr || 'Gemini failed');
}
