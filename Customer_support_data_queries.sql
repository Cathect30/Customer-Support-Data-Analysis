use customer_support_data;
CREATE OR REPLACE VIEW csat_base AS
SELECT
    *,
    CASE 
        WHEN `csat score` <= 2 THEN 1 
        ELSE 0 
    END AS low_flag
FROM customer_support_data;
#calculating avg dissatisafction overall and in % terms
SELECT
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS total_low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS avg_dissatisfaction_perct,
    ROUND(AVG(`csat score`), 2) AS average_satisfaction
FROM csat_base;
#avg satisfaction is 4.24 and avg dissatisafction % is 14.55
#category
SELECT
    category,
    avg(`csat score`) as average_csat,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate
FROM csat_base
GROUP BY category
HAVING COUNT(*) >= 500
ORDER BY low_rate DESC, low_tickets DESC;
#sub-catgeory
SELECT
    `sub-category`,
    avg(`csat score`) as average_csat,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate
FROM csat_base
GROUP BY `sub-category`
HAVING COUNT(*) >= 500
ORDER BY low_rate DESC, low_tickets DESC;
#rca
WITH category_summary AS (
    SELECT
        category,
        SUM(low_flag) AS category_low_tickets
    FROM csat_base
    GROUP BY category
)

SELECT
    b.category,
    b.`sub-category`,
    COUNT(*) AS sub_total_tickets,
    SUM(b.low_flag) AS sub_low_tickets,
    ROUND(SUM(b.low_flag) * 100.0 / COUNT(*), 2) AS sub_low_rate_perct,
    cs.category_low_tickets,
    ROUND(SUM(b.low_flag) * 100.0 / cs.category_low_tickets, 2)
        AS contribution_to_category_low_perct
FROM csat_base b
JOIN category_summary cs 
    ON b.category = cs.category
GROUP BY b.category, b.`sub-category`, cs.category_low_tickets
HAVING COUNT(*) >= 500
ORDER BY b.category, contribution_to_category_low_perct DESC;
# channel
WITH total_low AS (
    SELECT SUM(low_flag) AS total_low_tickets
    FROM csat_base
)

SELECT
    b.channel_name,
    COUNT(*) AS total_tickets,
    SUM(b.low_flag) AS low_tickets,
    ROUND(SUM(b.low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct,
    ROUND(SUM(b.low_flag) * 100.0 / t.total_low_tickets, 2)
        AS contribution_to_total_low_perct
FROM csat_base b
CROSS JOIN total_low t
GROUP BY b.channel_name, t.total_low_tickets
HAVING COUNT(*) >= 500
ORDER BY low_rate_perct DESC;
#product
WITH total_low AS (
    SELECT SUM(low_flag) AS total_low_tickets
    FROM csat_base
)
SELECT
    b.product_category,
    COUNT(*) AS total_tickets,
    SUM(b.low_flag) AS low_tickets,
    ROUND(SUM(b.low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct,
    ROUND(SUM(b.low_flag) * 100.0 / t.total_low_tickets,2) as contribution_to_total_low_perct
FROM csat_base as b
cross join total_low as t
GROUP BY product_category,t.total_low_tickets
HAVING COUNT(*) >= 500
ORDER BY low_rate_perct DESC;
#product rca
SELECT
    product_category,
    `sub-category`,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_pct
FROM csat_base
GROUP BY product_category, `sub-category`
HAVING COUNT(*) >= 200
ORDER BY product_category, low_rate_pct DESC;
#agent shift
SELECT
    `agent shift`,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
GROUP BY `agent shift`
ORDER BY low_rate_perct DESC;
#shift rca
SELECT
    `agent shift`,
    category,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_pct
FROM csat_base
GROUP BY `agent shift`, category
HAVING COUNT(*) >= 200
ORDER BY `agent shift`, low_rate_pct DESC;
#tenure bucket
SELECT
    `tenure bucket`,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
GROUP BY `tenure bucket`
ORDER BY low_rate_perct DESC;
#tenure rca
SELECT
    `tenure bucket`,
    supervisor,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
GROUP BY `tenure bucket`, supervisor
HAVING COUNT(*) >= 200
ORDER BY supervisor,low_rate_perct DESC;
#supervisor
SELECT
    supervisor,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
GROUP BY supervisor
HAVING COUNT(*) >= 500
ORDER BY low_rate_perct DESC;
#manager
SELECT
    manager,
    category,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
GROUP BY manager,category
HAVING COUNT(*) >= 500
ORDER BY manager,low_rate_perct DESC;
#manager rca
SELECT
    manager,
    category,
    COUNT(*) AS total_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
GROUP BY manager,category
HAVING COUNT(*) >= 500
ORDER BY manager,low_rate_perct DESC;
#reverse pickup rca
SELECT
    product_category,
    COUNT(*) AS total_reverse_pickup_tickets,
    SUM(low_flag) AS low_tickets,
    ROUND(SUM(low_flag) * 100.0 / COUNT(*), 2) AS low_rate_perct
FROM csat_base
WHERE `sub-category` = 'Reverse Pickup Enquiry'
GROUP BY product_category
HAVING COUNT(*) >= 200
ORDER BY low_rate_perct DESC;

