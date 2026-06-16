import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {isRetryableError, withRetry} from "./retry";

describe("isRetryableError", () => {
  it("detects 429 as retryable", () => {
    assert.equal(isRetryableError({status: 429}), true);
  });

  it("detects non-retryable errors", () => {
    assert.equal(isRetryableError({status: 400}), false);
  });
});

describe("withRetry", () => {
  it("succeeds on first attempt", async () => {
    const result = await withRetry(async () => 42);
    assert.equal(result, 42);
  });

  it("retries then succeeds", async () => {
    let attempts = 0;
    const result = await withRetry(async () => {
      attempts++;
      if (attempts < 2) throw {status: 503};
      return "ok";
    });
    assert.equal(result, "ok");
    assert.equal(attempts, 2);
  });
});
