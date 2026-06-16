import type {CustomerCandidate} from "./schemas";

export interface StoredCustomer {
  id: string;
  name: string;
  shift: string;
}

/** Spoken Devanagari fragment → Latin first-name key. */
const DEVANAGARI_FIRST_NAMES: Record<string, string> = {
  "रमेश": "ramesh",
  "सुरेश": "suresh",
  "मोहन": "mohan",
  "राजेश": "rajesh",
  "प्रिया": "priya",
  "सुनील": "sunil",
  "अमित": "amit",
  "विजय": "vijay",
};

const HINDI_NAME_HINTS: Record<string, string[]> = {
  ramesh: ["रमेश", "ramesh"],
  suresh: ["सुरेश", "suresh"],
  mohan: ["मोहन", "mohan"],
  rajesh: ["राजेश", "rajesh"],
  priya: ["प्रिया", "priya"],
  sunil: ["सुनील", "sunil"],
  amit: ["अमित", "amit"],
  vijay: ["विजय", "vijay"],
};

function normalize(text: string): string {
  return text
    .normalize("NFC")
    .toLowerCase()
    .replace(/[^\p{L}\p{M}\p{N}\s]/gu, "")
    .trim();
}

function hintMatchesSpoken(spokenNorm: string, hints: string[]): boolean {
  const spoken = spokenNorm.normalize("NFC");
  return hints.some((h) => {
    const hint = h.normalize("NFC").toLowerCase();
    return spoken.includes(hint) || hint.includes(spoken);
  });
}

function tokens(text: string): string[] {
  return normalize(text).split(/\s+/).filter(Boolean);
}

function firstToken(text: string): string {
  const t = tokens(text);
  return t.length > 0 ? t[0] : "";
}

function scoreMatch(spoken: string, customerName: string): number {
  const spokenNorm = normalize(spoken);
  const nameNorm = normalize(customerName);
  if (!spokenNorm || !nameNorm) return 0;

  if (nameNorm === spokenNorm) return 1;
  if (nameNorm.startsWith(spokenNorm) || spokenNorm.startsWith(nameNorm)) {
    return 0.92;
  }

  const spokenFirst = firstToken(spokenNorm);
  const nameFirst = firstToken(nameNorm);
  if (spokenFirst && nameFirst && spokenFirst === nameFirst) return 0.88;

  for (const [dev, latin] of Object.entries(DEVANAGARI_FIRST_NAMES)) {
    if (spokenNorm.includes(dev) && nameNorm.includes(latin)) return 0.9;
  }

  for (const [latin, hints] of Object.entries(HINDI_NAME_HINTS)) {
    const spokenHasHint = hintMatchesSpoken(spokenNorm, hints);
    const nameHasLatin = nameNorm.includes(latin);
    if (spokenHasHint && nameHasLatin) return 0.85;
  }

  const spokenTokens = tokens(spokenNorm);
  const nameTokens = tokens(nameNorm);
  const overlap = spokenTokens.filter((t) => nameTokens.includes(t)).length;
  if (overlap > 0) return 0.5 + overlap * 0.15;

  return 0;
}

const MATCH_THRESHOLD = 0.75;
const AMBIGUOUS_GAP = 0.05;

export interface MatchResult {
  kind: "resolved";
  customer: StoredCustomer;
  score: number;
}

export interface AmbiguousResult {
  kind: "ambiguous";
  candidates: CustomerCandidate[];
}

export interface NoMatchResult {
  kind: "not_found";
}

export type CustomerMatchOutcome =
  | MatchResult
  | AmbiguousResult
  | NoMatchResult;

export function matchCustomer(
  spoken: string | undefined,
  customerId: string | undefined,
  customers: StoredCustomer[],
): CustomerMatchOutcome {
  if (customerId) {
    const found = customers.find((c) => c.id === customerId);
    if (found) {
      return {kind: "resolved", customer: found, score: 1};
    }
    // Model returned an id not in the list — fall through to name matching
    // instead of failing outright.
  }

  if (!spoken || !spoken.trim()) {
    return {kind: "not_found"};
  }

  const scored = customers
    .map((c) => ({customer: c, score: scoreMatch(spoken, c.name)}))
    .filter((s) => s.score >= MATCH_THRESHOLD)
    .sort((a, b) => b.score - a.score);

  if (scored.length === 0) {
    return {kind: "not_found"};
  }

  if (
    scored.length > 1 &&
    scored[0].score - scored[1].score < AMBIGUOUS_GAP
  ) {
    return {
      kind: "ambiguous",
      candidates: scored.slice(0, 5).map((s) => ({
        id: s.customer.id,
        name: s.customer.name,
        shift: s.customer.shift,
      })),
    };
  }

  return {
    kind: "resolved",
    customer: scored[0].customer,
    score: scored[0].score,
  };
}
