# Conversion Funnel Analysis & Experiment Proposal

## 1. Objective

Identify conversion bottlenecks across the e-commerce customer journey, evaluate performance differences across devices and acquisition channels, and develop data-driven recommendations for conversion optimization.

## 2. Dataset Overview

- Total events: 4,295,584
- Unique users: 270,154
- Unique sessions: 360,129
- Analysis period: November 2020 – January 2021
- Data source: Google Analytics 4 public e-commerce dataset

## 3. Funnel Analysis

Two complementary funnel methodologies were implemented:

- **Event-based funnel:** Measures session-level engagement with individual funnel stages.
- **Strict sequential funnel:** Measures sessions completing funnel stages in chronological order.

The sequential funnel revealed substantial attrition during product discovery, cart addition, and checkout initiation.

However, missing and inconsistent event tracking may contribute to observed drop-offs. Therefore, funnel completion rates should not be interpreted as definitive measures of customer abandonment.

## 4. Device Performance

Desktop, mobile, and tablet sessions were evaluated across the purchase journey.

A user-level two-proportion Z-test comparing mobile and desktop purchase conversion rates found no statistically significant difference.

**Recommendation:** Investigate specific funnel stages and usability issues before prioritizing device-specific redesigns.

## 5. Acquisition Channel Performance

Referral traffic achieved a higher strict sequential funnel completion rate than Organic Search traffic.

A separate user-level purchase conversion test also identified a statistically significant difference between Referral and Organic Search users. The result remained significant after Bonferroni correction.

**Recommendation:** Investigate landing page relevance, product discovery, and purchase intent among Organic Search users.

## 6. Proposed A/B Experiment

### Hypothesis

Improving product information and purchase calls to action on Organic Search landing pages may increase user-level purchase conversion.

### Experimental Design

- Population: Eligible Organic Search users
- Control: Existing landing page
- Treatment: Optimized landing page
- Allocation: 50/50 randomized assignment
- Randomization unit: User
- Primary metric: User purchase conversion rate
- Secondary metric: Product view-to-cart conversion rate
- Guardrail metrics: Revenue per user and average order value
- Significance level: 0.05
- Target statistical power: 0.80

Sample size and experiment duration should be determined through prospective power analysis using a reliable baseline conversion rate and a predefined minimum detectable effect.

## 7. Limitations

- Observational results do not establish causality.
- Missing transaction identifiers and inconsistent event tracking may affect conversion and revenue measurement.
- Strict sequential funnels exclude sessions with missing or out-of-order intermediate events.
- Acquisition channels represent first-user acquisition rather than session-level marketing attribution.
- Users with multiple device categories were excluded from the device-level significance test.
- The experiment is proposed but has not been conducted.

## 8. Conclusion

The analysis identifies opportunities to improve product discovery and checkout progression while highlighting the importance of reliable event tracking.

Organic Search landing page optimization is proposed as a candidate experiment based on observed conversion differences. Randomized experimentation is required to determine whether the proposed intervention produces measurable improvements.