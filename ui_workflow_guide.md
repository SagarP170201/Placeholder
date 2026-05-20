# Delta Exchange - UI Workflow Guide

## Credit Isolation Setup via Snowsight UI

This guide walks through setting up daily credit isolation for two user groups
using the Snowsight web interface (no SQL required).

> **Login**: Navigate to https://app.snowflake.com and sign in with ACCOUNTADMIN role.

---

## Step 1: Create Roles

1. Navigate to **Admin** → **Users & Roles** → **Roles** tab
2. Click **+ Role**
3. Create first role:
   - Name: `MMRESEARCHDEV`
   - Comment: `Production/Engineering team`
   - Grant to: `SYSADMIN` (parent role)
   - Click **Create Role**
4. Click **+ Role** again
5. Create second role:
   - Name: `MMRESEARCH`
   - Comment: `Research team`
   - Grant to: `SYSADMIN` (parent role)
   - Click **Create Role**

---

## Step 2: Create Dedicated Warehouses

1. Navigate to **Admin** → **Warehouses**
2. Click **+ Warehouse**
3. Create Production warehouse:
   - Name: `PROD_WH`
   - Size: `Medium` (adjust based on workload)
   - Auto-suspend: `5 minutes` (300 seconds)
   - Auto-resume: ✅ Enabled
   - Comment: `Production/Engineering team warehouse`
   - Click **Create Warehouse**
4. Click **+ Warehouse** again
5. Create Research warehouse:
   - Name: `RESEARCH_WH`
   - Size: `Medium` (adjust based on workload)
   - Auto-suspend: `5 minutes` (300 seconds)
   - Auto-resume: ✅ Enabled
   - Comment: `Research team warehouse`
   - Click **Create Warehouse**

---

## Step 3: Create Resource Monitors (Daily Credit Cap)

1. Navigate to **Admin** → **Resource Monitors**
2. Click **+ Resource Monitor**
3. Create Production monitor:
   - Name: `PROD_DAILY_MONITOR`
   - Credit Quota: `<your desired daily limit>`
   - Monitor Type: `Warehouse`
   - Schedule: `Daily`
   - Start: `Immediately`
   - Warehouses: Select `PROD_WH`
   - Actions:
     - At **75%** → `Notify & Continue`
     - At **90%** → `Notify & Continue`
     - At **100%** → `Suspend Immediately`
   - Click **Create**
4. Click **+ Resource Monitor** again
5. Create Research monitor:
   - Name: `RESEARCH_DAILY_MONITOR`
   - Credit Quota: `<your desired daily limit>`
   - Monitor Type: `Warehouse`
   - Schedule: `Daily`
   - Start: `Immediately`
   - Warehouses: Select `RESEARCH_WH`
   - Actions:
     - At **75%** → `Notify & Continue`
     - At **90%** → `Notify & Continue`
     - At **100%** → `Suspend Immediately`
   - Click **Create**

---

## Step 4: Grant Warehouse Access to Roles

1. Navigate to **Admin** → **Warehouses**
2. Click on **PROD_WH** → **Privileges** tab
   - Click **+ Privilege**
   - Role: `MMRESEARCHDEV`
   - Privilege: `USAGE`
   - Click **Grant**
   - Repeat: Grant `OPERATE` to `MMRESEARCHDEV`
3. Click on **RESEARCH_WH** → **Privileges** tab
   - Click **+ Privilege**
   - Role: `MMRESEARCH`
   - Privilege: `USAGE`
   - Click **Grant**
   - Repeat: Grant `OPERATE` to `MMRESEARCH`

> **Important**: Do NOT grant `MMRESEARCH` any access to `PROD_WH` and vice versa.

---

## Step 5: Assign Users to Roles

1. Navigate to **Admin** → **Users & Roles** → **Users** tab
2. For each production/engineering user:
   - Click on the user → **Grant Role** → Select `MMRESEARCHDEV`
   - Set their **Default Warehouse** to `PROD_WH`
3. For each research user:
   - Click on the user → **Grant Role** → Select `MMRESEARCH`
   - Set their **Default Warehouse** to `RESEARCH_WH`

---

## Step 6: Verify Setup

1. **Admin** → **Resource Monitors**
   - Confirm both monitors show `Active` status
   - Confirm each is attached to the correct warehouse
   - Confirm Credit Quota = 200 and Frequency = Daily

2. **Admin** → **Warehouses**
   - Click `PROD_WH` → Privileges → Only `MMRESEARCHDEV` + `ACCOUNTADMIN`
   - Click `RESEARCH_WH` → Privileges → Only `MMRESEARCH` + `ACCOUNTADMIN`

---

## What Happens When the Limit is Reached

| Threshold | Action | Effect |
|-----------|--------|--------|
| 75% of quota | Notify | Email alert to account admins |
| 90% of quota | Notify | Second email alert |
| 100% of quota | **Suspend Immediately** | Warehouse stops, all running queries killed |

- The suspended warehouse resets at the start of the next day (UTC)
- The OTHER group's warehouse is completely unaffected
- Users on the suspended warehouse will see an error until the next day

---

## Optional: Add Email Notification Recipients

This step requires SQL (not available in UI):

```sql
ALTER RESOURCE MONITOR PROD_DAILY_MONITOR SET NOTIFY_USERS = ('prod_lead_username');
ALTER RESOURCE MONITOR RESEARCH_DAILY_MONITOR SET NOTIFY_USERS = ('research_lead_username');
```

---

## Navigation Reference

| Task | Snowsight Path |
|------|----------------|
| Manage roles | Admin → Users & Roles → Roles |
| Manage warehouses | Admin → Warehouses |
| Manage resource monitors | Admin → Resource Monitors |
| View cost/usage | Admin → Cost Management |
| Assign users to roles | Admin → Users & Roles → Users → [user] → Grant Role |
