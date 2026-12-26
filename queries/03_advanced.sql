-- Q9: Which accounts have at least 5 alerts and mostly laundering? (CTE)
WITH account_summary AS (
    SELECT
        from_account_id,
        COUNT(*) AS alerts,
        SUM(is_laundering) AS laundering
    FROM alerts
    GROUP BY from_account_id
)
SELECT
    from_account_id,
    alerts,
    laundering,
    ROUND(100.0 * laundering / alerts, 1) AS precision_percent
FROM account_summary
WHERE alerts >= 5
  AND laundering > alerts / 2.0
ORDER BY laundering DESC, precision_percent DESC;

-- Q10: What are the 3 largest alerts of each day? (ROW_NUMBER)
WITH ranked AS (
    SELECT
        DATE(timestamp) AS day,
        alert_id,
        amount_usd,
        ROW_NUMBER() OVER (
            PARTITION BY DATE(timestamp)
            ORDER BY amount_usd DESC
        ) AS place
    FROM alerts
)
SELECT day, place, alert_id, amount_usd
FROM ranked
WHERE place <= 3
ORDER BY day, place;

-- Q11: How does the number of alerts grow hour by hour? (running total)
WITH hourly AS (
    SELECT
        strftime('%Y-%m-%d %H:00', timestamp) AS hour,
        COUNT(*) AS alerts
    FROM alerts
    GROUP BY hour
)
SELECT
    hour,
    alerts,
    SUM(alerts) OVER (ORDER BY hour) AS running_total
FROM hourly
ORDER BY hour;

-- Q12: Which accounts sent two alerts less than 10 minutes apart? (LAG)
WITH with_previous AS (
    SELECT
        from_account_id,
        alert_id,
        timestamp,
        is_laundering,
        LAG(timestamp) OVER (
            PARTITION BY from_account_id
            ORDER BY timestamp, alert_id
        ) AS previous_time
    FROM alerts
),
gaps AS (
    SELECT
        *,
        ROUND((julianday(timestamp) - julianday(previous_time)) * 24 * 60) AS minutes_since
    FROM with_previous
    WHERE previous_time IS NOT NULL
)
SELECT
    from_account_id,
    COUNT(*) AS quick_repeats,
    SUM(is_laundering) AS laundering
FROM gaps
WHERE minutes_since < 10
GROUP BY from_account_id
ORDER BY quick_repeats DESC, from_account_id
LIMIT 10;

-- Q13: Which accounts received an alert and sent one within 6 hours? (self join)
SELECT
    incoming.to_account_id AS account,
    incoming.alert_id AS money_in,
    outgoing.alert_id AS money_out,
    incoming.amount_usd AS usd_in,
    outgoing.amount_usd AS usd_out,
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
ORDER BY usd_in DESC
LIMIT 10;
