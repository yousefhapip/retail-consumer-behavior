# Retail Customer Behavior Insights

## Product mix

Clothing accounts for 44.7% of recorded purchase amounts and Accessories for 31.8%. Together they represent about 76%. Average purchase amounts are similar across categories.

**Recommendation** Review availability and margins for these categories before allocating more stock. The dataset contains purchase amounts, so profitability needs separate cost data.

## Customer value

The top 10% of customers account for 35.3% of estimated annual value and the top 20% for 56.7%. Weekly buyers average about $3,067 in estimated annual value compared with about $60 for annual buyers. The estimate includes reported purchase frequency.

**Recommendation** Test retention offers for selected frequency groups and measure subsequent purchases. Actual annual revenue would require dated transaction history.

## Driver analysis

![Driver Analysis dashboard](power%20bi/dashboard_5_drivers.png)

The Drivers page asks what is associated with customer value. Estimated annual value averages $1,052 for Loyal customers, $1,042 for New customers and $1,025 for Regular customers. These differences are small compared with the gap between weekly and annual buyers, and the annual estimate directly includes purchase frequency.

Average purchase amount ranges from $58.46 for Standard shipping to $60.73 for 2-Day Shipping. Discounted purchases also average slightly less than purchases without a discount.

**Recommendation** Use these comparisons to select hypotheses for testing. Collect repeat-order and cost data before attributing changes in value to loyalty, shipping or discounts.

## Subscriptions

None of the 1,248 female customers in the dataset are subscribed, compared with 1,053 of 2,652 male customers, or 39.7%. This pattern is specific to the synthetic dataset.

**Recommendation** Validate the pattern with representative data before using it to guide offers or targeting.

## Discounts and ratings

Discounted purchases averaged $59.28 across 1,677 records, compared with $60.13 across 2,223 records without a discount. Average purchase amount ranges from $58.94 in the low rating band to $60.68 in the high band. The cleaned data includes 37 imputed ratings.

**Recommendation** Evaluate a controlled discount test using margin and repeat purchases. The observed differences do not establish an effect of discounts or ratings on spending.

## Seasonality

Fall recorded $60,018 in purchase amounts and Summer $55,777. Clothing leads the categories in each season.

**Recommendation** Use these patterns as hypotheses for seasonal planning and validate them against dated sales and inventory records.
