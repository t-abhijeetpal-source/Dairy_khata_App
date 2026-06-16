import {formatLitersHindi} from "./quantity";

export function shiftLabelHindi(shift: string): string {
  if (shift === "evening") return "शाम";
  return "सुबह";
}

export function formatRupeesHindi(amount: number): string {
  const rounded = Math.round(amount);
  return `${rounded} रुपये`;
}

export function createDeliveryMessage(
  customerName: string,
  shift: string,
  liters: number,
): string {
  return `${customerName} को ${shiftLabelHindi(shift)} ${formatLitersHindi(liters)} दूध दर्ज कर दिया गया है`;
}

export function updateDeliveryMessage(
  customerName: string,
  shift: string,
  liters: number,
): string {
  return `${customerName} का ${shiftLabelHindi(shift)} का दूध ${formatLitersHindi(liters)} कर दिया गया है`;
}

export function deleteDeliveryMessage(customerName: string): string {
  return `आज ${customerName} का दूध हटा दिया गया है`;
}

export function billMessage(customerName: string, amount: number): string {
  return `${customerName} का इस महीने का बिल ${formatRupeesHindi(amount)} है`;
}

export function pendingPaymentsMessage(names: string[]): string {
  if (names.length === 0) {
    return "सभी ग्राहकों का भुगतान हो चुका है";
  }
  const preview = names.slice(0, 5).join(", ");
  const suffix = names.length > 5 ? " और अन्य" : "";
  return `${names.length} ग्राहकों का भुगतान बाकी है: ${preview}${suffix}`;
}

export function todaySummaryMessage(data: {
  totalLiters: number;
  morningLiters: number;
  eveningLiters: number;
  revenue: number;
}): string {
  return (
    `आज कुल ${data.totalLiters} लीटर दूध गया। ` +
    `सुबह ${data.morningLiters} लीटर, शाम ${data.eveningLiters} लीटर। ` +
    `कुल आय ${formatRupeesHindi(data.revenue)}`
  );
}

export function monthlySummaryMessage(data: {
  totalLiters: number;
  customerCount: number;
  revenue: number;
  pendingCount: number;
}): string {
  return (
    `इस महीने ${data.totalLiters} लीटर दूध बिका, ` +
    `${data.customerCount} ग्राहक, ` +
    `कुल आय ${formatRupeesHindi(data.revenue)}, ` +
    `${data.pendingCount} ग्राहकों का भुगतान बाकी है`
  );
}
