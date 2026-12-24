# Agent Usage Trend

This report tracks how much your developers use coding agents through Moderne month by month: how many chats they have, how many people have them, and how many tokens those chats use.

## Data Source

This report uses trace data produced by `mod <agent> chat`, such as `mod claude chat`. The CLI writes one row each time a chat ends. The query reads `traces` directly, so you can copy the file and run it. It filters on the command `type` it needs. The columns are already typed, so there are no casts.

The [trace.csv reference](https://docs.moderne.io/user-documentation/moderne-cli/references/trace-csv/#agent-fields) describes every column.

## What This Report Shows

The report gives a monthly (or weekly) view of agent usage:

| Metric | Description |
|--------|-------------|
| **Chats** | Number of chats started or resumed in the period. Each chat counts once per period |
| **Unique Users** | Number of distinct users who started or resumed a chat |
| **Messages** | Messages users sent to the agent, including the first prompt |
| **Input Tokens** | Tokens sent to the model, including those served from cache |
| **Cached Input Tokens** | The part of the input tokens served from cache |
| **Output Tokens** | Tokens the model generated |
| **Failed Launches** | Times the agent did not start or exited with an error |

Read these before you compare numbers:

- **Resumed chats are only counted for what they added.** Resuming a chat writes a new row whose messages and tokens cover the whole conversation so far. Adding the columns up would count the earlier part again, so the query subtracts it.
- **Messages and tokens are a lower bound.** They come from the agent's own transcript, and not every agent or every chat has one the CLI can read. Chats without one still count as chats.
- **Most input tokens are usually cached.** Agents send the conversation so far with every request. Compare output tokens, or input minus cached input, to see how much work the agents did.
- **A canceled chat is not a failure.** `Canceled` means the chat was stopped before the agent finished.

## Suggested Visualization

Try two charts that share a time axis: a grouped bar chart of chats and unique users, and a bar chart of output tokens. Tokens are orders of magnitude larger, so they need their own axis.

![Agent Usage Trend](images/agent-usage-trend.png)

See [agent-usage-trend.ipynb](../../dashboards/jupyter/agent-usage-trend.ipynb) for a ready-to-run Jupyter notebook that produces this visualization from [sample data](agent-usage-trend-sample-data.csv).

## Trace.csv Fields Used

| Field | Stage | Purpose |
|-------|-------|---------|
| `agentStartTime` | Agent | Time axis, grouped by month or week |
| `agentSessionId` | Agent | Identifies a chat, also after it is resumed |
| `agentId` | Agent | Identifies a chat that has no session ID |
| `agentTurns` | Agent | Messages the user sent |
| `agentInputTokens` | Agent | Tokens sent to the model |
| `agentCachedInputTokens` | Agent | Input tokens served from cache |
| `agentOutputTokens` | Agent | Tokens the model generated |
| `agentOutcome` | Agent | Count failed launches |
| `developer` | Common | Count distinct for unique users |

## Example Output

| month | chats | unique_users | messages | input_tokens | cached_input_tokens | output_tokens | failed_launches |
|-------|-------|--------------|----------|--------------|---------------------|---------------|-----------------|
| 2026-01-01 | 108 | 21 | 436 | 429100000 | 415000000 | 2514000 | 9 |
| 2026-02-01 | 134 | 26 | 553 | 548300000 | 530700000 | 3206000 | 9 |
| 2026-03-01 | 151 | 29 | 638 | 636900000 | 616800000 | 3719000 | 11 |

## Usage

Run `agent-usage-trend.sql` against your `traces` table. The SQL is written in Trino syntax. For BigQuery, see [querying on BigQuery](../../data-layer/bigquery/README.md#2-query).

To limit the period, add `WHERE agentstarttime >= TIMESTAMP '2026-01-01 00:00:00'` to the final `SELECT`. Don't filter inside the `launches` CTE: a chat resumed in the period would lose its earlier rows, and its whole history would count again.

Replace `'month'` in the `DATE_TRUNC` calls with `'week'`, `'quarter'`, or `'year'` to change the time granularity.

To compare agents, add `agentname` to the final `SELECT` and `GROUP BY`. The trace also has `agentCost`, but agents bill in different units, so only add it up per `agentCostUnit`.
