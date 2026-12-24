-- Optional convenience view: v_agents, one typed row per launch of `mod <agent> chat` (type = 'agent').
--
-- The session_* columns cover the whole conversation so far, so a resumed chat repeats what its
-- earlier rows already counted. Take the highest value per session_id instead of adding them up.
-- The initial prompt (agentPrompt) is left out on purpose, because it can hold sensitive text.

CREATE OR REPLACE VIEW moderne_telemetry.v_agents AS
SELECT
    source,
    organization,
    developer,
    agentId                AS agent_id,
    agentSessionId         AS session_id,
    agentSyncId            AS sync_id,
    agentName              AS agent_name,
    agentVersion           AS agent_version,
    agentCommand           AS command,
    agentOutcome           AS outcome,
    agentStartTime         AS chat_started,
    agentEndTime           AS chat_ended,
    agentElapsedTimeMs     AS elapsed_ms,
    agentTurns             AS session_messages,
    agentInputTokens       AS session_input_tokens,
    agentCachedInputTokens AS session_cached_input_tokens,
    agentOutputTokens      AS session_output_tokens,
    agentCost              AS session_cost,
    agentCostUnit          AS cost_unit,
    year, month, day
FROM moderne_telemetry.traces
WHERE type = 'agent'
  AND agentStartTime IS NOT NULL;
