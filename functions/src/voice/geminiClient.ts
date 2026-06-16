import {GoogleGenerativeAI} from "@google/generative-ai";
import {withRetry} from "./retry";
import {buildSystemPrompt, buildUserPrompt, buildJsonFixPrompt} from "./prompt";
import {GeminiIntentSchema, type GeminiIntent} from "./schemas";
import type {StoredCustomer} from "./customerMatcher";
import {parseQuantityFromTranscript} from "./quantity";
import {logError} from "./logger";

export function extractJsonFromText(text: string): Record<string, unknown> {
  const trimmed = text.trim();
  const fenced = trimmed.match(/```(?:json)?\s*([\s\S]*?)```/i);
  const candidate = fenced ? fenced[1].trim() : trimmed;
  const start = candidate.indexOf("{");
  const end = candidate.lastIndexOf("}");
  if (start < 0 || end < 0) {
    throw new Error("No JSON object in Gemini response");
  }
  return JSON.parse(candidate.slice(start, end + 1)) as Record<string, unknown>;
}

function enrichIntentFromTranscript(
  intent: GeminiIntent,
  transcript: string,
): GeminiIntent {
  if (intent.action === "CREATE_DELIVERY" && (!intent.quantity || intent.quantity <= 0)) {
    const q = parseQuantityFromTranscript(transcript);
    if (q) return {...intent, quantity: q};
  }
  if (intent.action === "UPDATE_DELIVERY" && (!intent.newQuantity || intent.newQuantity <= 0)) {
    const q = parseQuantityFromTranscript(transcript);
    if (q) return {...intent, newQuantity: q};
  }
  return intent;
}

export async function parseVoiceIntent(
  apiKey: string,
  transcript: string,
  customers: StoredCustomer[],
  contextDate: string,
  contextShift?: string,
): Promise<GeminiIntent> {
  const genAI = new GoogleGenerativeAI(apiKey);
  const model = genAI.getGenerativeModel({
    model: "gemini-2.0-flash",
    generationConfig: {
      temperature: 0.1,
      responseMimeType: "application/json",
    },
  });

  const system = buildSystemPrompt();
  const user = buildUserPrompt(transcript, customers, contextDate, contextShift);

  const callGemini = async (prompt: string): Promise<string> => {
    const result = await withRetry(async () => {
      const response = await model.generateContent(`${system}\n\n${prompt}`);
      return response.response.text();
    });
    return result;
  };

  let raw = await callGemini(user);
  try {
    const json = extractJsonFromText(raw);
    const parsed = GeminiIntentSchema.parse(json);
    return enrichIntentFromTranscript(parsed, transcript);
  } catch (firstErr) {
    logError("Gemini parse failed, retrying fix", {raw, err: String(firstErr)});
    raw = await callGemini(buildJsonFixPrompt(raw));
    const json = extractJsonFromText(raw);
    const parsed = GeminiIntentSchema.parse(json);
    return enrichIntentFromTranscript(parsed, transcript);
  }
}
