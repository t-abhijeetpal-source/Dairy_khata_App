import {defineSecret} from "firebase-functions/params";
import {onCall, HttpsError} from "firebase-functions/v2/https";
import {initializeApp} from "firebase-admin/app";
import {parseVoiceIntent} from "./geminiClient";
import {matchCustomer} from "./customerMatcher";
import {executeIntent, loadCustomers} from "./executor";
import {
  ProcessVoiceRequestSchema,
  type VoiceCommandResponse,
} from "./schemas";
import {
  checkRateLimit,
  logError,
  logInfo,
  writeVoiceCommandLog,
} from "./logger";

initializeApp();

const geminiApiKey = defineSecret("GEMINI_API_KEY");

export const processVoiceCommand = onCall(
  {
    secrets: [geminiApiKey],
    region: "asia-south1",
    timeoutSeconds: 60,
    memory: "256MiB",
  },
  async (request): Promise<VoiceCommandResponse> => {
    const start = Date.now();
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "साइन इन आवश्यक है");
    }

    const parsed = ProcessVoiceRequestSchema.safeParse(request.data);
    if (!parsed.success) {
      throw new HttpsError("invalid-argument", "अमान्य अनुरोध");
    }
    const {transcript, contextDate, contextShift, customerId} = parsed.data;

    const allowed = await checkRateLimit(uid);
    if (!allowed) {
      const response: VoiceCommandResponse = {
        status: "ERROR",
        errorCode: "RATE_LIMIT",
        hindiMessage: "बहुत अधिक आवाज़ कमांड। कृपया थोड़ी देर बाद प्रयास करें।",
      };
      await writeVoiceCommandLog(uid, {
        transcript,
        parsedAction: null,
        status: "rate_limited",
        latencyMs: Date.now() - start,
      });
      return response;
    }

    let parsedAction: string | null = null;
    try {
      const customers = await loadCustomers(uid);
      const storedCustomers = customers.map((c) => ({
        id: c.id,
        name: c.name,
        shift: c.shift,
      }));

      const apiKey = geminiApiKey.value();
      if (!apiKey) {
        throw new HttpsError("failed-precondition", "Gemini API key not configured");
      }

      const intent = await parseVoiceIntent(
        apiKey,
        transcript,
        storedCustomers,
        contextDate,
        contextShift,
      );
      parsedAction = intent.action;

      const needsCustomer =
        intent.action !== "PENDING_PAYMENTS" &&
        intent.action !== "TODAY_SUMMARY" &&
        intent.action !== "MONTHLY_SUMMARY";

      if (needsCustomer) {
        const match = matchCustomer(
          "customer" in intent ? intent.customer : undefined,
          customerId ?? ("customerId" in intent ? intent.customerId : undefined),
          storedCustomers,
        );

        if (match.kind === "ambiguous") {
          const response: VoiceCommandResponse = {
            status: "AMBIGUOUS_CUSTOMER",
            candidates: match.candidates,
            hindiMessage: "कृपया ग्राहक चुनें",
          };
          await writeVoiceCommandLog(uid, {
            transcript,
            parsedAction,
            status: "ambiguous",
            latencyMs: Date.now() - start,
          });
          return response;
        }

        if (match.kind === "not_found") {
          const response: VoiceCommandResponse = {
            status: "ERROR",
            errorCode: "CUSTOMER_NOT_FOUND",
            hindiMessage: "ग्राहक नहीं मिला। कृपया नाम दोहराएँ।",
          };
          await writeVoiceCommandLog(uid, {
            transcript,
            parsedAction,
            status: "error",
            errorCode: "CUSTOMER_NOT_FOUND",
            latencyMs: Date.now() - start,
          });
          return response;
        }

        const fullCustomer = customers.find((c) => c.id === match.customer.id);
        if (!fullCustomer) {
          throw new HttpsError("internal", "Customer load failed");
        }

        const result = await executeIntent(uid, intent, fullCustomer, contextDate);
        await writeVoiceCommandLog(uid, {
          transcript,
          parsedAction,
          status: result.status === "OK" ? "success" : "error",
          customerId: match.customer.id,
          errorCode: result.status === "ERROR" ? result.errorCode : null,
          latencyMs: Date.now() - start,
        });
        logInfo("Voice command executed", {uid, action: parsedAction, status: result.status});
        return result;
      }

      const dummyCustomer = customers[0] ?? {
        id: "",
        name: "",
        shift: "morning",
        ledgerBalance: 0,
        ratePerLitre: 0,
      };
      const result = await executeIntent(uid, intent, dummyCustomer, contextDate);
      await writeVoiceCommandLog(uid, {
        transcript,
        parsedAction,
        status: result.status === "OK" ? "success" : "error",
        latencyMs: Date.now() - start,
      });
      logInfo("Voice query executed", {uid, action: parsedAction});
      return result;
    } catch (err) {
      logError("processVoiceCommand failed", {uid, err: String(err)});
      await writeVoiceCommandLog(uid, {
        transcript,
        parsedAction,
        status: "error",
        errorCode: "INTERNAL",
        latencyMs: Date.now() - start,
      });
      if (err instanceof HttpsError) throw err;
      return {
        status: "ERROR",
        errorCode: "INTERNAL",
        hindiMessage: "कुछ गलत हो गया। कृपया पुनः प्रयास करें।",
      };
    }
  },
);
