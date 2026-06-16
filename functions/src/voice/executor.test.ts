import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {deliveryDocId, roundRupees, monthRange} from "./executor";

describe("executor helpers", () => {
  it("builds delivery doc id", () => {
    assert.equal(deliveryDocId("abc", "2026-06-07"), "abc__2026-06-07");
  });

  it("rounds rupees", () => {
    assert.equal(roundRupees(10.456), 10.46);
  });

  it("returns month range", () => {
    const range = monthRange("2026-06-07");
    assert.equal(range.start, "2026-06-01");
    assert.equal(range.end, "2026-06-07");
  });
});
