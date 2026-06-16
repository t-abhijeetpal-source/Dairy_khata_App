# Dairy App

A Flutter app for dairy persons to manage daily milk delivery to customers. Replaces the traditional notebook with digital tracking, month-end totals, and day-wise history to reduce manual work and resolve disputes.

## Features

- **Today (Home):** Prominent date display; enter milk amount (liters) per customer or mark Absent. Change date via the date header to record or edit any day.
- **Customers:** Add, edit, and delete customers (name, optional phone).
- **Month summary:** Select a month to see total liters delivered per customer plus days present/absent.
- **History:** Pick a date to view that day’s deliveries (read-only).

## Tech stack

- Flutter 3.x
- SQLite (sqflite) for local storage
- Provider for state management
- intl for date formatting

## Getting started

1. Install Flutter, then:
   ```bash
   flutter pub get
   flutter run
   ```
2. Add customers from the Customers tab, then use Today to record daily milk delivery. Use Month and History for totals and past days.

## Data

- All data is stored locally in SQLite (`dairy.db` in app documents).
- Dates are stored as `yyyy-MM-dd`. One delivery record per customer per day (Present with liters or Absent).
