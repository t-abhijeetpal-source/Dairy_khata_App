import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {
  createDeliveryMessage,
  shiftLabelHindi,
  formatRupeesHindi,
} from "./hindiMessages";

describe("hindiMessages", () => {
  it("formats create delivery message", () => {
    const msg = createDeliveryMessage("Ramesh Kumar", "morning", 2);
    assert.match(msg, /Ramesh Kumar/);
    assert.match(msg, /सुबह/);
    assert.match(msg, /2/);
  });

  it("formats shift labels", () => {
    assert.equal(shiftLabelHindi("morning"), "सुबह");
    assert.equal(shiftLabelHindi("evening"), "शाम");
  });

  it("formats rupees", () => {
    assert.match(formatRupeesHindi(3250), /3250/);
  });
});
