import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {extractJsonFromText} from "./geminiClient";

describe("extractJsonFromText", () => {
  it("extracts JSON from fenced block", () => {
    const text = '```json\n{"action":"TODAY_SUMMARY"}\n```';
    const json = extractJsonFromText(text);
    assert.equal(json.action, "TODAY_SUMMARY");
  });

  it("extracts raw JSON object", () => {
    const text = '{"action":"PENDING_PAYMENTS"}';
    const json = extractJsonFromText(text);
    assert.equal(json.action, "PENDING_PAYMENTS");
  });
});
