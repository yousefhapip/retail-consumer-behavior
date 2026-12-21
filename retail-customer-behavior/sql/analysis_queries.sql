

--1. How does subscription differ between men and women?

SELECT gender, subscription,
       COUNT(*) AS customers,
       ROUND(CAST(COUNT(*) AS FLOAT) / SUM(COUNT(*)) OVER (PARTITION BY gender) * 100, 1) AS pct_of_gender
FROM customer_behavior
GROUP BY gender, subscription
ORDER BY gender, subscription;
-- (Finding: No woman is subscribed (0%), while 39.7% of men are.)











--2. Does purchase frequency change a customer's yearly value?

SELECT purchase_frequency,
       COUNT(*) AS customers,
       ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS avg_order_value,
       ROUND(AVG(CAST(est_annual_value AS FLOAT)), 0) AS avg_annual_value
FROM customer_behavior
GROUP BY purchase_frequency
ORDER BY avg_annual_value DESC;

/* (Finding: Order value is about the same for everyone ($59-60), 
but estimated yearly value falls from $3,067 (Weekly) to $60 (Annually), so frequency drives value.)*/






--3. How concentrated is customer value? What share of total estimated annual value does each decile represent?

WITH ranked AS (
    SELECT customer_id, est_annual_value,
           NTILE(10) OVER (ORDER BY est_annual_value DESC) AS decile
    FROM customer_behavior
)
SELECT decile,
       COUNT(*) AS customers,
       SUM(est_annual_value) AS total_value,
       ROUND(CAST(SUM(est_annual_value) AS FLOAT) / SUM(SUM(est_annual_value)) OVER () * 100, 1) AS pct_of_total
FROM ranked
GROUP BY decile
ORDER BY decile;

-- (Finding: The top 10% of customers hold 35.3% of estimated annual value, and the top 20% about 57%.)





--4. Which categories bring the most revenue, and what share of the total does each category represent?

SELECT category,
       COUNT(*) AS orders,
       SUM(purchase_amount) AS revenue,
       ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS avg_order_value,
       ROUND(CAST(SUM(purchase_amount) AS FLOAT) / SUM(SUM(purchase_amount)) OVER () * 100, 1) AS revenue_share_pct
FROM customer_behavior
GROUP BY category
ORDER BY revenue DESC;

/* (Finding: Clothing (44.7%) and Accessories (31.8%) bring about 76% of revenue; 
      average order value is similar across categories.)*/





--5. How does revenue split by season and category?

SELECT season,
       SUM(CASE WHEN category = 'Clothing'    THEN purchase_amount ELSE 0 END) AS clothing,
       SUM(CASE WHEN category = 'Accessories' THEN purchase_amount ELSE 0 END) AS accessories,
       SUM(CASE WHEN category = 'Footwear'    THEN purchase_amount ELSE 0 END) AS footwear,
       SUM(CASE WHEN category = 'Outerwear'   THEN purchase_amount ELSE 0 END) AS outerwear,
       SUM(purchase_amount) AS total
FROM customer_behavior
GROUP BY season
ORDER BY CASE season
           WHEN 'Winter' THEN 1
           WHEN 'Spring' THEN 2
           WHEN 'Summer' THEN 3
           ELSE 4
         END;

/* (Finding: Fall is the strongest season ($60,018) and Summer the weakest ($55,777),
a gap of about 7%; Clothing leads in every season.)*/




--6. What is the most used payment method in each age group?

WITH ranked AS (
    SELECT age_group, payment_method,
           COUNT(*) AS orders,
           RANK() OVER (PARTITION BY age_group ORDER BY COUNT(*) DESC) AS rnk
    FROM customer_behavior
    GROUP BY age_group, payment_method
)
SELECT age_group, payment_method, orders
FROM ranked
WHERE rnk = 1
ORDER BY age_group;

/* (Finding: Each age group has a different top method
(Young: Cash, Adult: Venmo, Middle-aged: PayPal, Senior: Credit Card), but the gaps between methods are small.)*/


--7. What are the three most purchased items in each season?

WITH ranked AS (
    SELECT season, item,
           COUNT(*) AS orders,
           ROW_NUMBER() OVER (PARTITION BY season ORDER BY COUNT(*) DESC, item) AS rnk
    FROM customer_behavior
    GROUP BY season, item
)
SELECT season, item, orders, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY CASE season
           WHEN 'Winter' THEN 1
           WHEN 'Spring' THEN 2
           WHEN 'Summer' THEN 3
           ELSE 4
         END,
         rnk;     /* (Finding: Top item by season: Winter Sunglasses, Spring Sweater, Summer Pants, Fall Jacket;
the gaps between items are small (46 to 54 orders))*/




--8. Do discounts increase the amount customers spend?
SELECT discount_applied,
       COUNT(*) AS orders,
       ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS avg_order_value
FROM customer_behavior
GROUP BY discount_applied;

/* (Finding: Orders with a discount are not larger ($59.28 vs $60.13 without),
so discounts do not raise order value.)*/


--9. Is customer satisfaction (rating band) related to how much customers spend?

SELECT rating_band,
       COUNT(*) AS orders,
       ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS avg_order_value
FROM customer_behavior
GROUP BY rating_band
ORDER BY MIN(review_rating);

/* (Finding: Order value rises slightly with satisfaction, from $58.94 (Low) to $60.68 (High),
a difference of about 3%, so the link is weak.)*/










