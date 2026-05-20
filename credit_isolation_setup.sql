-- ============================================
-- Delta Exchange: Credit Isolation Setup
-- Enforces daily credit cap per user group
-- using Resource Monitors + Warehouse Isolation
-- ============================================
-- Required role: ACCOUNTADMIN
-- ============================================

USE ROLE ACCOUNTADMIN;

-- Step 1: Create roles for each user group
CREATE ROLE IF NOT EXISTS MMRESEARCHDEV
    COMMENT = 'Delta Exchange - Production/Engineering team';

CREATE ROLE IF NOT EXISTS MMRESEARCH
    COMMENT = 'Delta Exchange - Research team';

-- Grant roles to SYSADMIN for proper RBAC hierarchy
GRANT ROLE MMRESEARCH TO ROLE SYSADMIN;
GRANT ROLE MMRESEARCHDEV TO ROLE SYSADMIN;

-- Step 2: Create dedicated warehouses per group
CREATE WAREHOUSE IF NOT EXISTS PROD_WH
    WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND = 300
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Delta Exchange - Production/Engineering team warehouse';

CREATE WAREHOUSE IF NOT EXISTS RESEARCH_WH
    WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND = 300
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Delta Exchange - Research team warehouse';

-- Step 3: Create Resource Monitors with daily credit hard cap
-- >> Set CREDIT_QUOTA to your desired daily limit per group
CREATE RESOURCE MONITOR PROD_DAILY_MONITOR
    WITH CREDIT_QUOTA = <YOUR_DAILY_LIMIT>
    FREQUENCY = DAILY
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS
        ON 75 PERCENT DO NOTIFY
        ON 90 PERCENT DO NOTIFY
        ON 100 PERCENT DO SUSPEND_IMMEDIATE;

CREATE RESOURCE MONITOR RESEARCH_DAILY_MONITOR
    WITH CREDIT_QUOTA = <YOUR_DAILY_LIMIT>
    FREQUENCY = DAILY
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS
        ON 75 PERCENT DO NOTIFY
        ON 90 PERCENT DO NOTIFY
        ON 100 PERCENT DO SUSPEND_IMMEDIATE;

-- Step 4: Attach Resource Monitors to warehouses
ALTER WAREHOUSE PROD_WH SET RESOURCE_MONITOR = PROD_DAILY_MONITOR;
ALTER WAREHOUSE RESEARCH_WH SET RESOURCE_MONITOR = RESEARCH_DAILY_MONITOR;

-- Step 5: Grant warehouse access to respective roles only
GRANT USAGE ON WAREHOUSE PROD_WH TO ROLE MMRESEARCHDEV;
GRANT OPERATE ON WAREHOUSE PROD_WH TO ROLE MMRESEARCHDEV;

GRANT USAGE ON WAREHOUSE RESEARCH_WH TO ROLE MMRESEARCH;
GRANT OPERATE ON WAREHOUSE RESEARCH_WH TO ROLE MMRESEARCH;

-- Step 6: Ensure no cross-access (revoke if any pre-existing grants)
REVOKE USAGE ON WAREHOUSE PROD_WH FROM ROLE MMRESEARCH;
REVOKE USAGE ON WAREHOUSE RESEARCH_WH FROM ROLE MMRESEARCHDEV;

-- Step 7 (Optional): Set notification recipients
-- Replace with actual usernames who should receive alerts
-- ALTER RESOURCE MONITOR PROD_DAILY_MONITOR SET NOTIFY_USERS = ('prod_lead');
-- ALTER RESOURCE MONITOR RESEARCH_DAILY_MONITOR SET NOTIFY_USERS = ('research_lead');

-- Step 8: Verify setup
SHOW RESOURCE MONITORS;
SHOW GRANTS ON WAREHOUSE PROD_WH;
SHOW GRANTS ON WAREHOUSE RESEARCH_WH;

-- done
