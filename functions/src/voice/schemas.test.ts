import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {GeminiIntentSchema, ProcessVoiceRequestSchema} from "./schemas";

describe("GeminiIntentSchema", () => {
  it("accepts CREATE_DELIVERY", () => {
    const parsed = GeminiIntentSchema.parse({
      action: "CREATE_DELIVERY",
      customer: "Ramesh",
      shift: "morning",
      quantity: 2,
    });
    assert.equal(parsed.action, "CREATE_DELIVERY");
  });

  it("rejects malformed JSON", () => {
    assert.throws(() => GeminiIntentSchema.parse({action: "CREATE_DELIVERY"}));
  });

  it("accepts PENDING_PAYMENTS", () => {
    const parsed = GeminiIntentSchema.parse({action: "PENDING_PAYMENTS"});
    assert.equal(parsed.action, "PENDING_PAYMENTS");
  });
});

describe("ProcessVoiceRequestSchema", () => {
  it("accepts valid request", () => {
    const parsed = ProcessVoiceRequestSchema.parse({
      transcript: "रमेश को 2 लीटर",
      contextDate: "2026-06-07",
      contextShift: "morning",
    });
    assert.equal(parsed.contextDate, "2026-06-07");
  });

  it("rejects invalid date", () => {
    assert.throws(() =>
      ProcessVoiceRequestSchema.parse({
        transcript: "test",
        contextDate: "07-06-2026",
      }),
    );
  });
});
