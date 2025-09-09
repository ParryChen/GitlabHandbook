---
title: "Snowflake AI Functions: Usage and Cost Management Guide"
description: "How to use Snowflake AI Functions effectively while managing costs and token consumption in GitLab's Enterprise Data Platform"
---

## What and Why

Snowflake AI Functions are built-in machine learning capabilities that enable data analysts and engineers to perform advanced analytics directly within our [Enterprise Data Warehouse](/handbook/enterprise-data/platform/snowflake/). These functions leverage Snowflake's native AI/ML capabilities to provide insights without requiring external tools or complex model deployments.

AI Functions in Snowflake allow GitLab team members to:

- Perform sentiment analysis on text data
- Extract insights from unstructured data
- Generate predictions and classifications
- Enhance data quality through intelligent data processing
- Accelerate time-to-insight for business decisions

## Purpose

This guide provides comprehensive guidance on using Snowflake AI Functions effectively while maintaining cost control. Given the token-based billing model, understanding cost implications is crucial for responsible usage within GitLab's data platform.

## Prerequisites

Before using Snowflake AI Functions, ensure you have:

- **Snowflake Access**: Follow the [Warehouse Access](/handbook/enterprise-data/platform/#warehouse-access) process
- **Required Roles**: Minimum `snowflake_analyst` role or higher depending on data sensitivity
- **Warehouse Access**: Access to appropriate compute warehouses (`dev_xs`, `dev_m`, or `reporting`)
- **Cost Awareness**: Understanding of token-based billing implications

## Understanding Tokens and Credits

### What is a Token?

A token is the smallest unit of text that AI models process, roughly equivalent to 4 characters or 3/4 of an English/text word.
Examples:

- "Hello" = ~1 token
- "Analyze this text" = ~3 tokens
- A typical email (200 words) = ~270 tokens
- A GitLab issue description (500 words) = ~670 tokens

### What are Credits?

Credits are Snowflake's billing unit for AI services and compute resources

<b>Standard Rate:</b> Credits are priced based on your Snowflake edition and region (typically $2-4 per credit for On Demand)

<b>Conversion:</b> Different models charge different rates per million tokens

<b>Current Model Rates (Credits per million tokens):</b>

- `mistral-7b:`     0.12 credits/million tokens
- `mixtral-8x7b:`    0.22 credits/million tokens
- `llama3.1-70b:`    1.21 credits/million tokens
- `llama3.3-70b:`     1.21 credits/million tokens
- `claude-4-sonnet:`  2.55 credits/million tokens
- `deepseek-r1:`      1.03 credits/million tokens
- `snowflake-arctic:` 0.84 credits/million tokens

<b>Cost Examples (Using Standard Enterprise Edition Rate)</b>


| Model | Credits per Million Tokens | Cost per Million Tokens* | Cost for 10M Tokens* |
|-------|---------------------------|--------------------------|---------------------|
| mistral-7b | 0.12 | $0.36 | $3.60 |
| llama3.1-70b | 1.21 | $3.63 | $36.30 |
| claude-4-sonnet | 2.55 | $7.65 | $76.50 |


*Based on $3.00/credit (Enterprise Edition, US regions). 


## Available AI Functions

Snowflake provides several AI functions through the CORTEX namespace:

### Text Analysis Functions

| Function | Purpose | Model Options | Typical Use Cases |
|----------|---------|---------------|-------------------|
| `SNOWFLAKE.CORTEX.SENTIMENT` | Analyze sentiment of text | Built-in sentiment model | Customer feedback, support tickets |
| `SNOWFLAKE.CORTEX.EXTRACT_ANSWER` | Extract answers from text | Various LLMs | Document Q&A, information extraction |
| `SNOWFLAKE.CORTEX.SUMMARIZE` | Generate text summaries | Various LLMs | Issue summaries, report generation |
| `SNOWFLAKE.CORTEX.TRANSLATE` | Translate between languages | Built-in translation | Internationalization analysis |
| [`SNOWFLAKE.CORTEX.COMPLETE`](https://internal.gitlab.com/handbook/enterprise-data/platform/ai_to_data/technical_documentation_ai_to_data/#snowflake-cortex-complete) | Text completion/generation | Various LLMs | Content generation, data enrichment |

### Available Models

Common models available in our Snowflake instance:

- `mistral-7b` - Efficient for most tasks, lower token consumption
- `llama3.1-70b` - Higher accuracy, higher token consumption  
- `mixtral-8x7b` - Balanced performance and cost

## Understanding Token-Based Billing

Snowflake AI services use token-based billing, distinct from standard warehouse credit billing:

- **AI Credits**: Depend on token usage (input + output tokens)
- **Warehouse Credits**: Separate billing based on runtime and warehouse size
- **Token Calculation**: Based on the specific model used and text length processed
- **Cost Variability**: Different models have different token consumption rates

## Recommended Practices for Token Counting

- Always validate token estimates using Snowflake’s built-in functions (SNOWFLAKE.CORTEX.COUNT_TOKENS).

- Concatenate prompts and data per row to precisely calculate token usage:

```sql
SELECT
    SUM(
        SNOWFLAKE.CORTEX.COUNT_TOKENS(
            'llama3.1-70b',
            'fixed prompt text here ' || data_column
        )
    ) AS total_token_usage
FROM your_table;
```

Always count tokens on the complete concatenated string (prompt + data), not separately. To avoid ±5% error or more due to token boundaries, delimiters, or encoding quirks:

Concatenate prompts and row data exactly as they will appear during inference.

Count tokens on this combined string per row and sum across all rows:

```sql
SELECT
    SUM(
        SNOWFLAKE.CORTEX.COUNT_TOKENS(
            'llama3.1-70b',
            'your prompt here ' || your_column
        )
    ) AS precise_token_estimation
FROM your_table;
```

## Managing Token Consumption

Use shorter prompts and limit input data size wherever possible.

Regularly review token usage reports:

```sql
SELECT START_TIME, END_TIME, FUNCTION_NAME, TOKENS, TOKEN_CREDITS
FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_FUNCTIONS_USAGE_HISTORY
ORDER BY TOKEN_CREDITS DESC;
```

## Model Selection and Performance

### Token Usage Comparison

Token usage varies significantly between models. Here's a practical comparison:

```sql
-- Compare token usage across models for the same text
WITH sample_text AS (
    SELECT 'Analyze customer feedback for product improvement opportunities' as text
)
SELECT 
    'mistral-7b' as model,
    SNOWFLAKE.CORTEX.COUNT_TOKENS('mistral-7b', text) as token_count
FROM sample_text
UNION ALL
SELECT 
    'llama3.1-70b' as model,
    SNOWFLAKE.CORTEX.COUNT_TOKENS('llama3.1-70b', text) as token_count
FROM sample_text
UNION ALL
SELECT 
    'mixtral-8x7b' as model,
    SNOWFLAKE.CORTEX.COUNT_TOKENS('mixtral-8x7b', text) as token_count
FROM sample_text;
```

![Token Usage Comparison](static/images/enterprise-data/snowflake-ai-function/model_comparison.png)

### Model Selection Guidelines

| Model | Best For | Token Efficiency | Accuracy | Cost |
|-------|----------|------------------|----------|------|
| `mistral-7b` | Simple classification, sentiment | High | Good | Low |
| `mixtral-8x7b` | Complex analysis, reasoning | Medium | Better | Medium |
| `llama3.1-70b` | Advanced reasoning, nuanced tasks | Low | Best | High |

**General Rule**: Start with `mistral-7b` for most tasks, upgrade to larger models only when accuracy requirements justify the additional cost.

## Cost Monitoring and Anomaly Detection

Regularly check the Account Usage views to spot anomalies:

```sql
SELECT QUERY_ID, USER_NAME, TOKEN_CREDITS
FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_FUNCTIONS_QUERY_USAGE_HISTORY
ORDER BY TOKEN_CREDITS DESC;
```

## Getting Started: 3-Step Approach

### Step 1: Test on Sample Data First

Always start with a small sample to understand function behavior and token consumption:

```sql
-- Test sentiment analysis on sample data
SELECT 
    email,
    SNOWFLAKE.CORTEX.SENTIMENT(email) as sentiment_score,
    SNOWFLAKE.CORTEX.COUNT_TOKENS('mistral-7b', email) as tokens_used
FROM RAW.AIRFLOW_STITCH.AB_USER
SAMPLE (10 ROWS)
ORDER BY tokens_used DESC;
```

### Step 2: Estimate Costs Before Full Run

Calculate estimated costs before processing your entire dataset:

```sql
-- Calculate estimated cost before processing full table
WITH sample_estimate AS (
    SELECT 
        COUNT(*) as sample_rows,
        SUM(SNOWFLAKE.CORTEX.COUNT_TOKENS(
            'mistral-7b',
            'Your prompt here: ' || your_column
        )) as sample_tokens
    FROM your_table
    SAMPLE (100 ROWS)  -- Sample 100 rows
),
cost_projection AS (
    SELECT 
        sample_tokens,
        sample_rows,
        (SELECT COUNT(*) FROM your_table) as total_rows,
        sample_tokens * total_rows / sample_rows as estimated_total_tokens
    FROM sample_estimate
)
SELECT 
    estimated_total_tokens / 1000000 as estimated_million_tokens,
    estimated_million_tokens * 1.39 as estimated_credits  -- Check current rates
FROM cost_projection;
```

### Is My Token Usage Reasonable?

| Data Volume | Expected Tokens | Reasonable Credit Range | Action Required |
|-------------|-----------------|------------------------|-----------------|
| 100 support tickets | 50K-100K | 0.05-0.14 credits | ✅ Proceed |
| 1,000 emails | 500K-1M | 0.5-1.4 credits | ✅ Proceed with monitoring |
| 10,000 issues | 5M-10M | 5-14 credits | ⚠️ Review with manager |
| 100,000+ records | 50M+ | 50+ credits | 🛑 Requires approval |

### Step 3: Process in Controlled Batches

For large datasets, process data in manageable batches:

```sql
-- Process data in daily batches
SELECT 
    date_day,
    issue_id,
    SNOWFLAKE.CORTEX.COMPLETE(
        'mistral-7b',
        'Categorize this GitLab issue: ' || title || '. Categories: bug, feature, documentation'
    ) as issue_category
FROM RAW.AIRFLOW_STITCH.AB_USER
WHERE date_day = '2024-01-01'  -- Process one day at a time
ORDER BY issue_id;
```

## Cost Management Best Practices

### Monitor Usage Regularly

```sql
-- Review recent AI function usage and costs
SELECT 
    DATE(START_TIME) as usage_date,
    FUNCTION_NAME,
    SUM(TOKENS) as total_tokens,
    SUM(TOKEN_CREDITS) as total_credits
FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_FUNCTIONS_USAGE_HISTORY
WHERE START_TIME >= CURRENT_DATE - 30
GROUP BY usage_date, FUNCTION_NAME
ORDER BY usage_date DESC, total_credits DESC;
```

### Model Selection Guidelines

Choose models based on your accuracy vs. cost requirements:

- **mistral-7b**: Best for simple tasks, lowest cost
- **mixtral-8x7b**: Good balance of performance and cost
- **llama3.1-70b**: Highest accuracy, highest cost

### Token Optimization Tips

1. **Shorter Prompts**: Use concise, specific prompts
2. **Data Filtering**: Apply WHERE clauses before AI functions
3. **Batch Processing**: Process similar data together
4. **Result Caching**: Store results to avoid reprocessing

## Troubleshooting

### Common Issues

#### High Token Consumption

**Problem**: Unexpectedly high credit usage
**Solutions**:

- Use `COUNT_TOKENS` to estimate before running
- Switch to smaller models for simple tasks
- Optimize prompt length
- Filter data more aggressively

#### Function Timeouts

**Problem**: AI function queries timing out
**Solutions**:

- Use larger warehouses (`dev_m` instead of `dev_xs`)
- Process smaller batches
- Simplify prompts

#### Inconsistent Results

**Problem**: AI functions returning inconsistent outputs
**Solutions**:

- Use more specific prompts
- Consider using larger, more accurate models
- Add examples in your prompts

# Access Control Strategy -- Red Button 

![Red Button - Emergency Access Control](image.png)

## Phase 1: Complete Cortex Lockdown

In exceptional circumstances, you may need to completely disable Cortex functionality. Use the following commands responsibly, usually under guidance from the Data Platform Team or legal/compliance approval.

### Step 1.1: Emergency Lockdown at Account Level

Execute these commands as ACCOUNTADMIN to immediately block all Cortex functionality:

```sql
- Switch to ACCOUNTADMIN (required for account-level changes)
USE ROLE ACCOUNTADMIN;

-- Block all models at account level (emergency shutoff)
ALTER ACCOUNT SET CORTEX_MODELS_ALLOWLIST = 'None';

-- Verify the setting
SHOW PARAMETERS LIKE 'CORTEX_MODELS_ALLOWLIST' IN ACCOUNT;
```
### Step 1.2: Revoke All Database Roles from PUBLIC
Remove Cortex access from the PUBLIC role, which affects all users by default:  
```sql
-- Revoke primary Cortex database roles
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER FROM ROLE PUBLIC;
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_ANALYST_USER FROM ROLE PUBLIC;
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER FROM ROLE PUBLIC;
-- Revoke imported privileges on SNOWFLAKE database
REVOKE IMPORTED PRIVILEGES ON DATABASE SNOWFLAKE FROM ROLE PUBLIC;

-- Revoke schema-level access if previously granted
REVOKE USAGE ON SCHEMA SNOWFLAKE.CORTEX FROM ROLE PUBLIC;
REVOKE USAGE ON SCHEMA SNOWFLAKE.MODELS FROM ROLE PUBLIC;
```
### Step 1.3: Revoke Model Application Roles
Remove access to specific LLM models through application roles:
```sql
-- Initialize model RBAC system (required before revoking application roles)
CALL SNOWFLAKE.MODELS.CORTEX_BASE_MODELS_REFRESH();

-- Revoke all model access from PUBLIC
REVOKE APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-ALL" FROM ROLE PUBLIC;

-- Revoke specific model application roles that may have been granted
REVOKE APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-LLAMA3.1-70B" FROM ROLE PUBLIC;
REVOKE APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-CLAUDE-3-5-SONNET" FROM ROLE PUBLIC;
REVOKE APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-MISTRAL-LARGE2" FROM ROLE PUBLIC;
REVOKE APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-GEMMA-7B" FROM ROLE PUBLIC;
```

### Step 1.4: Audit and Revoke from Existing Roles
Identify and clean up any existing Cortex permissions on custom roles:
```sql
-- Find all roles currently with Cortex access
SHOW GRANTS OF DATABASE ROLE SNOWFLAKE.CORTEX_USER;

-- Revoke from identified roles (replace 'role_name' with actual roles found)
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER FROM ROLE data_analyst;
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER FROM ROLE data_scientist;
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER FROM ROLE Engineer;

-- Check for other Cortex-related roles
SHOW GRANTS OF DATABASE ROLE SNOWFLAKE.CORTEX_ANALYST_USER;
SHOW GRANTS OF DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER;

-- Revoke as needed
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_ANALYST_USER FROM ROLE analytic_engineer;

```
### Step 1.5: Verification of Complete Lockdown
Verify that all Cortex access has been removed:
```sql
-- Check no roles have CORTEX_USER access
SELECT 
    name as database_role,
    grantee_name as granted_to_role
FROM SNOWFLAKE.ACCOUNT_USAGE.GRANTS_TO_ROLES
WHERE granted_on = 'DATABASE_ROLE' 
  AND name = 'SNOWFLAKE.CORTEX_USER'
  AND deleted_on IS NULL;
-- Should return no rows

-- Verify account-level model blocking
SHOW PARAMETERS LIKE 'CORTEX_MODELS_ALLOWLIST' IN ACCOUNT;
-- Should show 'None'

-- Test access with a non-admin role
USE ROLE PUBLIC;
SELECT SNOWFLAKE.CORTEX.COMPLETE('llama3.1-8b', 'test');
-- Should fail with permission error

-- Return to ACCOUNTADMIN for next phase
USE ROLE ACCOUNTADMIN;
```

## Phase 2: Create Controlled Access Structure
### Step 2.1: Design Role Hierarchy
Create a structured approach with different levels of Cortex access:
```sql
-- Create cortex_analyst role
CREATE ROLE IF NOT EXISTS cortex_analyst 
    COMMENT = 'Full cortex access including cortex_user and cortext analyst';
```

### Step 2.2: Establish Role Hierarchy
Set up inheritance between roles to simplify management:
```sql
-- Create role hierarchy (higher roles inherit from lower ones)
GRANT ROLE cortex_analyst TO ROLE sysadmin;
GRANT ROLE cortex_analyst TO ROLE analytic_engineer;
```

## Phase 3: Selective Cortex Access Grants

### Step 3.1: Enable Controlled Model Access

Configure the account to allow specific models for controlled access:

```sql
-- Enable specific models (replace with your organization's approved models)
ALTER ACCOUNT SET CORTEX_MODELS_ALLOWLIST = 
    'llama3.1-8b,llama3.1-70b,mistral-large2,gemma-7b,snowflake-arctic';

-- Verify the change
SHOW PARAMETERS LIKE 'CORTEX_MODELS_ALLOWLIST' IN ACCOUNT;
```
### Step 3.2: Grant Database Roles to Tier Roles
Assign appropriate Cortex database roles to your tiered access roles:
```sql
-- Basic users: Core AI functions only
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE cortex_analyst;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_ANALYST_USER TO ROLE cortex_analyst;
```
### Step 3.3: Configure Specific Model Access 
```sql
-- Initialize model RBAC system (required before granting application roles)
CALL SNOWFLAKE.MODELS.CORTEX_BASE_MODELS_REFRESH();

-- Grant specific model access to the role
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-LLAMA3.1-70B" TO ROLE cortex_analyst;
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-MISTRAL-7B" TO ROLE cortex_analyst;
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-MIXTRAL-8X7B" TO ROLE cortex_analyst;

-- All available models if not given restrive model name
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-ALL" TO ROLE cortex_analyst;
```

### Step 3.4: Grant Additional Database and Schema Access
Provide necessary database and schema privileges:
```sql
-- Grant imported privileges on SNOWFLAKE database
GRANT IMPORTED PRIVILEGES ON DATABASE SNOWFLAKE TO ROLE cortex_analyst;

-- Grant schema usage (inherited by higher roles)
GRANT USAGE ON SCHEMA SNOWFLAKE.CORTEX TO ROLE cortex_analyst;
GRANT USAGE ON SCHEMA SNOWFLAKE.MODELS TO ROLE cortex_analyst;
```
## Phase 4: User role Assignment 
### Step 4.1: Assign Users to Appropriate Roles
Grant the tiered roles to specific users based on their needs:
```sql
-- Business analysts - basic summarization and analysis
GRANT ROLE cortex_analyst TO ROLE VPRAKASH;
```

### Step 4.3: Test Access Controls
Verify that the access controls work as expected:
```sql
-- Test basic user access (should work with limited models)
USE ROLE VPRAKASH;
SELECT SNOWFLAKE.CORTEX.COMPLETE('llama3.1-8b', 'Hello, world!');
-- Should succeed

SELECT SNOWFLAKE.CORTEX.COMPLETE('deepseek-r1', 'Hello, world!');
-- Should fail - model not allowed for this role
```

### Getting Help

1. **Data Team Support**: Create an issue in the [analytics project](https://gitlab.com/gitlab-data/analytics/-/issues)
2. **Slack Channels**: 
   - `#data-engineering` for technical issues
3. **Cost Concerns**: Contact the Data Platform Team for cost optimization guidance

## Related Resources

### Internal GitLab Resources

- [Snowflake Guide](/handbook/enterprise-data/platform/snowflake/) - Main Snowflake documentation
- [dbt Guide](/handbook/enterprise-data/platform/dbt-guide/) - Data transformation best practices
- [SQL Style Guide](/handbook/enterprise-data/platform/sql-style-guide/) - SQL coding standards
- [Data Platform Overview](/handbook/enterprise-data/platform/) - Enterprise Data Platform architecture
- [Interacting with Data Using AI](https://internal.gitlab.com/handbook/enterprise-data/platform/ai_to_data/)
### External Documentation

- [Snowflake Cortex AI Functions](https://docs.snowflake.com/en/user-guide/snowflake-cortex/llm-functions)
- [Snowflake AI Function Pricing](https://docs.snowflake.com/en/user-guide/cost-understanding-ai-features)
- [Snowflake Performance Optimization](https://docs.snowflake.com/en/user-guide/performance-query)

By consistently applying these guidelines, teams can effectively leverage Snowflake AI capabilities while maintaining control over expenses.
