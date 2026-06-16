import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {buildSystemPrompt, buildUserPrompt} from "./prompt";

describe("prompt", () => {
  it("builds system prompt with actions", () => {
    const prompt = buildSystemPrompt();
    assert.match(prompt, /CREATE_DELIVERY/);
    assert.match(prompt, /PENDING_PAYMENTS/);
  });

  it("builds user prompt with customers", () => {
    const prompt = buildUserPrompt(
      "रमेश को 2 लीटर",
      [{id: "1", name: "Ramesh Kumar", shift: "morning"}],
      "2026-06-07",
      "morning",
    );
    assert.match(prompt, /Ramesh Kumar/);
    assert.match(prompt, /रमेश/);
  });
});
