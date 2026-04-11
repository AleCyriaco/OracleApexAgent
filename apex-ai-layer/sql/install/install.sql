-- ============================================================================
-- APEX AI Layer - Master Install Script
-- Run as schema owner (APEX_AI) after grants are applied
-- Usage: sqlplus apex_ai/password@FREEPDB1 @install.sql
-- ============================================================================

SET DEFINE OFF
SET VERIFY OFF
SET FEEDBACK ON
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT ============================================================
PROMPT  APEX AI Layer - Full Installation
PROMPT ============================================================

-- Step 1: Tables
PROMPT
PROMPT [1/6] Installing tables...
@@01_tables.sql

-- Step 2: Sequences
PROMPT
PROMPT [2/6] Installing sequences...
@@02_sequences.sql

-- Step 3: Views
PROMPT
PROMPT [3/6] Installing views...
@@../../views/apex_ai_context_v.sql

-- Step 4: Package specs
PROMPT
PROMPT [4/6] Installing package specs...
@@../../packages/apex_schema_pkg.pks
@@../../packages/apex_ai_pkg.pks
@@../../packages/apex_page_pkg.pks

-- Step 5: Package bodies
PROMPT
PROMPT [5/6] Installing package bodies...
@@../../packages/apex_schema_pkg.pkb
@@../../packages/apex_ai_pkg.pkb
@@../../packages/apex_page_pkg.pkb

-- Step 6: Seed data
PROMPT
PROMPT [6/6] Seeding prompt templates...
@@../../seed/prompt_templates.sql

PROMPT
PROMPT ============================================================
PROMPT  Installation completed successfully!
PROMPT
PROMPT  Next steps:
PROMPT  1. Import apex/f_apex_ai_layer.sql via APEX App Builder
PROMPT  2. Run api/rest_module.sql as ORDS-enabled user
PROMPT  3. Set CLAUDE_API_KEY in the Admin page (App > Page 3)
PROMPT ============================================================
