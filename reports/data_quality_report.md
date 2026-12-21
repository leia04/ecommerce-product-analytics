# Data Quality Assessment

## 1. Dataset Overview

The analysis uses the Google Analytics 4 obfuscated e-commerce sample dataset, covering November 2020 through January 2021.

| Metric | Value |
|---|---:|
| Total events | 4,295,584 |
| Unique anonymous users | 270,154 |
| Event types | 17 |
| Observed sessions | 360,129 |
| Purchase events | 5,692 |
| Purchasing users | 4,419 |

## 2. Data Completeness

No NULL values were identified in the following fields:

- User pseudo ID
- Event timestamp
- Event name
- Device category
- Country
- Traffic source
- Extracted session ID

Placeholder values and empty strings require separate validation.

## 3. Event Uniqueness

The combination of user pseudo ID, event timestamp, and event name produced 4,295,584 distinct event keys.

No repeated event keys were detected. All original event records will be retained.

## 4. Session Integrity

| Metric | Value |
|---|---:|
| Distinct session IDs | 349,545 |
| Distinct user-session combinations | 360,129 |
| Session start events | 354,970 |
| Sessions without a start event | 5,272 |
| Sessions with one start event | 354,752 |
| Sessions with multiple start events | 105 |

Using session IDs alone would undercount observed sessions by 10,584, or approximately 2.94%.

**Decision:** Use a composite key combining user pseudo ID and session ID. Retain observed sessions regardless of session start event availability.

## 5. Transaction Integrity

| Metric | Value |
|---|---:|
| Purchase events | 5,692 |
| Distinct non-missing transaction IDs | 4,451 |
| Missing transaction IDs | 906 |
| Repeated transaction ID groups | 326 |
| Purchase events in repeated ID groups | 661 |
| Excess records across repeated IDs | 335 |
| Groups with conflicting users | 15 |
| Groups with conflicting revenue | 15 |

Transaction IDs cannot be assumed to uniquely identify orders across users.

**Decision:** Use user-level transaction keys and validate repeated purchase records before calculating order-level metrics. Flag unresolved revenue conflicts separately.

## 6. Revenue Quality

| Transaction ID status | Events | Zero-revenue events | Raw revenue |
|---|---:|---:|---:|
| Present | 4,786 | 0 | $330,348 |
| Missing | 906 | 450 | $31,817 |
| Total | 5,692 | 450 | $362,165 |

Missing transaction IDs account for 15.92% of purchase events and 8.79% of raw purchase-event revenue.

**Decision:** Preserve these records for behavioral analysis but report them separately from validated order-level KPIs.

## 7. Analytical Limitations

- The dataset contains obfuscated GA4 event data rather than an authoritative order ledger.
- Purchase events do not necessarily represent unique completed orders.
- Missing transaction IDs prevent reliable order-level reconciliation.
- Missing session start events may reflect tracking limitations or observation-window boundaries.
- Raw purchase-event revenue should not be interpreted as validated business revenue.

## 8. Next Steps

- Build a standardized event-level staging model.
- Create session-level and validated purchase-level analytical models.
- Define consistent business KPIs.
- Analyze conversion funnels, customer behavior, and retention.