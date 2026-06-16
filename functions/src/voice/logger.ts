import * as functions from "firebase-functions";
import {getFirestore, FieldValue} from "firebase-admin/firestore";

export function logInfo(message: string, data?: Record<string, unknown>): void {
  functions.logger.info(message, data ?? {});
}

export function logError(message: string, data?: Record<string, unknown>): void {
  functions.logger.error(message, data ?? {});
}

export async function writeVoiceCommandLog(
  uid: string,
  payload: {
    transcript: string;
    parsedAction: string | null;
    status: string;
    customerId?: string | null;
    errorCode?: string | null;
    latencyMs: number;
  },
): Promise<void> {
  try {
    const db = getFirestore();
    await db.collection("users").doc(uid).collection("voice_command_logs").add({
      created_at: new Date().toISOString(),
      transcript: payload.transcript,
      parsed_action: payload.parsedAction,
      status: payload.status,
      customer_id: payload.customerId ?? null,
      error_code: payload.errorCode ?? null,
      latency_ms: payload.latencyMs,
    });
  } catch (err) {
    logError("Failed to write voice_command_log", {err: String(err)});
  }
}

export async function checkRateLimit(uid: string, maxPerHour = 30): Promise<boolean> {
  const db = getFirestore();
  const ref = db.collection("users").doc(uid).collection("voice_rate_limits").doc("hourly");
  const now = Date.now();
  const hourKey = new Date(now).toISOString().slice(0, 13);

  return db.runTransaction(async (txn) => {
    const snap = await txn.get(ref);
    const data = snap.data();
    if (!data || data.hour_key !== hourKey) {
      txn.set(ref, {hour_key: hourKey, count: 1, updated_at: FieldValue.serverTimestamp()});
      return true;
    }
    const count = (data.count as number) ?? 0;
    if (count >= maxPerHour) return false;
    txn.update(ref, {count: count + 1, updated_at: FieldValue.serverTimestamp()});
    return true;
  });
}
