-- Optional convenience view: v_agents, one typed row per launch of `mod <agent> chat` (type = 'agent').
--
-- The session_* columns cover the whole conversation so far, so a resumed chat repeats what its
-- earlier rows already counted. Take the highest value per session_id instead of adding them up.
-- The initial prompt (agentPrompt) is left out on purpose, because it can hold sensitive text.

CREATE OR REPLACE VIEW v_agents AS
SELECT
    source,
    organization,
    developer,
    agentid                AS agent_id,
    agentsessionid         AS session_id,
    agentsyncid            AS sync_id,
    agentname              AS agent_name,
    agentversion           AS agent_version,
    agentcommand           AS command,
    agentoutcome           AS outcome,
    agentstarttime         AS chat_started,
    agentendtime           AS chat_ended,
    agentelapsedtimems     AS elapsed_ms,
    agentturns             AS session_messages,
    agentinputtokens       AS session_input_tokens,
    agentcachedinputtokens AS session_cached_input_tokens,
    agentoutputtokens      AS session_output_tokens,
    agentcost              AS session_cost,
    agentcostunit          AS cost_unit,
    year, month, day
FROM traces
WHERE type = 'agent'
  AND agentstarttime IS NOT NULL;
