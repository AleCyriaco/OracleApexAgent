# APEX AI Layer — Claude Code Project Prompt

## Project Overview

You are building **APEX AI Layer**, an AI-powered assistant that enables developers and functional consultants to create, modify, and document Oracle APEX pages and reports using natural language (Portuguese BR / English).

The system introspects the Oracle database schema and APEX metadata, sends context to an AI model (Claude API), and applies the generated output back into the APEX application via PL/SQL packages, REST APIs, or JSON page export manipulation.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Runtime | Oracle APEX 22.x+ |
| Database | Oracle Database 19c+ |
| AI Engine | Anthropic Claude API (claude-sonnet-4-20250514) |
| Backend | PL/SQL + APEX REST Enabled SQL |
| Frontend | APEX Dynamic Actions + JavaScript |
| Integration | APEX_WEB_SERVICE / UTL_HTTP for Claude API calls |
| Schema Introspection | ALL_TABLES, ALL_COLUMNS, APEX_APPLICATION_* views |

---

## Repository Structure

```
apex-ai-layer/
├── CLAUDE.md                    ← this file
├── README.md
├── sql/
│   ├── install/
│   │   ├── 01_tables.sql        ← conversation history, prompt templates
│   │   ├── 02_sequences.sql
│   │   └── 03_grants.sql
│   ├── packages/
│   │   ├── apex_ai_pkg.pks      ← main package spec
│   │   ├── apex_ai_pkg.pkb      ← main package body
│   │   ├── apex_schema_pkg.pks  ← schema introspection
│   │   ├── apex_schema_pkg.pkb
│   │   ├── apex_page_pkg.pks    ← page/report generation
│   │   └── apex_page_pkg.pkb
│   ├── views/
│   │   └── apex_ai_context_v.sql ← joined metadata view
│   └── seed/
│       └── prompt_templates.sql  ← system prompts for each use case
├── apex/
│   ├── f_apex_ai_layer.sql      ← APEX app export (supporting UI)
│   └── pages/
│       └── plugin_ai_chat.sql   ← Dynamic Action Plugin
├── api/
│   ├── rest_module.sql          ← ORDS REST module for external calls
│   └── openapi.yaml             ← API spec
├── docs/
│   ├── architecture.md
│   ├── use-cases.md
│   └── prompt-engineering.md
└── tests/
    ├── test_schema_introspection.sql
    ├── test_claude_api_call.sql
    └── test_page_generation.sql
```

---

## Core Modules

### 1. `apex_schema_pkg` — Schema Introspection

Responsible for building the context payload sent to Claude.

```sql
-- Key functions to implement:
FUNCTION get_table_context(p_table_name VARCHAR2) RETURN CLOB;
-- Returns: column names, types, comments, PKs, FKs, sample data (5 rows)

FUNCTION get_apex_page_context(p_app_id NUMBER, p_page_id NUMBER) RETURN CLOB;
-- Returns: page metadata, regions, items, processes from APEX_APPLICATION_* views

FUNCTION get_full_schema_summary RETURN CLOB;
-- Returns: compact JSON with all tables/columns for RAG chunking

FUNCTION build_context_payload(
  p_app_id    NUMBER,
  p_page_id   NUMBER DEFAULT NULL,
  p_tables    APEX_T_VARCHAR2 DEFAULT NULL
) RETURN CLOB;
-- Assembles final context JSON to inject into Claude system prompt
```

**Key metadata views to query:**
- `APEX_APPLICATION_PAGES` — page list
- `APEX_APPLICATION_PAGE_REGIONS` — regions per page
- `APEX_APPLICATION_PAGE_ITEMS` — form items
- `APEX_APPLICATION_PAGE_RPT_COLS` — IR columns
- `APEX_APPLICATION_LIST_ENTRIES` — navigation
- `ALL_TAB_COLUMNS`, `ALL_CONSTRAINTS`, `ALL_COL_COMMENTS`

---

### 2. `apex_ai_pkg` — Claude API Integration

Handles all communication with the Anthropic API.

```sql
-- Key functions to implement:
FUNCTION call_claude_api(
  p_system_prompt  CLOB,
  p_user_message   CLOB,
  p_model          VARCHAR2 DEFAULT 'claude-sonnet-4-20250514',
  p_max_tokens     NUMBER   DEFAULT 4096
) RETURN CLOB;
-- Uses UTL_HTTP or APEX_WEB_SERVICE to POST to https://api.anthropic.com/v1/messages
-- Returns: raw JSON response

FUNCTION extract_response_text(p_api_response CLOB) RETURN CLOB;
-- Parses JSON and returns content[0].text

PROCEDURE log_interaction(
  p_session_id    VARCHAR2,
  p_user_message  CLOB,
  p_ai_response   CLOB,
  p_use_case      VARCHAR2,
  p_tokens_used   NUMBER
);
-- Saves to APEX_AI_INTERACTIONS table for audit and RAG history
```

**API call structure:**
```json
POST https://api.anthropic.com/v1/messages
Headers:
  x-api-key: <stored in APEX_CREDENTIAL or encrypted column>
  anthropic-version: 2023-06-01
  content-type: application/json

Body:
{
  "model": "claude-sonnet-4-20250514",
  "max_tokens": 4096,
  "system": "<schema context + APEX metadata + instructions>",
  "messages": [{"role": "user", "content": "<user request>"}]
}
```

**Security:** Store the API key using `APEX_CREDENTIAL` or an encrypted table column — never hardcoded.

---

### 3. `apex_page_pkg` — Page & Report Generation

Applies AI-generated output to the APEX application.

```sql
-- Key functions to implement:
FUNCTION generate_ir_sql(
  p_description  VARCHAR2,
  p_app_id       NUMBER,
  p_context      CLOB
) RETURN CLOB;
-- Returns: validated SELECT statement for an Interactive Report

PROCEDURE create_report_page(
  p_app_id       NUMBER,
  p_description  VARCHAR2,
  p_page_alias   VARCHAR2
);
-- Calls AI → gets SQL + page spec → applies via APEX_APPLICATION_INSTALL

FUNCTION suggest_page_improvements(
  p_app_id   NUMBER,
  p_page_id  NUMBER
) RETURN CLOB;
-- Returns: JSON array of suggested changes with rationale

FUNCTION generate_page_json(
  p_description  VARCHAR2,
  p_app_id       NUMBER
) RETURN CLOB;
-- Returns: APEX page JSON export format (importable via APEX_APPLICATION_INSTALL)
```

---

## System Prompts (Prompt Engineering)

Store all system prompts in the `PROMPT_TEMPLATES` table with a `USE_CASE_CODE` column.

### Template: `GEN_IR_SQL`
```
You are an Oracle APEX SQL expert assistant. Your task is to generate a valid Oracle SQL SELECT statement for an Interactive Report.

RULES:
- Output ONLY the SQL statement, no explanation, no markdown fences
- Use only tables and columns present in the schema context provided
- Always include meaningful column aliases in Portuguese (BR)
- Apply appropriate JOINs based on FK relationships in the context
- Add WHERE 1=1 at the end to allow APEX filter appending
- Never use ROWNUM; use FETCH FIRST or let APEX handle pagination
- Format dates with TO_CHAR using 'DD/MM/YYYY' or 'DD/MM/YYYY HH24:MI'

SCHEMA CONTEXT:
{schema_context}

APEX APP CONTEXT:
{apex_context}
```

### Template: `IMPROVE_PAGE`
```
You are an Oracle APEX UX specialist. Analyze the page metadata provided and suggest concrete improvements.

RULES:
- Return a JSON array only, no markdown, no explanation outside JSON
- Each item: {"type": "...", "target": "...", "suggestion": "...", "priority": "high|medium|low"}
- Types allowed: layout, performance, ux, accessibility, mobile, security
- Be specific: reference actual item names, region names from the context
- Suggest APEX-native solutions (Dynamic Actions, Validations, Computations)
- Write suggestions in Portuguese BR

PAGE CONTEXT:
{page_context}
```

### Template: `EXPLAIN_PAGE`
```
You are an Oracle APEX documentation assistant. Generate a clear technical description of what this APEX page does.

RULES:
- Write in Portuguese BR
- Structure: Purpose → Data Sources → Main Regions → Key Interactions → Integrations
- Be concise (max 300 words)
- Mention PL/SQL processes and Dynamic Actions found in the context

PAGE CONTEXT:
{page_context}
```

---

## Database Tables

```sql
-- Conversation history and audit
CREATE TABLE apex_ai_interactions (
  interaction_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id       VARCHAR2(100),
  app_id           NUMBER,
  page_id          NUMBER,
  use_case_code    VARCHAR2(50),
  user_message     CLOB,
  ai_response      CLOB,
  tokens_input     NUMBER,
  tokens_output    NUMBER,
  model_used       VARCHAR2(100),
  status           VARCHAR2(20) DEFAULT 'SUCCESS',
  error_message    VARCHAR2(4000),
  created_at       TIMESTAMP DEFAULT SYSTIMESTAMP,
  created_by       VARCHAR2(100) DEFAULT SYS_CONTEXT('APEX$SESSION','APP_USER')
);

-- Prompt templates
CREATE TABLE apex_ai_prompt_templates (
  template_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  use_case_code    VARCHAR2(50) UNIQUE NOT NULL,
  template_name    VARCHAR2(200),
  system_prompt    CLOB,
  is_active        VARCHAR2(1) DEFAULT 'Y',
  version          NUMBER DEFAULT 1,
  updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- Generated artifacts (SQL, JSON, etc.)
CREATE TABLE apex_ai_artifacts (
  artifact_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  interaction_id   NUMBER REFERENCES apex_ai_interactions,
  artifact_type    VARCHAR2(50),  -- SQL, PAGE_JSON, VALIDATION, PROCESS
  artifact_content CLOB,
  applied_flag     VARCHAR2(1) DEFAULT 'N',
  applied_at       TIMESTAMP,
  applied_by       VARCHAR2(100)
);
```

---

## APEX UI Component

Build a floating **AI Chat Panel** as a Dynamic Action Plugin:

- Trigger: Button "✨ AI Assistant" on every page (Universal Theme component)
- Input: Text area for natural language request
- Context picker: checkbox to include current page context / select tables
- Output panel: shows AI response with syntax highlighting
- Action buttons: **Copy SQL**, **Apply to Page** (calls REST endpoint), **Save as Template**
- History: accordion showing last 10 interactions for the session

---

## Use Cases to Implement (Priority Order)

| # | Use Case | Input | Output |
|---|---|---|---|
| 1 | Generate IR SQL | Natural language description | Oracle SELECT statement |
| 2 | Explain Page | App ID + Page ID | Portuguese documentation |
| 3 | Suggest Improvements | App ID + Page ID | JSON array of suggestions |
| 4 | Add Filter to Report | Description of filter | Dynamic Action + SQL modification |
| 5 | Generate Dashboard Page | KPI description + tables | Full APEX page JSON |
| 6 | Document Full App | App ID | Markdown report of all pages |
| 7 | Detect Slow Queries | App ID | List of queries + index suggestions |
| 8 | Generate Validations | Item name + business rule | PL/SQL validation code |

---

## Development Guidelines

### PL/SQL Standards
- All packages must have a spec (`.pks`) and body (`.pkb`)
- Use `APEX_DEBUG.MESSAGE` for logging inside APEX context
- Handle `UTL_HTTP` exceptions explicitly — log and re-raise with context
- JSON parsing via `APEX_JSON` package (avoid `JSON_TABLE` for portability)
- All CLOBs must be properly initialized before concatenation

### SQL Generation Safety
- Always validate generated SQL with `DBMS_SQL.PARSE` before returning to user
- Strip any DDL/DML keywords from AI-generated SQL (only SELECT allowed for reports)
- Use bind variables pattern — never concatenate user input into SQL

### API Key Management
```sql
-- Store encrypted, never plain text
-- Option A: APEX Web Credentials (preferred)
APEX_CREDENTIAL.SET_PERSISTENT_CREDENTIALS(
  p_credential_static_id => 'CLAUDE_API_KEY',
  p_username             => 'api_key',
  p_password             => :api_key_value
);

-- Option B: Encrypted column
UPDATE apex_ai_config 
SET api_key_encrypted = DBMS_CRYPTO.ENCRYPT(
  UTL_RAW.CAST_TO_RAW(:api_key),
  DBMS_CRYPTO.ENCRYPT_AES256 + DBMS_CRYPTO.CHAIN_CBC + DBMS_CRYPTO.PAD_PKCS5,
  :encryption_key
);
```

### Testing
- Each package must have a corresponding test script in `/tests/`
- Test Claude API connectivity first: `test_claude_api_call.sql`
- Test with real schema before mocked data
- Validate SQL output against `DBMS_SQL.PARSE` in every test

---

## Context Window Management

Oracle schemas can be large. Use this chunking strategy:

1. **Full schema summary** (always included): table names + column count only (~500 tokens)
2. **Relevant tables** (on demand): full column details for tables mentioned or inferred from request (~1000 tokens per table)
3. **Current page context** (when editing): regions, items, processes (~800 tokens)
4. **Conversation history**: last 3 turns only

Target: keep total context under **6000 tokens** to leave room for generation.

---

## Getting Started

```bash
# 1. Clone and configure
git clone <repo>
cd apex-ai-layer

# 2. Install database objects (connect as schema owner)
sqlplus schema_owner/password@db @sql/install/01_tables.sql
sqlplus schema_owner/password@db @sql/install/02_sequences.sql
sqlplus schema_owner/password@db @sql/packages/apex_schema_pkg.pks
sqlplus schema_owner/password@db @sql/packages/apex_schema_pkg.pkb
sqlplus schema_owner/password@db @sql/packages/apex_ai_pkg.pks
sqlplus schema_owner/password@db @sql/packages/apex_ai_pkg.pkb
sqlplus schema_owner/password@db @sql/packages/apex_page_pkg.pks
sqlplus schema_owner/password@db @sql/packages/apex_page_pkg.pkb

# 3. Seed prompt templates
sqlplus schema_owner/password@db @sql/seed/prompt_templates.sql

# 4. Import APEX app
# Import apex/f_apex_ai_layer.sql via APEX App Builder > Import

# 5. Configure API key via APEX App > AI Layer Admin page
```

---

## Out of Scope (v1)

- Automatic deployment to production without human review
- Modification of existing PL/SQL business logic packages
- Multi-workspace support
- Fine-tuning or custom model training
- Real-time collaborative editing

---

## Key Constraints

- All AI-generated SQL must be reviewed by a developer before "Apply to Page"
- No DDL or DML generation — read-only SQL for reports only (v1)
- API calls are logged and auditable — no anonymous usage
- Rate limiting: max 50 AI calls per APEX session
