import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {parseQuantityFromTranscript, formatLitersHindi} from "./quantity";

describe("parseQuantityFromTranscript", () => {
  it("parses आधा लीटर as 0.5", () => {
    assert.equal(parseQuantityFromTranscript("आधा लीटर दूध"), 0.5);
  });

  it("parses डेढ़ लीटर as 1.5", () => {
    assert.equal(parseQuantityFromTranscript("डेढ़ लीटर"), 1.5);
  });

  it("parses साढ़े 2 लीटर as 2.5", () => {
    assert.equal(parseQuantityFromTranscript("साढ़े 2 लीटर"), 2.5);
  });

  it("parses ढाई लीटर as 2.5", () => {
    assert.equal(parseQuantityFromTranscript("ढाई लीटर"), 2.5);
  });

  it("parses numeric liters", () => {
    assert.equal(parseQuantityFromTranscript("2 लीटर दूध"), 2);
  });

  it("parses '1 kilo' as 1", () => {
    assert.equal(parseQuantityFromTranscript("suresh ka 1 kilo dudh gya"), 1);
  });

  it("parses Devanagari किलो", () => {
    assert.equal(parseQuantityFromTranscript("सुरेश को 2 किलो दूध"), 2);
  });

  it("parses kg abbreviation", () => {
    assert.equal(parseQuantityFromTranscript("ramesh 3 kg"), 3);
  });

  it("parses a bare number as a last resort", () => {
    assert.equal(parseQuantityFromTranscript("सुरेश को 2 दूध"), 2);
  });

  it("returns null when no quantity", () => {
    assert.equal(parseQuantityFromTranscript("रमेश को दूध"), null);
  });
});

describe("formatLitersHindi", () => {
  it("formats half liter", () => {
    assert.equal(formatLitersHindi(0.5), "आधा लीटर");
  });

  it("formats integer liters", () => {
    assert.equal(formatLitersHindi(2), "2 लीटर");
  });
});
