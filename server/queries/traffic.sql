WITH bounds AS (
    SELECT
        NOW() AS period_end,
        NOW() - INTERVAL '30 days' AS current_start,
        NOW() - INTERVAL '60 days' AS previous_start
),
visitor_stats AS (
    SELECT
        COUNT(*) AS total_unique_visits,
        COUNT(*) FILTER (
            WHERE first_seen_at >= b.current_start
              AND first_seen_at < b.period_end
        ) AS unique_visits_last_30,
        COUNT(*) FILTER (
            WHERE first_seen_at >= b.previous_start
              AND first_seen_at < b.current_start
        ) AS unique_visits_previous_30
    FROM public.site_visitors
    CROSS JOIN bounds b
),
page_stats AS (
    SELECT
        COUNT(*) FILTER (
            WHERE page_path = '/'
        ) AS home_page_views,
        COUNT(*) FILTER (
            WHERE page_path = '/'
              AND viewed_at >= b.current_start
              AND viewed_at < b.period_end
        ) AS home_page_views_last_30,
        COUNT(*) FILTER (
            WHERE page_path = '/'
              AND viewed_at >= b.previous_start
              AND viewed_at < b.current_start
        ) AS home_page_views_previous_30,

        COUNT(*) FILTER (
            WHERE page_path = '/change-log'
        ) AS changelog_page_views,
        COUNT(*) FILTER (
            WHERE page_path = '/change-log'
              AND viewed_at >= b.current_start
              AND viewed_at < b.period_end
        ) AS changelog_page_views_last_30,
        COUNT(*) FILTER (
            WHERE page_path = '/change-log'
              AND viewed_at >= b.previous_start
              AND viewed_at < b.current_start
        ) AS changelog_page_views_previous_30,

        COUNT(*) FILTER (
            WHERE page_path = '/articles'
        ) AS article_page_views,
        COUNT(*) FILTER (
            WHERE page_path = '/articles'
              AND viewed_at >= b.current_start
              AND viewed_at < b.period_end
        ) AS article_page_views_last_30,
        COUNT(*) FILTER (
            WHERE page_path = '/articles'
              AND viewed_at >= b.previous_start
              AND viewed_at < b.current_start
        ) AS article_page_views_previous_30
    FROM public.page_views
    CROSS JOIN bounds b
    WHERE page_path IN ('/', '/change-log', '/articles')
),
session_stats AS (
    SELECT
        COUNT(*) AS total_sessions,
        COUNT(*) FILTER (
            WHERE started_at >= b.current_start
              AND started_at < b.period_end
        ) AS sessions_last_30,
        COUNT(*) FILTER (
            WHERE started_at >= b.previous_start
              AND started_at < b.current_start
        ) AS sessions_previous_30,
        COUNT(DISTINCT visitor_id) AS active_visitors,
        COUNT(DISTINCT visitor_id) FILTER (
            WHERE started_at >= b.current_start
              AND started_at < b.period_end
        ) AS active_visitors_last_30,
        COUNT(DISTINCT visitor_id) FILTER (
            WHERE started_at >= b.previous_start
              AND started_at < b.current_start
        ) AS active_visitors_previous_30,
        ROUND(
            AVG(EXTRACT(EPOCH FROM (last_seen_at - started_at))),
            2
        ) AS avg_session_length_seconds,
        ROUND(
            AVG(EXTRACT(EPOCH FROM (last_seen_at - started_at))) FILTER (
                WHERE started_at >= b.current_start
                  AND started_at < b.period_end
            ),
            2
        ) AS avg_session_length_seconds_last_30,
        ROUND(
            AVG(EXTRACT(EPOCH FROM (last_seen_at - started_at))) FILTER (
                WHERE started_at >= b.previous_start
                  AND started_at < b.current_start
            ),
            2
        ) AS avg_session_length_seconds_previous_30
    FROM public.visit_sessions
    CROSS JOIN bounds b
),
contact_stats AS (
    SELECT
        COUNT(*) AS total_contact_submissions,
        COUNT(*) FILTER (
            WHERE created_at >= b.current_start
              AND created_at < b.period_end
        ) AS contact_submissions_last_30,
        COUNT(*) FILTER (
            WHERE created_at >= b.previous_start
              AND created_at < b.current_start
        ) AS contact_submissions_previous_30
    FROM public.contact_submissions
    CROSS JOIN bounds b
)
SELECT v.*, p.*, s.*, c.*
FROM visitor_stats v
CROSS JOIN page_stats p
CROSS JOIN session_stats s
CROSS JOIN contact_stats c
