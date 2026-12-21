USE retail;




-- 1. INSERT: a new customer signs up and buys a jacket
BEGIN TRANSACTION;

INSERT INTO customer_behavior
    (customer_id, age, gender, item, category, purchase_amount, location, size, color, season,
     review_rating, subscription, shipping_type, discount_applied, previous_purchases,
     payment_method, purchase_frequency, purchases_per_year, est_annual_value,
     age_group, customer_segment, rating_band, subscription_flag, discount_flag)
VALUES
    (3901, 29, 'Female', 'Jacket', 'Outerwear', 85, 'California', 'M', 'Teal', 'Winter',
     4.5, 'Yes', 'Express', 'Yes', 1,
     'Credit Card', 'Monthly', 12, 1020,
     'Adult (26-40)', 'New (1-10)', 'High (4.1-5.0)', 1, 1);

SELECT 'inside transaction' AS state, customer_id, age, gender, item,
       purchase_amount, subscription, customer_segment, est_annual_value
FROM customer_behavior
WHERE customer_id = 3901;

ROLLBACK TRANSACTION;

SELECT 'after rollback' AS state, COUNT(*) AS rows_with_id_3901
FROM customer_behavior
WHERE customer_id = 3901;


-- 2. UPDATE: a returning customer buys again, so his loyalty segment changes
BEGIN TRANSACTION;

UPDATE customer_behavior
SET previous_purchases = previous_purchases + 1,
    customer_segment = CASE WHEN previous_purchases + 1 > 30 THEN 'Loyal (31+)'
                            WHEN previous_purchases + 1 > 10 THEN 'Regular (11-30)'
                            ELSE 'New (1-10)' END
WHERE customer_id = 12;

SELECT 'inside transaction' AS state, customer_id, previous_purchases, customer_segment
FROM customer_behavior
WHERE customer_id = 12;

ROLLBACK TRANSACTION;

SELECT 'after rollback' AS state, customer_id, previous_purchases, customer_segment
FROM customer_behavior
WHERE customer_id = 12;


-- 3. UPDATE: a customer upgrades to a subscription
BEGIN TRANSACTION;

UPDATE customer_behavior
SET subscription = 'Yes',
    subscription_flag = 1
WHERE customer_id = 1054;

SELECT 'inside transaction' AS state, customer_id, subscription, subscription_flag
FROM customer_behavior
WHERE customer_id = 1054;

ROLLBACK TRANSACTION;

SELECT 'after rollback' AS state, customer_id, subscription, subscription_flag
FROM customer_behavior
WHERE customer_id = 1054;


-- 4. UPDATE: a customer improves his review
BEGIN TRANSACTION;

UPDATE customer_behavior
SET review_rating = 4.8,
    rating_band = 'High (4.1-5.0)'
WHERE customer_id = 8;

SELECT 'inside transaction' AS state, customer_id, review_rating, rating_band
FROM customer_behavior
WHERE customer_id = 8;

ROLLBACK TRANSACTION;

SELECT 'after rollback' AS state, customer_id, review_rating, rating_band
FROM customer_behavior
WHERE customer_id = 8;


-- 5. DELETE: a cancelled order is removed (customer 6, a 20$ sneakers order)
BEGIN TRANSACTION;

DELETE FROM customer_behavior
WHERE customer_id = 6;

SELECT 'inside transaction' AS state, COUNT(*) AS rows_with_id_6
FROM customer_behavior
WHERE customer_id = 6;

ROLLBACK TRANSACTION;

SELECT 'after rollback' AS state, customer_id, item, category, purchase_amount
FROM customer_behavior
WHERE customer_id = 6;


