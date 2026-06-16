import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {logInfo, logError} from "./logger";

describe("logger", () => {
  it("exports log functions", () => {
    assert.equal(typeof logInfo, "function");
    assert.equal(typeof logError, "function");
  });
});
