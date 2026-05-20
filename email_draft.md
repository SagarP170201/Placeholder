Hi Team,

Following up on our discussion around credit isolation between your Production (mmResearchDev) and Research (mmResearch) teams.

I've put together a ready-to-use setup for enforcing a daily credit cap per group using Resource Monitors and dedicated warehouses. This ensures the research team cannot consume production credits and vice versa.

Repo: https://github.com/SagarP170201/Placeholder

What's included:
- credit_isolation_setup.sql — Run this in a SQL Worksheet as ACCOUNTADMIN
- ui_workflow_guide.md — Step-by-step Snowsight UI walkthrough (if you prefer clicking over SQL)
- README.md — Architecture overview and configuration options

Key points:
- Resource Monitors (not Budgets) are used because they can actually suspend warehouses at the limit
- Each group gets a dedicated warehouse with a daily hard cap that resets at midnight UTC
- Notifications fire at 75% and 90% before the suspend kicks in at 100%

Let me know if you'd like to adjust the credit quota, warehouse sizes, or add email notification recipients. Happy to hop on a call to walk through it.

Best,
Sagar

<!-- done -->
