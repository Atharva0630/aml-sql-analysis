-- Q1: How many alerts are in each tier, and how much money do they cover?
SELECT
    risk_tier,
    COUNT(*) AS alerts,
    ROUND(SUM(amount_usd), 2) AS total_usd
FROM alerts
GROUP BY risk_tier
ORDER BY alerts DESC;

-- Q2: How many alerts were raised on each day?
SELECT
    DATE(timestamp) AS day,
    COUNT(*) AS alerts
FROM alerts
GROUP BY day
ORDER BY day;

-- Q3: Which payment types raise the most alerts?
SELECT
    payment_format,
    COUNT(*) AS alerts,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM alerts), 1) AS percent_of_alerts
FROM alerts
GROUP BY payment_format
ORDER BY alerts DESC;

-- Q4: What share of the alerts in each tier is really laundering?
SELECT
    risk_tier,
    COUNT(*) AS alerts,
    SUM(is_laundering) AS laundering,
    ROUND(100.0 * SUM(is_laundering) / COUNT(*), 1) AS precision_percent
FROM alerts
GROUP BY risk_tier
ORDER BY precision_percent DESC;

-- Q5: Which are the 10 largest High alerts?
SELECT
    alert_id,
    timestamp,
    payment_format,
    amount_usd,
    risk_score
FROM alerts
WHERE risk_tier = 'High'
ORDER BY amount_usd DESC
LIMIT 10;