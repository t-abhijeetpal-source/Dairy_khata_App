import {describe, it} from "node:test";
import assert from "node:assert/strict";

describe("index exports", () => {
  it("exports processVoiceCommand", async () => {
    const mod = await import("./index");
    assert.equal(typeof mod.processVoiceCommand, "function");
  });
});
