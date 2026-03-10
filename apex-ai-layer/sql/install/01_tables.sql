-- ============================================================================
-- APEX AI Layer - Database Tables
-- Version: 1.0
-- Schema: APEX_AI
-- ============================================================================

PROMPT >> Creating APEX_AI_INTERACTIONS table...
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

COMMENT ON TABLE apex_ai_interactions IS 'Conversation history and audit log for all AI interactions';
COMMENT ON COLUMN apex_ai_interactions.use_case_code IS 'Links to prompt_templates.use_case_code (GEN_IR_SQL, IMPROVE_PAGE, etc.)';
COMMENT ON COLUMN apex_ai_interactions.status IS 'SUCCESS, ERROR, TIMEOUT';

CREATE INDEX idx_ai_interact_session ON apex_ai_interactions(session_id);
CREATE INDEX idx_ai_interact_app ON apex_ai_interactions(app_id, page_id);
CREATE INDEX idx_ai_interact_created ON apex_ai_interactions(created_at DESC);

-- ============================================================================
PROMPT >> Creating APEX_AI_PROMPT_TEMPLATES table...
CREATE TABLE apex_ai_prompt_templates (
  template_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  use_case_code    VARCHAR2(50) UNIQUE NOT NULL,
  template_name    VARCHAR2(200),
  system_prompt    CLOB,
  is_active        VARCHAR2(1) DEFAULT 'Y' CHECK (is_active IN ('Y','N')),
  version          NUMBER DEFAULT 1,
  updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP,
  updated_by       VARCHAR2(100)
);

COMMENT ON TABLE apex_ai_prompt_templates IS 'System prompt templates for each AI use case';

-- ============================================================================
PROMPT >> Creating APEX_AI_ARTIFACTS table...
CREATE TABLE apex_ai_artifacts (
  artifact_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  interaction_id   NUMBER REFERENCES apex_ai_interactions(interaction_id),
  artifact_type    VARCHAR2(50),
  artifact_content CLOB,
  applied_flag     VARCHAR2(1) DEFAULT 'N' CHECK (applied_flag IN ('Y','N')),
  applied_at       TIMESTAMP,
  applied_by       VARCHAR2(100)
);

COMMENT ON TABLE apex_ai_artifacts IS 'Generated artifacts (SQL, JSON, validations) from AI responses';
COMMENT ON COLUMN apex_ai_artifacts.artifact_type IS 'SQL, PAGE_JSON, VALIDATION, PROCESS, DYNAMIC_ACTION';

CREATE INDEX idx_ai_artifact_interact ON apex_ai_artifacts(interaction_id);

-- ============================================================================
PROMPT >> Creating APEX_AI_CONFIG table...
CREATE TABLE apex_ai_config (
  config_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  config_key       VARCHAR2(100) UNIQUE NOT NULL,
  config_value     VARCHAR2(4000),
  config_clob      CLOB,
  description      VARCHAR2(500),
  updated_at       TIMESTAMP DEFAULT SYSTIMESTAMP,
  updated_by       VARCHAR2(100)
);

COMMENT ON TABLE apex_ai_config IS 'Configuration settings for the AI Layer (API keys, model defaults, etc.)';

-- Insert default config
INSERT INTO apex_ai_config (config_key, config_value, description)
VALUES ('API_MODEL', 'claude-sonnet-4-20250514', 'Default Claude model to use');

INSERT INTO apex_ai_config (config_key, config_value, description)
VALUES ('API_MAX_TOKENS', '4096', 'Default max tokens for API responses');

INSERT INTO apex_ai_config (config_key, config_value, description)
VALUES ('API_VERSION', '2023-06-01', 'Anthropic API version header');

INSERT INTO apex_ai_config (config_key, config_value, description)
VALUES ('API_BASE_URL', 'https://api.anthropic.com/v1/messages', 'Claude API endpoint URL');

INSERT INTO apex_ai_config (config_key, config_value, description)
VALUES ('MAX_CALLS_PER_SESSION', '50', 'Rate limit: max AI calls per APEX session');

INSERT INTO apex_ai_config (config_key, config_value, description)
VALUES ('CONTEXT_MAX_TOKENS', '6000', 'Max tokens for context payload');

COMMIT;

PROMPT >> Tables created successfully!
