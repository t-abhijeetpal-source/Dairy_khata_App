import {describe, it} from "node:test";
import assert from "node:assert/strict";
import {matchCustomer} from "./customerMatcher";

const customers = [
  {id: "1", name: "Ramesh Kumar", shift: "morning"},
  {id: "2", name: "Suresh Yadav", shift: "evening"},
  {id: "3", name: "Mohan Singh", shift: "morning"},
];

describe("matchCustomer", () => {
  it("resolves Ramesh to Ramesh Kumar", () => {
    const result = matchCustomer("Ramesh", undefined, customers);
    assert.equal(result.kind, "resolved");
    if (result.kind === "resolved") {
      assert.equal(result.customer.name, "Ramesh Kumar");
    }
  });

  it("resolves Hindi रमेश to Ramesh Kumar when devanagari map matches", () => {
    const result = matchCustomer("रमेश को दूध", undefined, customers);
    assert.equal(result.kind, "resolved");
    if (result.kind === "resolved") {
      assert.equal(result.customer.name, "Ramesh Kumar");
    }
  });

  it("resolves by customerId", () => {
    const result = matchCustomer(undefined, "2", customers);
    assert.equal(result.kind, "resolved");
    if (result.kind === "resolved") {
      assert.equal(result.customer.id, "2");
    }
  });

  it("returns ambiguous for similar Suresh matches", () => {
    const ambiguousList = [
      {id: "a", name: "Suresh Kumar", shift: "morning"},
      {id: "b", name: "Suresh Yadav", shift: "evening"},
    ];
    const result = matchCustomer("Suresh", undefined, ambiguousList);
    assert.equal(result.kind, "ambiguous");
  });

  it("returns not_found for unknown name", () => {
    const result = matchCustomer("Unknown Person", undefined, customers);
    assert.equal(result.kind, "not_found");
  });

  it("falls back to name match when customerId is invalid", () => {
    const result = matchCustomer("Ramesh", "does-not-exist", customers);
    assert.equal(result.kind, "resolved");
    if (result.kind === "resolved") {
      assert.equal(result.customer.name, "Ramesh Kumar");
    }
  });
});
