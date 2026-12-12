WITH bounds AS (
    SELECT
        NOW() AS period_end,
        NOW() - INTERVAL '30 days' AS current_start,
        NOW() - INTERVAL '60 days' AS previous_start
),
daily_stats AS (
    SELECT
        COUNT(DISTINCT s.visitor_id) FILTER (
            WHERE (s.started_at AT TIME ZONE 'America/Chicago')::date = d.today
        ) AS daily_visitors_today,
        COUNT(DISTINCT s.visitor_id) FILTER (
            WHERE (s.started_at AT TIME ZONE 'America/Chicago')::date = d.today - 1
        ) AS daily_visitors_yesterday,
        COUNT(DISTINCT s.visitor_id) FILTER (
            WHERE (s.started_at AT TIME ZONE 'America/Chicago')::date = d.today - 2
        ) AS daily_visitors_day_before_yesterday
    FROM public.visit_sessions s
    CROSS JOIN bounds b
    CROSS JOIN LATERAL (
        SELECT (b.period_end AT TIME ZONE 'America/Chicago')::date AS today
    ) d
    WHERE s.started_at >= ((d.today - 2)::timestamp AT TIME ZONE 'America/Chicago')
      AND s.started_at < b.period_end
)

SELECT d.*
FROM daily_stats d;