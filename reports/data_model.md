# Analytical Data Model

## 1. Overview

The analytical data model transforms 4.29 million GA4 e-commerce events into standardized event-, session-, and purchase-level datasets using Google BigQuery and SQL.

The models support business KPI reporting, conversion funnel analysis, customer segmentation, and retention analysis.

## 2. Data Architecture

```text
GA4 Public Dataset
        |
    stg_events
        |
        +-- fct_sessions
        |
        +-- fct_purchases
```

| Model | Grain | Rows |
|---|---|---:|
| stg_events | One row per event | 4,295,584 |
| fct_sessions | One row per observed session | 360,129 |
| fct_purchases | One row per user-transaction key | 4,466 |

## 3. Staging Model: stg_events

The staging model standardizes raw GA4 event data while preserving all original event records.

Key transformations:

- Convert event dates and timestamps into appropriate data types.
- Extract session identifiers and engagement metrics from nested event parameters.
- Extract device, geographic, and user acquisition attributes.
- Normalize missing transaction identifiers.
- Generate composite session and purchase keys.
- Preserve raw purchase-event revenue.

Primary analytical identifiers:

- Session key: user_pseudo_id + ga_session_id
- Purchase key: user_pseudo_id + transaction_id

Validation confirmed that event counts, user counts, session counts, and raw revenue were preserved.

## 4. Session Model: fct_sessions

The session model aggregates event-level records into 360,129 observed sessions.

Key attributes:

- Session date and observed duration
- Device category and country
- First-user acquisition source and medium
- Event counts and engagement time
- Product views, cart additions, and checkout events
- Purchase indicators and raw purchase-event revenue

### Validation Results

| Metric | Value |
|---|---:|
| Observed sessions | 360,129 |
| Unique anonymous users | 270,154 |
| Product view sessions | 77,020 |
| Add-to-cart sessions | 15,188 |
| Checkout sessions | 11,106 |
| Purchase sessions | 4,848 |
| Average observed duration | 202.91 seconds |
| Session purchase-event rate | 1.35% |

Behavioral indicators represent event occurrence within a session rather than a strictly ordered conversion funnel.

## 5. Purchase Model: fct_purchases

The purchase model groups purchase events using composite user-transaction keys.

Repeated records with consistent revenue and item quantities are treated as a single order candidate. Records with conflicting or missing required values are flagged for exclusion from order-level KPIs.

Purchase events without transaction identifiers remain available in the staging model for behavioral analysis.

### Validation Results

| Metric | Value |
|---|---:|
| Purchase events with transaction IDs | 4,786 |
| Unique purchase groups | 4,152 |
| Consistent repeated purchase groups | 314 |
| Excess repeated records | 320 |
| Revenue conflict groups | 0 |
| Quantity conflict groups | 0 |
| Multiple-session purchase groups | 0 |
| Validated order candidates | 4,466 |

## 6. Revenue Reconciliation

| Metric | USD |
|---|---:|
| Raw purchase-event revenue | 362,165 |
| Revenue associated with missing transaction IDs | 31,817 |
| Raw revenue with transaction IDs | 330,348 |
| Repeated revenue removed | 21,518 |
| Validated revenue | 308,830 |
| Average order value | 69.15 |

The analytical revenue estimate is 14.73% lower than the raw purchase-event revenue.

This difference reflects transaction identification limitations and rule-based deduplication, rather than confirmed financial losses.

## 7. Storage and Reproducibility

The models are implemented as BigQuery tables using SQL.

Clustering is applied to relevant analytical columns. Date partitioning was removed after encountering an issue with historical partitions in the BigQuery Sandbox environment.

All model creation and validation queries are version-controlled to support reproducibility.

## 8. Analytical Limitations

- The source is an obfuscated GA4 sample dataset, not an authoritative transaction ledger.
- Validated orders and revenue are analytical estimates based on explicit quality rules.
- Consistent repeated purchase records are assumed to represent the same order.
- Session duration measures the interval between the first and last observed events.
- Acquisition attributes represent first-user acquisition rather than session-level attribution.
- Behavioral purchase rates and validated order-level metrics use different inclusion criteria.
- Missing transaction identifiers prevent complete order-level reconciliation.