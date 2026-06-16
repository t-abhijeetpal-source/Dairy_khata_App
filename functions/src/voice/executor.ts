import {getFirestore} from "firebase-admin/firestore";
import type {GeminiIntent, VoiceCommandResponse} from "./schemas";
import type {StoredCustomer} from "./customerMatcher";
import {
  billMessage,
  createDeliveryMessage,
  deleteDeliveryMessage,
  monthlySummaryMessage,
  pendingPaymentsMessage,
  todaySummaryMessage,
  updateDeliveryMessage,
} from "./hindiMessages";

export function deliveryDocId(customerId: string, date: string): string {
  return `${customerId}__${date}`;
}

export function roundRupees(x: number): number {
  return Math.round(x * 100) / 100;
}

export function monthRange(contextDate: string): {start: string; end: string} {
  const [y, m] = contextDate.split("-");
  return {start: `${y}-${m}-01`, end: contextDate};
}

interface CustomerDoc extends StoredCustomer {
  ledgerBalance: number;
  ratePerLitre: number;
}

async function loadCustomers(uid: string): Promise<CustomerDoc[]> {
  const db = getFirestore();
  const snap = await db
    .collection("users")
    .doc(uid)
    .collection("customers")
    .orderBy("name")
    .get();
  return snap.docs.map((doc) => {
    const d = doc.data();
    return {
      id: doc.id,
      name: (d.name as string) ?? "",
      shift: (d.shift as string) ?? "morning",
      ledgerBalance: (d.ledger_balance as number) ?? 0,
      ratePerLitre: (d.rate_per_litre as number) ?? 0,
    };
  });
}

async function getDefaultRate(uid: string): Promise<number> {
  const db = getFirestore();
  const snap = await db.collection("users").doc(uid).collection("settings").doc("billing").get();
  if (!snap.exists) return 0;
  return (snap.data()?.default_rate_per_litre as number) ?? 0;
}

async function resolveRate(uid: string, customer: CustomerDoc): Promise<number> {
  if (customer.ratePerLitre > 0) return customer.ratePerLitre;
  const db = getFirestore();
  const ledgerSnap = await db
    .collection("users")
    .doc(uid)
    .collection("customers")
    .doc(customer.id)
    .collection("ledger_entries")
    .orderBy("created_at", "desc")
    .limit(1)
    .get();
  if (!ledgerSnap.empty) {
    const rate = ledgerSnap.docs[0].data().rate_per_litre as number;
    if (rate > 0) return rate;
  }
  return getDefaultRate(uid);
}

function validateShift(
  requested: string | undefined,
  customer: StoredCustomer,
): VoiceCommandResponse | null {
  if (requested === "both") {
    return {
      status: "ERROR",
      errorCode: "BOTH_SHIFT_NOT_SUPPORTED",
      hindiMessage: "एक ग्राहक की केवल एक शिफ्ट होती है। दोनों टाइम समर्थित नहीं है।",
    };
  }
  const effective = requested ?? customer.shift;
  if (effective !== customer.shift) {
    const expected = customer.shift === "evening" ? "शाम" : "सुबह";
    return {
      status: "ERROR",
      errorCode: "SHIFT_MISMATCH",
      hindiMessage: `यह ग्राहक ${expected} की शिफ्ट का है।`,
    };
  }
  return null;
}

async function sumLitersForCustomer(
  uid: string,
  customerId: string,
  start: string,
  end: string,
): Promise<number> {
  const db = getFirestore();
  const snap = await db
    .collection("users")
    .doc(uid)
    .collection("deliveries")
    .where("customer_id", "==", customerId)
    .where("date", ">=", start)
    .where("date", "<=", end)
    .where("status", "==", "present")
    .get();
  let total = 0;
  for (const doc of snap.docs) {
    const liters = doc.data().liters as number | null;
    if (liters != null) total += liters;
  }
  return total;
}

export async function executeIntent(
  uid: string,
  intent: GeminiIntent,
  customer: CustomerDoc,
  contextDate: string,
): Promise<VoiceCommandResponse> {
  const db = getFirestore();
  const deliveriesCol = db.collection("users").doc(uid).collection("deliveries");

  switch (intent.action) {
    case "CREATE_DELIVERY": {
      const shiftErr = validateShift(intent.shift, customer);
      if (shiftErr) return shiftErr;
      const docId = deliveryDocId(customer.id, contextDate);
      await deliveriesCol.doc(docId).set({
        customer_id: customer.id,
        date: contextDate,
        liters: intent.quantity,
        status: "present",
        notes: null,
      });
      return {
        status: "OK",
        action: intent.action,
        data: {customerId: customer.id, shift: customer.shift, quantity: intent.quantity},
        hindiMessage: createDeliveryMessage(customer.name, customer.shift, intent.quantity),
        refreshDeliveries: true,
      };
    }

    case "UPDATE_DELIVERY": {
      const shiftErr = validateShift(intent.shift, customer);
      if (shiftErr) return shiftErr;
      const docId = deliveryDocId(customer.id, contextDate);
      await deliveriesCol.doc(docId).set({
        customer_id: customer.id,
        date: contextDate,
        liters: intent.newQuantity,
        status: "present",
        notes: null,
      });
      return {
        status: "OK",
        action: intent.action,
        data: {customerId: customer.id, newQuantity: intent.newQuantity},
        hindiMessage: updateDeliveryMessage(customer.name, customer.shift, intent.newQuantity),
        refreshDeliveries: true,
      };
    }

    case "DELETE_DELIVERY": {
      const date = intent.date ?? contextDate;
      const docId = deliveryDocId(customer.id, date);
      await deliveriesCol.doc(docId).delete();
      return {
        status: "OK",
        action: intent.action,
        data: {customerId: customer.id, date},
        hindiMessage: deleteDeliveryMessage(customer.name),
        refreshDeliveries: true,
      };
    }

    case "GET_BILL": {
      const range = monthRange(contextDate);
      const liters = await sumLitersForCustomer(uid, customer.id, range.start, range.end);
      const rate = await resolveRate(uid, customer);
      const milkSubtotal = roundRupees(liters * rate);
      const amountDue = roundRupees(milkSubtotal - customer.ledgerBalance);
      const billAmount = Math.max(0, amountDue);
      return {
        status: "OK",
        action: intent.action,
        data: {customerId: customer.id, liters, rate, billAmount, ledgerBalance: customer.ledgerBalance},
        hindiMessage: billMessage(customer.name, billAmount),
        refreshDeliveries: false,
      };
    }

    case "PENDING_PAYMENTS": {
      const all = await loadCustomers(uid);
      const pending = all
        .filter((c) => c.ledgerBalance < 0)
        .sort((a, b) => a.ledgerBalance - b.ledgerBalance);
      return {
        status: "OK",
        action: intent.action,
        data: {
          customers: pending.map((c) => ({
            id: c.id,
            name: c.name,
            debt: Math.abs(c.ledgerBalance),
          })),
        },
        hindiMessage: pendingPaymentsMessage(pending.map((c) => c.name)),
        refreshDeliveries: false,
      };
    }

    case "TODAY_SUMMARY": {
      const all = await loadCustomers(uid);
      const customerById = new Map(all.map((c) => [c.id, c]));
      const snap = await deliveriesCol
        .where("date", "==", contextDate)
        .where("status", "==", "present")
        .get();
      let morningLiters = 0;
      let eveningLiters = 0;
      let revenue = 0;
      for (const doc of snap.docs) {
        const d = doc.data();
        const liters = (d.liters as number) ?? 0;
        const cust = customerById.get(d.customer_id as string);
        if (!cust) continue;
        if (cust.shift === "evening") eveningLiters += liters;
        else morningLiters += liters;
        const rate = await resolveRate(uid, cust);
        revenue += liters * rate;
      }
      const totalLiters = morningLiters + eveningLiters;
      return {
        status: "OK",
        action: intent.action,
        data: {totalLiters, morningLiters, eveningLiters, revenue: roundRupees(revenue)},
        hindiMessage: todaySummaryMessage({
          totalLiters,
          morningLiters,
          eveningLiters,
          revenue: roundRupees(revenue),
        }),
        refreshDeliveries: false,
      };
    }

    case "MONTHLY_SUMMARY": {
      const range = monthRange(contextDate);
      const all = await loadCustomers(uid);
      const customerById = new Map(all.map((c) => [c.id, c]));
      const snap = await deliveriesCol
        .where("date", ">=", range.start)
        .where("date", "<=", range.end)
        .where("status", "==", "present")
        .get();
      const activeIds = new Set<string>();
      let totalLiters = 0;
      let revenue = 0;
      for (const doc of snap.docs) {
        const d = doc.data();
        const liters = (d.liters as number) ?? 0;
        const cid = d.customer_id as string;
        activeIds.add(cid);
        totalLiters += liters;
        const cust = customerById.get(cid);
        if (cust) {
          const rate = await resolveRate(uid, cust);
          revenue += liters * rate;
        }
      }
      const pendingCount = all.filter((c) => c.ledgerBalance < 0).length;
      return {
        status: "OK",
        action: intent.action,
        data: {
          totalLiters,
          customerCount: activeIds.size,
          revenue: roundRupees(revenue),
          pendingCount,
        },
        hindiMessage: monthlySummaryMessage({
          totalLiters,
          customerCount: activeIds.size,
          revenue: roundRupees(revenue),
          pendingCount,
        }),
        refreshDeliveries: false,
      };
    }

    default: {
      const _exhaustive: never = intent;
      return _exhaustive;
    }
  }
}

export {loadCustomers};
