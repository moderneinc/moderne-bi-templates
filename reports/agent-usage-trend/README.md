# Agent Usage Trend

This report tracks how much your developers use coding agents through Moderne, month by month. It shows whether more people are picking them up and how heavily they use them.

## Data Source

This report uses trace data produced by `mod <agent> chat`, such as `mod claude chat`. The CLI writes one row each time a chat ends. When someone resumes a chat, the new row repeats the messages and tokens from earlier in the conversation. The query subtracts what was already counted. The query reads `traces` directly, so you can copy the file and run it. It filters on the command `type` it needs. The columns are already typed, so there are no casts.

The [trace.csv reference](https://docs.moderne.io/user-documentation/moderne-cli/references/trace-csv/#agent-fields) describes every column.

## What This Report Shows

The report gives a monthly (or weekly) view of agent usage:

| Metric | Description |
|--------|-------------|
| **Chats** | Number of distinct chats started or resumed in the period |
| **Unique Users** | Number of distinct users who started or resumed a chat |
| **Messages** | Messages users sent to the agent, including the first prompt |
| **Input Tokens** | Tokens sent to the model, including those served from cache |
| **Cached Input Tokens** | The part of the input tokens served from cache |
| **Output Tokens** | Tokens the model generated |
| **Failed Launches** | Times the agent did not start or exited with an error |

Messages and tokens will come out lower than the real numbers. The CLI gets them from the agent's own transcript, and it can't read one for every agent. Those chats still count, but if one is resumed it counts as a new chat because there's no session ID to match it to.

Most input tokens are usually cached because agents resend the whole conversation with every request. This makes output tokens the better number for comparing months.

Chats that were stopped partway (`Canceled`) don't count as failed launches.

## Suggested Visualization

Try two charts that share a time axis: a grouped bar chart of chats and unique users, and a bar chart of output tokens. To keep from flattening the other bars, it is recommended to put output tokens on a separate y-axis because their numbers are so much larger.

![Agent Usage Trend](images/agent-usage-trend.png)

See [agent-usage-trend.ipynb](../../dashboards/jupyter/agent-usage-trend.ipynb) for a ready-to-run Jupyter notebook that produces this visualization from [sample data](agent-usage-trend-sample-data.csv).

## Trace.csv Fields Used

| Field | Stage | Purpose |
|-------|-------|---------|
| `agentStartTime` | Agent | Time axis, grouped by month or week |
| `agentSessionId` | Agent | Count distinct for chats; matches a resumed chat to its earlier rows |
| `agentId` | Agent | Stands in when a chat has no session ID |
| `agentTurns` | Agent | Sum for messages |
| `agentInputTokens` | Agent | Sum for input tokens |
| `agentCachedInputTokens` | Agent | Sum for cached input tokens |
| `agentOutputTokens` | Agent | Sum for output tokens |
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

The query has no date filter and scans every agent trace you have. To report on a shorter period, add `WHERE agentstarttime >= TIMESTAMP '2026-01-01 00:00:00'` to the final `SELECT`, though the query will still scan everything. Adding it to the `launches` CTE instead would count the whole history of any chat resumed in that period. Both engines bill by bytes read. See the performance notes for [Athena](../../data-layer/athena/README.md#performance) and [BigQuery](../../data-layer/bigquery/README.md#performance).

Replace `'month'` in the `DATE_TRUNC` calls with `'week'`, `'quarter'`, or `'year'` to change the time granularity.

To compare agents, add `agentname` to the final `SELECT` and `GROUP BY`. The trace also has `agentCost`, but agents bill in different units. Only add it up per `agentCostUnit`.
