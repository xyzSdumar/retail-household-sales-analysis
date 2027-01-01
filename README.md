# Retail Household Sales Analysis

End-to-end analysis of household grocery transactions using **MySQL, Power BI and DAX**.

![Project summary](linkedin_cover.png)

**[View the 3-page dashboard (PDF)](dashboard.pdf)** · **[SQL queries](analysis_queries.sql)**

## Business questions
- How do weekly sales behave over time, and why?
- Which departments and product categories drive revenue?
- How does spend differ by household age and income?
- How large are the discounts, and where are coupons redeemed?

## Dataset
[dunnhumby: The Complete Journey](https://www.kaggle.com/datasets/frtgnn/dunnhumby-the-complete-journey) (raw data is not included in this repository).

| Measure | Value |
|---|---|
| Transaction rows | 2,595,732 |
| Households | 2,500 |
| Period | 711 days |
| Total sales | USD 8,057,463.08 |
| Average basket value | USD 29.14 |

## Approach
1. Loaded the data into a MySQL database.
2. Analysed it with SQL, using an index and a summary table for the heavier work.
3. Connected Power BI to MySQL through a read-only user.
4. Built the data model and DAX measures, then checked key totals against SQL.

## Key findings
- **Early sales growth mainly reflects more households appearing in the data**, not proven business growth.
- Weekly sales peak in week 92 at about USD 113K.
- Grocery contributes about half of total sales.
- Soft Drinks and Beef lead the product categories.
- Among households with demographic data, spend per household peaks in the 35-44 age group.
- Retail discounts (USD 1.40M) far exceed coupon discounts (USD 42.6K).
- TypeA campaigns account for about 77% of coupon redemptions.

## Limitations
- Only 801 of 2,500 households have demographic data. They spend about 2.7 times more than the rest, so age and income results do not represent all customers.
- The highest income groups contain very few households.
- Weeks 1 and 102 are partial (5 and 6 days).
- `Coupon/Misc Items` is excluded from the category ranking because it is mainly fuel-kiosk and miscellaneous sales.
- More redemptions do not show that a campaign type is more effective; reach and campaign count were not compared.

## Author
**Syed Umar** · [LinkedIn](https://www.linkedin.com/in/syed-umar-b2416925)
