# Retail Customer Behavior Analysis

## Business Problem

A retail company wants to understand customer shopping behavior, explore factors associated with spending and purchase frequency, and identify opportunities for marketing and product decisions.

This project analyzes 3,900 synthetic customer records using Python for data cleaning, SQL Server for business analysis, and Power BI for an interactive five-page dashboard.

## Dataset

The [Customer Shopping Trends Dataset](https://www.kaggle.com/datasets/iamsouravbanerjee/customer-shopping-trends-dataset) by Sourav Banerjee contains synthetic customer records. The findings do not describe a real company. Each row represents one customer record.

| Metric | Value |
| --- | ---: |
| Recorded purchase amount | $233,081 |
| Customer records | 3,900 |
| Average purchase amount | $59.76 |
| Average review rating | 3.75 / 5 |
| Subscription share | 27% |

## Workflow

1. Python inspects missing values and duplicates, standardizes labels, fills missing ratings with category medians and creates analysis fields.
2. SQL Server uses aggregation, CTEs and window functions to explore nine business questions.
3. Power BI presents the results across five pages with interactive slicers.
4. SQL simulations demonstrate inserts, updates and deletion inside transactions with rollback on the normal execution path.

The SQL examples use customer records. The simulation scenarios are illustrative and do not establish actual order cancellations.

## Business questions

1. How does subscription share vary by gender?
2. How does estimated annual value vary by purchase frequency?
3. How concentrated is estimated customer value across deciles?
4. Which categories account for the most recorded purchase value?
5. How does category performance vary by season?
6. Which payment methods are most common in each age group?
7. Which items are most purchased in each season?
8. How do discounted and non-discounted purchases compare?
9. How does purchase amount vary by rating band?

### Power BI driver analysis

**What drives customer value?** The Drivers page compares estimated annual value by purchase frequency and loyalty segment, and average purchase amounts by discount status and shipping type. These comparisons describe patterns in the data.

## Findings and recommendations

Clothing and Accessories account for about 76% of recorded purchase amounts. The top 10% of customers account for 35.3% of estimated annual value. These patterns suggest areas for further testing.

Read [Insights and Recommendations](INSIGHTS.md) for the findings, proposed actions and limitations.

## Power BI pages

| Page | Focus |
| --- | --- |
| [Home](power%20bi/dashboard_1_home.png) | Navigation |
| [Overview](power%20bi/dashboard_2_overview.png) | Key metrics and category breakdowns |
| [Customers](power%20bi/dashboard_3_customers.png) | Age groups, payment methods and subscriptions |
| [Products](power%20bi/dashboard_4_products.png) | Category and item performance |
| [Drivers](power%20bi/dashboard_5_drivers.png) | Frequency, loyalty and spending comparisons |

## Project files

- `data/raw/customer_shopping_behavior.csv` and `data/clean/clean_data.csv`
- `python/data_cleaning python.py` and `python/data_cleaning.ipynb`
- `sql/analysis_queries.sql`, `sql/simulation.sql` and `sql/screenshots/`
- `power bi/retail-customer-behavior-dasboard.pbix` and dashboard previews
- `report/` contains the report and presentation PDFs

## Getting started

### Analyze the cleaned data

1. Create or select a SQL Server database named `retail`.
2. Import `data/clean/clean_data.csv` as `customer_behavior`. Check that numeric fields are imported as numbers.
3. Run `sql/analysis_queries.sql` in the selected database.
4. Optionally run `sql/simulation.sql` in a practice database. The examples use transactions and roll back on the normal execution path.
5. Open the PBIX in Power BI Desktop and update its data source settings if you need to refresh it.

### Rebuild the cleaned CSV

The Python script resolves CSV paths relative to the project root. It also contains a SQL Server load section after the CSV export. Review or skip that section before running if you only need the CSV. The load uses `if_exists="replace"` and can replace an existing table.

The script uses pandas, SQLAlchemy and pyodbc. SQL loading also requires an installed SQL Server ODBC driver and a configured server and database.

## Limitations

- The dataset contains one record per customer and has no transaction dates or sales channels.
- Estimated annual value multiplies purchase amount by reported purchases per year. It assumes that frequency continues.
- The raw CSV has 37 missing review ratings. Python fills them using category medians, so rating comparisons include these imputed values.
- Group comparisons describe associations. Controlled tests would be needed to assess the effects of discounts or offers.
