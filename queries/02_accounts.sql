-- Q6: Which accounts sent at least 10 alerts, and how many were laundering?
SELECT
    from_account_id,
    COUNT(*) AS alerts,
    SUM(is_laundering) AS laundering,
    ROUND(SUM(amount_usd), 2) AS total_usd
FROM alerts
GROUP BY from_account_id
HAVING COUNT(*) >= 10
ORDER BY alerts DESC;

-- Q7: Which accounts received alerts from the most different senders?
SELECT
    to_account_id,
    COUNT(DISTINCT from_account_id) AS different_senders,
    COUNT(*) AS alerts,
    SUM(is_laundering) AS laundering
FROM alerts
WHERE from_account_id <> to_account_id
GROUP BY to_account_id
ORDER BY different_senders DESC, alerts DESC
LIMIT 10;

-- Q8: How are the alerts spread over amount bands?
SELECT
    CASE
        WHEN amount_usd < 1000 THEN '1. under 1K'
        WHEN amount_usd < 10000 THEN '2. 1K to 10K'
        WHEN amount_usd < 100000 THEN '3. 10K to 100K'
        ELSE '4. 100K and more'
    END AS amount_band,
    COUNT(*) AS alerts,
    SUM(is_laundering) AS laundering,
    ROUND(100.0 * SUM(is_laundering) / COUNT(*), 1) AS precision_percent
FROM alerts
GROUP BY amount_band
ORDER BY amount_band;