# Database design (v0.1)

Agreed with Orem on 5 Dec 2026. This replaces the Sprint 1 tables in
`app/lib/data/tables.dart`. Sprint 2 issues build it in small steps.

The shape follows "Built to expand" in the project notes:
**Farm → Enterprise (broilers) → Unit (batch) → dated rounds, events, expenses and sales.**
Dairy or layers later means a new enterprise type and new checklist
templates, not new tables.

## Rules for every table

- **Ids** are UUIDv7 text, made on the phone (`newId()`), so rows can be created offline.
- **Sync columns**: every synced table mixes in `SyncColumns` (farmId, serverVersion,
  baseVersion, createdAt, updatedAt, deletedAt, updatedBy, deviceId). Same as Sprint 1.
- **Money** is whole cents (`*_cents` integer) plus a `currency` code (`KES`). Never a float.
- **Derived, not stored**: birds alive = `chicks_in − deaths − sold`. Day of age = today − `start_date`.
  "Missed" rounds are worked out from the due time.
- **Append-only records**: `event` rows are never edited. A mistake is fixed by a new
  row of the same type with a correcting quantity (for example −1 deaths) and a note.
  Totals are sums, so two phones logging offline never clash.
- **Enums are stored as text** so the database stays readable.
- **Privacy**: no GPS (county only), no email or ID numbers on the phone (email stays in
  Entra), no worker health answers ever ("Not well" only pauses the round), and
  `expense` rows never sync to workers' phones.

## Tables

| Table | Columns (besides sync columns) | Notes |
|---|---|---|
| `farm` | id, name, county, morning_due_minute, evening_due_minute, created_at | county defaults to Nakuru. No GPS or address. farmId = id. Round due times are minutes after midnight, phone time (defaults 600 = 10:00 AM, 1200 = 8:00 PM); morning must be before evening. Home shows Check when a round is not done by then (#47). |
| `farm_member` | id, farm_id, user_id, display_name, role, active | role: owner / supervisor / worker. user_id links to Entra later. |
| `enterprise` | id, farm_id, type, name, active | type: broilers (only one in v0.1). |
| `consent` | id, user_id, doc_type, doc_version, accepted_at, withdrawn_at | doc_type: terms / privacy. Wording needs a lawyer before real users. Owner accepts before the farm exists, so farm_id and user_id are null (pending, not synced) until farm setup claims the rows. |
| `batch` | id, enterprise_id, name, start_date, chicks_in, breed, chick_cost_cents, currency, price_unit, target_price_cents, alert_deaths_day, status, ended_at | price_unit: per_kg / per_bird. alert_deaths_day placeholder 3 until the vet sets it. status: active / sold / closed. |
| `checklist_template` | id, enterprise_id, round_type, label, answer_type, sort_order, active | The morning and evening checklists as data, so the owner can edit them and a milking round is just new rows. |
| `round` | id, batch_id, type, done_by, started_at, finished_at, status, note | type: morning / evening. done_by → farm_member. status: done / paused / missed. |
| `round_check` | id, round_id, template_item_id, answer, note | One answer per checklist item. |
| `event` | id, batch_id, type, quantity, unit, round_id, recorded_by, occurred_at, note | type: death / sick / feed_used / vaccine_given / weight. round_id optional (a weekly weigh-in has none). |
| `vaccine_plan` | id, batch_id, day_of_age, vaccine, route, vet_signed_off | Copied into each new batch from the placeholder plan. vet_signed_off = false until the vet signs. |
| `expense` | id, batch_id, category, amount_cents, currency, spent_at, recorded_by | Owner only. |
| `sale` | id, batch_id, birds, total_kg, price_cents, price_unit, currency, buyer_name, sold_at | total_kg needed when price_unit is per_kg. |
| `outbox` | change_id, entity_table, row_id, op, payload, created_at, attempts | Kept from Sprint 1. Local only, not synced. |

## Diagram

```mermaid
erDiagram
    farm ||--o{ farm_member : "has"
    farm ||--o{ enterprise : "runs"
    farm_member ||--o{ consent : "gives"
    enterprise ||--o{ batch : "has"
    enterprise ||--o{ checklist_template : "defines"
    batch ||--o{ round : "has"
    batch ||--o{ event : "records"
    batch ||--o{ vaccine_plan : "follows"
    batch ||--o{ expense : "costs"
    batch ||--o{ sale : "earns"
    round ||--o{ round_check : "answers"
    checklist_template ||--o{ round_check : "item"
    round |o--o{ event : "logged in"
    farm_member ||--o{ round : "does"
    farm_member ||--o{ event : "records"

    farm { text id PK
        text name
        text county }
    farm_member { text id PK
        text farm_id FK
        text user_id
        text display_name
        text role
        bool active }
    enterprise { text id PK
        text farm_id FK
        text type
        text name
        bool active }
    consent { text id PK
        text user_id
        text doc_type
        text doc_version
        datetime accepted_at
        datetime withdrawn_at }
    batch { text id PK
        text enterprise_id FK
        text name
        date start_date
        int chicks_in
        text breed
        int chick_cost_cents
        text currency
        text price_unit
        int target_price_cents
        int alert_deaths_day
        text status
        datetime ended_at }
    checklist_template { text id PK
        text enterprise_id FK
        text round_type
        text label
        text answer_type
        int sort_order
        bool active }
    round { text id PK
        text batch_id FK
        text type
        text done_by FK
        datetime started_at
        datetime finished_at
        text status
        text note }
    round_check { text id PK
        text round_id FK
        text template_item_id FK
        text answer
        text note }
    event { text id PK
        text batch_id FK
        text type
        real quantity
        text unit
        text round_id FK
        text recorded_by FK
        datetime occurred_at
        text note }
    vaccine_plan { text id PK
        text batch_id FK
        int day_of_age
        text vaccine
        text route
        bool vet_signed_off }
    expense { text id PK
        text batch_id FK
        text category
        int amount_cents
        text currency
        datetime spent_at
        text recorded_by FK }
    sale { text id PK
        text batch_id FK
        int birds
        real total_kg
        int price_cents
        text price_unit
        text currency
        text buyer_name
        datetime sold_at }
```

## What changes from Sprint 1

| Sprint 1 | Now | Why |
|---|---|---|
| `farms` (county, ward) | `farm` (county only) | Fewer location details. |
| `flocks` | `enterprise` + `batch` | Room for other enterprises later. |
| `daily_entries` | `event` | One append-only record type for rounds and weigh-ins. Water is a checklist tick now. |
| `health_events` | `event` (vaccine_given, sick) | Same reason. |
| `reminders` | `vaccine_plan` | Due dates are worked out from start_date + day_of_age, done = a `vaccine_given` event. |
| `expenses`, `sales` | same, with currency and price unit | Money with currency; per-kg pricing. |
| (none) | `farm_member`, `consent`, `round`, `round_check`, `checklist_template` | Roles, consent, rounds as templates. |

No real data has been saved yet, so Sprint 2 rewrites the tables at
schema version 1. Developers uninstall the old app build once. From the
first real user, every change gets a Drift migration and a test.

## Left for later (add when the screen needs it)

Not part of the approved design yet. Each needs a short decision before its screen is built.

- Record sale and Invoice (Sprint 3): buyer phone, payment method, pay-later due date, invoice number that works offline on two phones.
- Feed left: bags bought need a quantity on `expense` (or a feed event).
- Owner's "Who changed what" view: is `updatedBy` + append-only enough, or do we need an edit log?
- Photos (receipt, signed invoice, sick bird): files plus a link table.
- National ID (Phase 2): server-side only, encrypted, never on phones.
