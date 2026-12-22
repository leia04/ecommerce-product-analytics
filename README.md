# E-commerce Product Analytics

**End-to-end product and business analytics project | Google BigQuery · SQL · Tableau Public**

[**View the interactive Tableau dashboards**](https://public.tableau.com/app/profile/hyunseo.kim6827/viz/E-commerceProductBusinessAnalytics/ExecutiveOverview)

## At a Glance

- Analyzed **4.29M GA4 events** across **270K users and 360K sessions**.
- Identified **4,466 validated orders** generating **$308,830 in revenue** after transaction-level validation and deduplication.
- Developed event-based and sequential conversion funnels to identify customer journey bottlenecks.
- Conducted user-level statistical significance tests and revenue opportunity analysis.
- Published **three interactive Tableau dashboards** covering executive KPIs, conversion funnels, and product performance.

## Project Overview

This project analyzes e-commerce customer behavior using the Google Analytics 4 (GA4) public sample dataset.

The objective is to identify conversion bottlenecks, evaluate revenue drivers, compare customer behavior across devices and acquisition channels, and translate analytical findings into actionable business recommendations.

The project covers the complete analytical workflow, from raw event exploration and data quality assessment to analytical modeling, statistical testing, and business intelligence reporting.

## Business Objectives

- Identify where users drop off throughout the purchase journey.
- Evaluate business performance across devices and acquisition channels.
- Understand product and category-level revenue concentration.
- Quantify potential revenue opportunities through conversion uplift scenarios.
- Develop an A/B testing proposal based on observed conversion differences.

## Analysis Workflow

```mermaid
flowchart TD
    A["GA4 Public Dataset"] --> B["Data Exploration & Quality Checks"]
    B --> C["BigQuery Staging Layer"]
    C --> D["Analytical Data Models"]

    D --> E["Business KPI Analysis"]
    D --> F["Conversion Funnel Analysis"]
    D --> G["Product & Category Analysis"]

    F --> H["Statistical Significance Testing"]
    E --> I["Tableau Dashboards"]
    F --> I
    G --> I

    H --> J["Business Recommendations"]
    I --> J
    J --> K["A/B Test Proposal"]
```

### Analytical Models

| Model | Purpose |
| --- | --- |
| `stg_events` | Standardizes raw GA4 events and extracts nested event parameters |
| `fct_sessions` | Aggregates customer activity at the session level |
| `fct_purchases` | Validates and deduplicates purchase transactions |
| `fct_purchase_items` | Supports product and category-level revenue analysis |

## Key Findings

### 1. Business Performance

| Metric | Result |
| --- | ---: |
| Total events | 4,295,584 |
| Unique users | 270,154 |
| Total sessions | 360,129 |
| Validated orders | 4,466 |
| Validated revenue | $308,830 |
| Average order value | $69.15 |
| Session purchase-event conversion rate | 1.35% |
| User purchase-event conversion rate | 1.64% |
| Validated session conversion rate | 1.12% |

Purchase-event conversion metrics measure observed purchasing behavior, while validated order metrics apply transaction identification and deduplication rules.

### 2. Conversion Funnel

The strict sequential funnel measures sessions completing purchase journey stages in chronological order.

| Funnel Stage | Sessions | Overall Conversion |
| --- | ---: | ---: |
| Session | 360,129 | 100.00% |
| View Item | 77,020 | 21.39% |
| Add to Cart | 14,380 | 3.99% |
| Begin Checkout | 5,187 | 1.44% |
| Add Shipping Info | 2,978 | 0.83% |
| Add Payment Info | 2,360 | 0.66% |
| Purchase | 1,750 | 0.49% |

- **Product view to cart:** 81.33% of sessions did not progress to the next sequential stage.
- **Cart to checkout:** 63.93% sequential drop-off.
- **Overall sequential conversion:** 0.49%, compared with the event-based session conversion rate of 1.35%.

Missing or out-of-order events may contribute to observed funnel drop-offs.

### 3. Device & Acquisition Performance

- Desktop accounted for approximately **58% of session traffic**.
- Mobile achieved a slightly higher observed purchase-event conversion rate than desktop.
- Referral traffic achieved a sequential conversion rate of **0.61%**, compared with **0.40%** for Organic Search.
- User-level two-proportion Z-tests found a statistically significant difference between Referral and Organic Search after Bonferroni correction.
- The mobile versus desktop comparison did not find a statistically significant difference.

Acquisition dimensions represent first-user acquisition rather than session-level marketing attribution.

### 4. Product & Category Performance

- Identified **789 distinct purchased products** across 21 categories.
- Apparel contributed **46.95% of item-level revenue**.
- The top 10% of products generated **45.47% of product revenue**.
- Approximately 34% of purchased products accounted for 80% of product revenue.

The findings indicate substantial category-level concentration, while individual product revenue is distributed across a relatively broad product portfolio.

### 5. Revenue Opportunity Analysis

Estimated potential additional revenue under different validated session conversion uplift scenarios.

| Conversion Uplift | Potential Additional Revenue |
| --- | ---: |
| +0.10 percentage points | ~$27,500 |
| +0.25 percentage points | ~$68,800 |
| +0.50 percentage points | ~$137,500 |

These estimates assume constant session volume and revenue per converted session. They represent hypothetical opportunities rather than realized revenue improvements or forecasts.

## Tableau Dashboards

[**Explore the interactive dashboards on Tableau Public**](https://public.tableau.com/app/profile/hyunseo.kim6827/viz/E-commerceProductBusinessAnalytics/ExecutiveOverview)

### Executive Overview

Business KPIs, revenue trends, device performance, and acquisition channel performance.

![Executive Overview](dashboards/screenshots/executive_overview.png)

### Conversion Funnel Analysis

Sequential customer journey, stage-level drop-offs, and conversion differences across devices and acquisition channels.

![Conversion Funnel Analysis](dashboards/screenshots/conversion_funnel.png)

### Product Performance Analysis

Product rankings, category revenue contribution, and revenue concentration.

![Product Performance Analysis](dashboards/screenshots/product_performance.png)

## Business Recommendations

- Investigate product discovery and product-to-cart friction.
- Evaluate landing page relevance and purchase intent among Organic Search users.
- Validate device-specific usability issues before prioritizing redesigns.
- Optimize apparel merchandising while maintaining product assortment diversity.
- Improve transaction and event tracking reliability before interpreting revenue growth.

### Proposed A/B Experiment

| Component | Experimental Design |
| --- | --- |
| Objective | Improve Organic Search user conversion |
| Control | Existing landing page |
| Treatment | Optimized product information and purchase calls to action |
| Randomization unit | User |
| Traffic allocation | 50/50 |
| Primary metric | User purchase conversion rate |
| Secondary metric | Product view-to-cart conversion rate |
| Guardrail metrics | Revenue per user and average order value |
| Significance level | 0.05 |
| Target statistical power | 80% |

The experiment is proposed based on observational findings and has not been conducted. Sample size and duration require prospective power analysis.

## Data Validation & Limitations

- Validated event uniqueness and session integrity using composite identifiers.
- Identified **906 purchase events with missing transaction IDs**.
- Consolidated **320 excess repeated purchase records**.
- Reconciled raw purchase-event revenue of **$362,165** with validated revenue of **$308,830**.
- Investigated changes in transaction completeness across the analysis period.

The source dataset contains obfuscated historical event data rather than an authoritative transaction ledger. Validated revenue represents a rule-based analytical estimate.

Observed conversion differences do not establish causality. Marketing costs, inventory levels, and profit margins are unavailable.

## Repository Structure

```text
ecommerce-product-analytics/
├── sql/
│   ├── exploration/       # Exploratory analysis and quality checks
│   ├── staging/           # Event standardization
│   ├── marts/             # Analytical data models
│   └── analysis/          # KPIs, funnels, revenue and statistical tests
├── dashboards/
│   ├── *.csv              # Aggregated Tableau data sources
│   ├── screenshots/       # Dashboard previews
│   └── tableau/           # Packaged Tableau workbook
├── reports/               # Analysis and methodology documentation
├── requirements.txt
└── README.md
```

## Analysis Reports

- [Data Quality Assessment](reports/data_quality_report.md)
- [Analytical Data Model](reports/data_model.md)
- [Business KPI Analysis](reports/business_kpi_report.md)
- [Conversion Funnel Analysis & Experiment Proposal](reports/funnel_analysis_report.md)

## Tools and Technologies

| Tool | Application |
| --- | --- |
| Google BigQuery | Cloud data storage, querying, and analytical modeling |
| SQL | Data cleaning, aggregation, window functions, statistical testing |
| Tableau Public | Interactive dashboards and business intelligence reporting |
| Git & GitHub | Version control and project documentation |

## Reproducibility

1. Access the public GA4 sample dataset in Google BigQuery.
2. Create a destination dataset and update project identifiers in the SQL scripts.
3. Execute the exploration, staging, and mart queries in sequence.
4. Run the analytical queries in `sql/analysis/`.
5. Export aggregated results and load them into Tableau.

The packaged Tableau workbook and aggregated dashboard data sources are included in the repository.

## Next Improvements

- Develop customer retention and repeat-purchase cohort analyses.
- Conduct prospective sample size and experiment duration calculations.
- Expand automated data quality validation.

## Data Source

[Google Analytics 4 Obfuscated E-commerce Sample Dataset](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset)

- **BigQuery dataset:** `bigquery-public-data.ga4_obfuscated_sample_ecommerce`
- **Analysis period:** November 1, 2020 – January 31, 2021
- **Data type:** Anonymized e-commerce event data