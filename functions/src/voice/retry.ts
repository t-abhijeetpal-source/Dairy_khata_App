export function isRetryableError(err: unknown): boolean {
  if (!err || typeof err !== "object") return false;
  const e = err as {status?: number; code?: string; message?: string};
  if (e.status === 429 || e.status === 500 || e.status === 503) return true;
  if (e.code === "ECONNRESET" || e.code === "ETIMEDOUT") return true;
  const msg = (e.message ?? "").toLowerCase();
  return msg.includes("rate") || msg.includes("quota") || msg.includes("unavailable");
}

export async function withRetry<T>(
  fn: () => Promise<T>,
  maxAttempts = 3,
  baseDelayMs = 400,
): Promise<T> {
  let lastError: unknown;
  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      return await fn();
    } catch (err) {
      lastError = err;
      if (attempt >= maxAttempts || !isRetryableError(err)) {
        throw err;
      }
      const delay = baseDelayMs * Math.pow(2, attempt - 1);
      await new Promise((r) => setTimeout(r, delay));
    }
  }
  throw lastError;
}
