WITH bounds AS (
    SELECT CURRENT_TIMESTAMP() AS period_end
),
line_costs AS (
    SELECT
        currency,
        invoice.month = @invoice_month AS is_invoice_month,
        usage_start_time >= TIMESTAMP_SUB(b.period_end, INTERVAL 30 DAY)
            AND usage_start_time < b.period_end AS is_last_30,
        usage_start_time >= TIMESTAMP_SUB(b.period_end, INTERVAL 60 DAY)
            AND usage_start_time < TIMESTAMP_SUB(b.period_end, INTERVAL 30 DAY) AS is_previous_30,
        CAST(cost AS NUMERIC) + COALESCE((
            SELECT SUM(CAST(c.amount AS NUMERIC))
            FROM UNNEST(credits) AS c
        ), 0) AS line_net_cost
    FROM `{table_id}`
    CROSS JOIN bounds AS b
    WHERE project.id = @project_id
        AND (
            invoice.month = @invoice_month
            OR (
                usage_start_time >= TIMESTAMP_SUB(b.period_end, INTERVAL 60 DAY)
                AND usage_start_time < b.period_end
            )
        )
),
llm_calls AS (
    SELECT
        COUNT(*) AS llm_calls_total,
        COUNTIF(timestamp >= TIMESTAMP_SUB(b.period_end, INTERVAL 30 DAY))
            AS llm_calls_last_30,
        COUNTIF(timestamp >= TIMESTAMP_SUB(b.period_end, INTERVAL 60 DAY)
            AND timestamp < TIMESTAMP_SUB(b.period_end, INTERVAL 30 DAY))
            AS llm_calls_previous_30
    FROM `{inference_logs_view}`
    CROSS JOIN bounds AS b
    WHERE log_id = 'aiplatform.googleapis.com/inference_request'
        AND JSON_VALUE(resource.labels.resource_container) = @project_id
        AND JSON_VALUE(resource.labels.publisher) = 'google'
        AND STARTS_WITH(JSON_VALUE(resource.labels.model_user_id), 'gemini-')
        AND JSON_VALUE(json_payload.method) IN (
            'GENERATE_CONTENT', 'STREAM_GENERATE_CONTENT'
        )
        AND timestamp < b.period_end
),
cost_stats AS (
    SELECT
        IF(
            COUNT(DISTINCT IF(is_invoice_month, currency, NULL)) > 1,
            ERROR('Cannot sum costs in multiple currencies'),
            COALESCE(SUM(IF(is_invoice_month, line_net_cost, 0)), 0)
        ) AS net_cost,
        IF(
            COUNT(DISTINCT IF(is_last_30, currency, NULL)) > 1,
            ERROR('Cannot sum costs in multiple currencies'),
            COALESCE(SUM(IF(is_last_30, line_net_cost, 0)), 0)
        ) AS net_cost_last_30,
        IF(
            COUNT(DISTINCT IF(is_previous_30, currency, NULL)) > 1,
            ERROR('Cannot sum costs in multiple currencies'),
            COALESCE(SUM(IF(is_previous_30, line_net_cost, 0)), 0)
        ) AS net_cost_previous_30
    FROM line_costs
)
SELECT cost_stats.*, llm_calls.*
FROM cost_stats
CROSS JOIN llm_calls
