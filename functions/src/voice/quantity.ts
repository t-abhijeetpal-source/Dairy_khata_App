/**
 * Deterministic Hindi quantity extraction fallback when Gemini omits quantity.
 */
const FRACTION_MAP: Record<string, number> = {
  "आधा": 0.5,
  "aadha": 0.5,
  "half": 0.5,
  "डेढ़": 1.5,
  "dedh": 1.5,
  "ded": 1.5,
  "ढाई": 2.5,
  "dhai": 2.5,
  "साढ़े": 0.5,
  "saadhe": 0.5,
  "saade": 0.5,
};

export function parseQuantityFromTranscript(transcript: string): number | null {
  const text = transcript.toLowerCase().trim();

  for (const [word, add] of Object.entries(FRACTION_MAP)) {
    if (word === "साढ़े" || word === "saadhe" || word === "saade") {
      const m = text.match(/(?:साढ़े|saadhe|saade)\s*(\d+)/i);
      if (m) return parseInt(m[1], 10) + 0.5;
      continue;
    }
    if (text.includes(word)) {
      return add;
    }
  }

  // Milkmen colloquially say "kilo"/"किलो" for milk even though it is sold by
  // the litre — treat kilo/kg the same as litre here.
  const unitMatch = text.match(
    /(\d+(?:\.\d+)?)\s*(?:लीटर|लिटर|किलोग्राम|किलो|litre|liter|litr|kilogram|kilos|kilo|kg|l)\b/i,
  );
  if (unitMatch) {
    return parseFloat(unitMatch[1]);
  }

  const hindiNum = text.match(/(०|१|२|३|४|५|६|७|८|९)+/);
  if (hindiNum) {
    const digits = hindiNum[0]
      .split("")
      .map((d) => "०१२३४५६७८९".indexOf(d))
      .join("");
    const n = parseFloat(digits);
    if (!Number.isNaN(n) && n > 0) return n;
  }

  // Last resort: a bare number in a short command is almost always the
  // quantity (e.g. "सुरेश को 2 दूध"). Only reached for CREATE/UPDATE when the
  // model omitted the quantity.
  const bareNum = text.match(/(\d+(?:\.\d+)?)/);
  if (bareNum) {
    const n = parseFloat(bareNum[1]);
    if (!Number.isNaN(n) && n > 0) return n;
  }

  return null;
}

export function formatLitersHindi(liters: number): string {
  if (liters === 0.5) return "आधा लीटर";
  if (liters === 1.5) return "डेढ़ लीटर";
  if (liters === 2.5) return "ढाई लीटर";
  if (Number.isInteger(liters)) return `${liters} लीटर`;
  return `${liters} लीटर`;
}
