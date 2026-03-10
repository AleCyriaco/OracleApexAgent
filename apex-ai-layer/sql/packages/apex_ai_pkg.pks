CREATE OR REPLACE PACKAGE apex_ai_pkg
AUTHID CURRENT_USER
AS
  -- ============================================================================
  -- APEX AI Layer - Claude API Integration Package
  -- Purpose: Handle all communication with Anthropic Claude API
  -- ============================================================================

  -- Call Claude API and return raw JSON response
  FUNCTION call_claude_api(
    p_system_prompt  IN CLOB,
    p_user_message   IN CLOB,
    p_model          IN VARCHAR2 DEFAULT NULL,  -- uses config default if NULL
    p_max_tokens     IN NUMBER   DEFAULT NULL   -- uses config default if NULL
  ) RETURN CLOB;

  -- Extract text content from Claude API response JSON
  FUNCTION extract_response_text(
    p_api_response IN CLOB
  ) RETURN CLOB;

  -- Extract token usage from Claude API response
  PROCEDURE extract_token_usage(
    p_api_response  IN  CLOB,
    p_input_tokens  OUT NUMBER,
    p_output_tokens OUT NUMBER
  );

  -- Log an interaction to the audit table
  PROCEDURE log_interaction(
    p_session_id    IN VARCHAR2,
    p_app_id        IN NUMBER    DEFAULT NULL,
    p_page_id       IN NUMBER    DEFAULT NULL,
    p_use_case_code IN VARCHAR2,
    p_user_message  IN CLOB,
    p_ai_response   IN CLOB,
    p_tokens_input  IN NUMBER    DEFAULT NULL,
    p_tokens_output IN NUMBER    DEFAULT NULL,
    p_model_used    IN VARCHAR2  DEFAULT NULL,
    p_status        IN VARCHAR2  DEFAULT 'SUCCESS',
    p_error_message IN VARCHAR2  DEFAULT NULL,
    p_interaction_id OUT NUMBER
  );

  -- Get a config value from apex_ai_config table
  FUNCTION get_config(
    p_key IN VARCHAR2
  ) RETURN VARCHAR2;

  -- Set/update a config value
  PROCEDURE set_config(
    p_key   IN VARCHAR2,
    p_value IN VARCHAR2
  );

  -- High-level function: send a use-case request with auto context building
  FUNCTION ask_ai(
    p_use_case_code IN VARCHAR2,
    p_user_message  IN CLOB,
    p_app_id        IN NUMBER          DEFAULT NULL,
    p_page_id       IN NUMBER          DEFAULT NULL,
    p_tables        IN APEX_T_VARCHAR2 DEFAULT NULL
  ) RETURN CLOB;

  -- Check rate limit for current session
  FUNCTION check_rate_limit(
    p_session_id IN VARCHAR2
  ) RETURN BOOLEAN;

END apex_ai_pkg;
/
