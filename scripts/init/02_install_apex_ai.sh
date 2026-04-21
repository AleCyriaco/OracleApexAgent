#!/bin/bash
# ============================================================================
# APEX AI Layer - Install DB objects (runs once on first container start)
# ============================================================================

set -e

SCHEMA="${APEX_AI_SCHEMA:-APEX_AI}"
SCHEMA_PWD="${APEX_AI_PASSWORD:-ApexAI_P@ssw0rd}"
PDB="${ORACLE_PDB:-FREEPDB1}"
CLAUDE_API_KEY="${CLAUDE_API_KEY:-}"
CLAUDE_MODEL="${CLAUDE_MODEL:-claude-sonnet-4-20250514}"
INSTALL_DIR=/opt/oracle/apex-ai-layer/sql/install

echo "============================================================"
echo " Installing APEX AI Layer DB objects..."
echo "============================================================"

sqlplus -S "${SCHEMA}"/"${SCHEMA_PWD}"@localhost:1521/"${PDB}" <<EOF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET DEFINE OFF

@${INSTALL_DIR}/01_tables.sql
@${INSTALL_DIR}/02_sequences.sql

-- Views
@/opt/oracle/apex-ai-layer/sql/views/apex_ai_context_v.sql

-- Package specs
@/opt/oracle/apex-ai-layer/sql/packages/apex_schema_pkg.pks
@/opt/oracle/apex-ai-layer/sql/packages/apex_ai_pkg.pks
@/opt/oracle/apex-ai-layer/sql/packages/apex_page_pkg.pks

-- Package bodies
@/opt/oracle/apex-ai-layer/sql/packages/apex_schema_pkg.pkb
@/opt/oracle/apex-ai-layer/sql/packages/apex_ai_pkg.pkb
@/opt/oracle/apex-ai-layer/sql/packages/apex_page_pkg.pkb

-- Seed data
@/opt/oracle/apex-ai-layer/sql/seed/prompt_templates.sql

EXIT 0;
EOF

echo "DB objects installed."

# ----------------------------------------------------------------
# Store Claude API key if provided
# ----------------------------------------------------------------
if [ -n "${CLAUDE_API_KEY}" ]; then
  echo "Storing Claude API key in config..."
  sqlplus -S "${SCHEMA}"/"${SCHEMA_PWD}"@localhost:1521/"${PDB}" <<EOF2
WHENEVER SQLERROR CONTINUE
BEGIN
  MERGE INTO apex_ai_config c
  USING (SELECT 'API_KEY' AS k FROM dual) s ON (c.config_key = s.k)
  WHEN MATCHED THEN UPDATE SET config_value = '${CLAUDE_API_KEY}', updated_at = SYSTIMESTAMP
  WHEN NOT MATCHED THEN INSERT (config_key, config_value, description)
    VALUES ('API_KEY', '${CLAUDE_API_KEY}', 'Anthropic Claude API Key');

  MERGE INTO apex_ai_config c
  USING (SELECT 'API_MODEL' AS k FROM dual) s ON (c.config_key = s.k)
  WHEN MATCHED THEN UPDATE SET config_value = '${CLAUDE_MODEL}', updated_at = SYSTIMESTAMP
  WHEN NOT MATCHED THEN INSERT (config_key, config_value, description)
    VALUES ('API_MODEL', '${CLAUDE_MODEL}', 'Default Claude model');

  COMMIT;
END;
/
EXIT 0;
EOF2
  echo "API key stored."
else
  echo "CLAUDE_API_KEY not set - configure it via the Admin page after APEX import."
fi

echo "============================================================"
echo " Init script 02 completed."
echo "============================================================"
