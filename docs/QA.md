# Manual regression checklist (Dairy App)

Run after meaningful changes. Use a **test device** or **backup** (Customers → menu → export) before risky work.

1. **Customers**
   - Add a customer (name, phone, shift).
   - Edit customer; list updates.
   - Open delivery calendar from row tap; months and colors load.
   - Bill: pick month, enter rate; **opening balance**, milk subtotal, and **amount due** look correct.
   - Bill: record payment (exact / over / under); reopen bill next period and verify carried balance.
   - Bill: second “Record payment” for same period is blocked (duplicate guard).
   - Bill / PDF: after being online once, open bill **offline** — totals should load from cache when possible; **Retry** appears if load fails.
   - CSV export includes `ledger_balance` column.

2. **Today**
   - Pick date in header; list loads for that day and shift.
   - Toggle Present / Absent; value persists after refresh.
   - Enter liters; wait or save; switch date and back — liters match expectation.
   - Search filters the list (if many customers).
   - Copy from previous day: only fills empty slots unless overwrite confirmed.
   - Mark all present: confirm dialog; absent rows become present with 0 L; existing present rows unchanged.

3. **Month**
   - Totals match recorded deliveries for the month and shift.
   - Tap a customer row → delivery calendar opens.

4. **History**
   - Pick a date; deliveries match Today for that date and shift.
   - Shift control matches Today route filter.

5. **Backup**
   - Export CSV: customers and deliveries files shared (includes customer `ledger_balance`).

6. **Delete customer**
   - Dialog warns when delivery history exists; after delete, customer, deliveries, and **ledger entries** are removed from Firestore.

7. **Live Firestore sync (Today + Customers)**
   - With network on, open Today: list appears after first snapshot (may be quick from cache).
   - Change liters on device A (or web console); device B on same account should update without leaving Today (snapshot).
   - **Sign out** clears in-memory sync; sign in again and data reloads from Firestore.
   - Pull-to-refresh on Today forces a server read for customers + selected date deliveries.
   - Month / History tabs still use on-demand repository reads (not the live delivery-by-date listener).

8. **Automated checks (run before every release)**
   From the project root:
   - `flutter analyze` — must report **No issues found**.
   - `flutter test` — all tests must pass (ledger math, PDF row helpers, Firestore merge, sync lifecycle, widget smoke).

9. **Full app smoke (manual, real device or emulator with Firebase)**
   Walk through once after major changes:
   - **Cold start:** splash → login or main shell; sign in (Google or email) → **MainShell** loads; **Today** shows customers after a short wait.
   - **Bottom nav:** open **Customers**, **Month**, **History**, **Profile** in order; no red screen; back to **Today**.
   - **Today:** change date and shift; edit a row (present/absent, liters); pull to refresh.
   - **Customers:** add a customer → return to **Today** (tab 0) and confirm row appears; edit/delete if you use those flows.
   - **Month / History:** pick a month or date; totals or list look consistent with what you entered on Today.
   - **Bill / ledger:** open bill for a customer; PDF/share if you use it.
   - **Sign out** from Today menu → login screen; sign in again → data still correct.
