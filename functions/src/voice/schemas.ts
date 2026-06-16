import {z} from "zod";

export const ShiftSchema = z.enum(["morning", "evening", "both"]);

export const GeminiIntentSchema = z.discriminatedUnion("action", [
  z.object({
    action: z.literal("CREATE_DELIVERY"),
    customer: z.string().optional(),
    customerId: z.string().optional(),
    shift: ShiftSchema.optional(),
    quantity: z.number().positive(),
  }),
  z.object({
    action: z.literal("UPDATE_DELIVERY"),
    customer: z.string().optional(),
    customerId: z.string().optional(),
    shift: ShiftSchema.optional(),
    newQuantity: z.number().positive(),
  }),
  z.object({
    action: z.literal("DELETE_DELIVERY"),
    customer: z.string().optional(),
    customerId: z.string().optional(),
    date: z.string().optional(),
  }),
  z.object({
    action: z.literal("GET_BILL"),
    customer: z.string().optional(),
    customerId: z.string().optional(),
  }),
  z.object({
    action: z.literal("PENDING_PAYMENTS"),
  }),
  z.object({
    action: z.literal("TODAY_SUMMARY"),
  }),
  z.object({
    action: z.literal("MONTHLY_SUMMARY"),
  }),
]);

export type GeminiIntent = z.infer<typeof GeminiIntentSchema>;

export const ProcessVoiceRequestSchema = z.object({
  transcript: z.string().min(1).max(500),
  contextDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  contextShift: z.enum(["morning", "evening"]).optional(),
  customerId: z.string().optional(),
  locale: z.enum(["hi", "en"]).optional(),
});

export type ProcessVoiceRequest = z.infer<typeof ProcessVoiceRequestSchema>;

export interface CustomerCandidate {
  id: string;
  name: string;
  shift: string;
}

export type VoiceCommandResponse =
  | {
      status: "OK";
      action: string;
      data: Record<string, unknown>;
      hindiMessage: string;
      refreshDeliveries: boolean;
    }
  | {
      status: "AMBIGUOUS_CUSTOMER";
      candidates: CustomerCandidate[];
      hindiMessage: string;
    }
  | {
      status: "ERROR";
      errorCode: string;
      hindiMessage: string;
    };
