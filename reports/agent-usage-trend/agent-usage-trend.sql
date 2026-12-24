-- Agent Usage Trend
--
-- Monthly coding agent usage: chats, unique users, messages, tokens, and failed launches over time.
--
-- Reads the wide `traces` table directly, scoped to type='agent' (one row per launch of
-- `mod <agent> chat`). Timestamp and numeric columns are typed, so no casts are needed.
-- Single-tenant export, so no tenant filter. Optional convenience views: data-layer/athena/views.
-- Tune it: replace 'month' with 'week'/'quarter'/'year'; add agentname to the final SELECT and
-- GROUP BY to compare agents.
--
-- Resuming a chat writes a new row whose messages and tokens cover the whole conversation so far,
-- so summing the columns counts the earlier part again. The CTE keeps only what each launch added.
--
-- Note on replacements:
--   For BigQuery, replace date_trunc('month', col) with TIMESTAMP_TRUNC(col, MONTH)

WITH launches AS (
    SELECT
        agentstarttime,
        agentname,
        agentoutcome,
        nullif(developer, '')                       AS developer,
        coalesce(nullif(agentsessionid, ''), agentid) AS chat_id,
        greatest(agentturns - coalesce(max(agentturns) OVER earlier, 0), 0)                         AS messages,
        greatest(agentinputtokens - coalesce(max(agentinputtokens) OVER earlier, 0), 0)             AS input_tokens,
        greatest(agentcachedinputtokens - coalesce(max(agentcachedinputtokens) OVER earlier, 0), 0) AS cached_input_tokens,
        greatest(agentoutputtokens - coalesce(max(agentoutputtokens) OVER earlier, 0), 0)           AS output_tokens
    FROM traces
    WHERE type = 'agent'
      AND agentstarttime IS NOT NULL
    WINDOW earlier AS (
        PARTITION BY coalesce(nullif(agentsessionid, ''), agentid)
        ORDER BY agentstarttime
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    )
)
SELECT
    date_trunc('month', agentstarttime)                  AS month,
    count(DISTINCT chat_id)                              AS chats,
    count(DISTINCT developer)                            AS unique_users,
    sum(messages)                                        AS messages,
    sum(input_tokens)                                    AS input_tokens,
    sum(cached_input_tokens)                             AS cached_input_tokens,
    sum(output_tokens)                                   AS output_tokens,
    count(CASE WHEN agentoutcome = 'Failed' THEN 1 END)  AS failed_launches
FROM launches
GROUP BY date_trunc('month', agentstarttime)
ORDER BY month;
