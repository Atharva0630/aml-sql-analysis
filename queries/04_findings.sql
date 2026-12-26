-- Q14: How often is a pass-through (in and out within 6 hours) laundering on both sides?
WITH pairs AS (
    SELECT
        incoming.is_laundering AS in_laundering,
        outgoing.is_laundering AS out_laundering
    FROM alerts AS incoming
    JOIN alerts AS outgoing
        ON outgoing.from_account_id = incoming.to_account_id
       AND outgoing.timestamp > incoming.timestamp
       AND outgoing.timestamp <= DATETIME(incoming.timestamp, '+6 hours')
    WHERE incoming.from_account_id <> incoming.to_account_id
      AND outgoing.from_account_id <> outgoing.to_account_id
      AND outgoing.amount_usd BETWEEN incoming.amount_usd * 0.8 AND incoming.amount_usd * 1.2
)
SELECT
    COUNT(*) AS pairs,
    SUM(in_laundering * out_laundering) AS both_laundering,
    ROUND(100.0 * SUM(in_laundering * out_laundering) / COUNT(*), 1) AS percent
FROM pairs;

-- Q15: How much of each tier's money comes from its single largest alert?
SELECT
    risk_tier,
    ROUND(MAX(amount_usd), 2) AS largest_alert,
    ROUND(SUM(amount_usd), 2) AS total_usd,
    ROUND(100.0 * MAX(amount_usd) / SUM(amount_usd), 1) AS percent_of_total
FROM alerts
GROUP BY risk_tier
ORDER BY risk_tier;

-- Q16: Which main reasons lead to real laundering most often? (at least 100 alerts)
SELECT
    reason_1_feature AS main_reason,
    COUNT(*) AS alerts,
    SUM(is_laundering) AS laundering,
    ROUND(100.0 * SUM(is_laundering) / COUNT(*), 1) AS precision_percent
FROM alerts
GROUP BY reason_1_feature
HAVING COUNT(*) >= 100
ORDER BY precision_percent DESC;
