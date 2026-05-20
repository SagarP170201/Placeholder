# Delta Exchange - Credit Isolation Between User Groups

## Problem
Research team consuming all daily credits, leaving none for production workloads.

## Solution
Warehouse-level isolation with Resource Monitors enforcing a configurable daily credit cap per group.

## Architecture

```
mmResearchDev role  →  PROD_WH       →  PROD_DAILY_MONITOR (<YOUR_DAILY_LIMIT> credits/day)
mmResearch role     →  RESEARCH_WH   →  RESEARCH_DAILY_MONITOR (<YOUR_DAILY_LIMIT> credits/day)
```

## How It Works
- Each group gets a **dedicated warehouse** — no shared compute
- Each warehouse has a **Resource Monitor** with `SUSPEND_IMMEDIATE` at 100% quota
- Notifications fire at 75% and 90% as early warning
- If one group hits their limit, their warehouse suspends — the other group is unaffected

## Why Resource Monitors (not Budgets)?
- **Budgets** only notify — they cannot suspend warehouses
- **Resource Monitors** can enforce hard daily/weekly/monthly credit caps with suspend action

## Prerequisites
- `ACCOUNTADMIN` role (or role with `CREATE WAREHOUSE` + `CREATE RESOURCE MONITOR`)
- Adjust warehouse sizes based on workload requirements

## Usage
Run `credit_isolation_setup.sql` in a Snowflake SQL Worksheet as ACCOUNTADMIN.

## Configuration
| Parameter | Value | Adjustable |
|-----------|-------|------------|
| Daily credit quota | `<YOUR_DAILY_LIMIT>` | Set `CREDIT_QUOTA` in resource monitor |
| Warehouse size | MEDIUM | Change `WAREHOUSE_SIZE` per workload |
| Auto-suspend | 300s (5 min) | Change `AUTO_SUSPEND` |
| Notify thresholds | 75%, 90% | Modify triggers |
