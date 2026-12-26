-- P1: What is the average amount in each tier?
SELECT
    risk_tier,
    ROUND(AVG(amount_usd), 2) AS average_usd
FROM alerts
GROUP BY risk_tier
ORDER BY average_usd DESC;

-- P2: Which 5 hours of the day have the most alerts?
SELECT
    strftime('%H', timestamp) AS hour,
    COUNT(*) AS alerts
FROM alerts
GROUP BY hour
ORDER BY alerts DESC
LIMIT 5;

-- P3: Which 5 accounts sent the most alerts?
SELECT
    from_account_id,
    COUNT(*) AS alerts
FROM alerts
GROUP BY from_account_id
ORDER BY alerts DESC
LIMIT 5;