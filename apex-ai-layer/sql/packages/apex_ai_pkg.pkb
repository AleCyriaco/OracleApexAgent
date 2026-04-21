CREATE OR REPLACE PACKAGE BODY apex_ai_pkg
AS
  -- ============================================================================
  -- APEX AI Layer - Claude API Integration Package Body
  -- ============================================================================

  -------------------------------------------------------------------------------
  -- GET_CONFIG
  -------------------------------------------------------------------------------
  FUNCTION get_config(
    p_key IN VARCHAR2
  ) RETURN VARCHAR2
  IS
    l_value VARCHAR2(4000);
  BEGIN
    SELECT config_value INTO l_value
      FROM apex_ai_config
     WHERE config_key = UPPER(p_key);
    RETURN l_value;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END get_config;

  -------------------------------------------------------------------------------
  -- SET_CONFIG
  -------------------------------------------------------------------------------
  PROCEDURE set_config(
    p_key   IN VARCHAR2,
    p_value IN VARCHAR2
  )
  IS
  BEGIN
    MERGE INTO apex_ai_config c
    USING (SELECT UPPER(p_key) AS config_key FROM dual) s
    ON (c.config_key = s.config_key)
    WHEN MATCHED THEN
      UPDATE SET config_value = p_value, updated_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN
      INSERT (config_key, config_value, updated_at)
      VALUES (UPPER(p_key), p_value, SYSTIMESTAMP);
    COMMIT;
  END set_config;

  -------------------------------------------------------------------------------
  -- CALL_CLAUDE_API
  -------------------------------------------------------------------------------
  FUNCTION call_claude_api(
    p_system_prompt  IN CLOB,
    p_user_message   IN CLOB,
    p_model          IN VARCHAR2 DEFAULT NULL,
    p_max_tokens     IN NUMBER   DEFAULT NULL
  ) RETURN CLOB
  IS
    l_api_key     VARCHAR2(500);
    l_api_url     VARCHAR2(500);
    l_api_version VARCHAR2(50);
    l_model       VARCHAR2(100);
    l_max_tokens  NUMBER;
    l_request     CLOB;
    l_response    CLOB;
    l_escaped_system CLOB;
    l_escaped_user   CLOB;
  BEGIN
    -- Get configuration
    l_api_key     := get_config('API_KEY');
    l_api_url     := NVL(get_config('API_BASE_URL'), 'https://api.anthropic.com/v1/messages');
    l_api_version := NVL(get_config('API_VERSION'), '2023-06-01');
    l_model       := NVL(p_model, NVL(get_config('API_MODEL'), 'claude-sonnet-4-20250514'));
    l_max_tokens  := NVL(p_max_tokens, NVL(TO_NUMBER(get_config('API_MAX_TOKENS')), 4096));

    IF l_api_key IS NULL THEN
      RAISE_APPLICATION_ERROR(-20001, 'API key not configured. Set API_KEY in APEX_AI_CONFIG table.');
    END IF;

    -- Escape JSON special characters in prompts
    l_escaped_system := REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
      p_system_prompt,
      '\', '\\'), '"', '\"'), CHR(10), '\n'), CHR(13), '\r'), CHR(9), '\t');

    l_escaped_user := REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
      p_user_message,
      '\', '\\'), '"', '\"'), CHR(10), '\n'), CHR(13), '\r'), CHR(9), '\t');

    -- Build request JSON
    DBMS_LOB.CREATETEMPORARY(l_request, TRUE);
    l_request := '{"model":"' || l_model || '",'
              || '"max_tokens":' || TO_CHAR(l_max_tokens) || ','
              || '"system":"' || l_escaped_system || '",'
              || '"messages":[{"role":"user","content":"' || l_escaped_user || '"}]}';

    -- Set HTTP headers for Claude API
    APEX_WEB_SERVICE.G_REQUEST_HEADERS.DELETE;
    APEX_WEB_SERVICE.G_REQUEST_HEADERS(1).name  := 'x-api-key';
    APEX_WEB_SERVICE.G_REQUEST_HEADERS(1).value := l_api_key;
    APEX_WEB_SERVICE.G_REQUEST_HEADERS(2).name  := 'anthropic-version';
    APEX_WEB_SERVICE.G_REQUEST_HEADERS(2).value := l_api_version;
    APEX_WEB_SERVICE.G_REQUEST_HEADERS(3).name  := 'content-type';
    APEX_WEB_SERVICE.G_REQUEST_HEADERS(3).value := 'application/json';

    -- Make HTTP call using APEX_WEB_SERVICE
    -- Wallet path/pwd read from config (NULL = use OS trust store on Oracle 23ai)
    DECLARE
      l_wallet_path VARCHAR2(500) := get_config('WALLET_PATH');
      l_wallet_pwd  VARCHAR2(500) := get_config('WALLET_PWD');
    BEGIN
      IF l_wallet_path IS NOT NULL THEN
        l_response := APEX_WEB_SERVICE.MAKE_REST_REQUEST(
          p_url         => l_api_url,
          p_http_method => 'POST',
          p_body        => l_request,
          p_wallet_path => l_wallet_path,
          p_wallet_pwd  => l_wallet_pwd
        );
      ELSE
        l_response := APEX_WEB_SERVICE.MAKE_REST_REQUEST(
          p_url         => l_api_url,
          p_http_method => 'POST',
          p_body        => l_request
        );
      END IF;
    END;

    RETURN l_response;

  EXCEPTION
    WHEN OTHERS THEN
      RETURN '{"error":true,"message":"' ||
             REPLACE(REPLACE(SQLERRM, '"', '\"'), CHR(10), '\n') ||
             '","error_code":"' || SQLCODE || '"}';
  END call_claude_api;

  -------------------------------------------------------------------------------
  -- EXTRACT_RESPONSE_TEXT
  -------------------------------------------------------------------------------
  FUNCTION extract_response_text(
    p_api_response IN CLOB
  ) RETURN CLOB
  IS
    l_text CLOB;
  BEGIN
    -- Parse: content[0].text from Claude API response
    APEX_JSON.PARSE(p_api_response);

    -- Check for error
    IF APEX_JSON.GET_VARCHAR2('error') IS NOT NULL THEN
      l_text := 'ERROR: ' || NVL(
        APEX_JSON.GET_VARCHAR2('error.message'),
        APEX_JSON.GET_VARCHAR2('message')
      );
      RETURN l_text;
    END IF;

    -- Extract first content block text
    l_text := APEX_JSON.GET_CLOB('content[1].text');

    IF l_text IS NULL THEN
      l_text := APEX_JSON.GET_VARCHAR2('content[1].text');
    END IF;

    RETURN NVL(l_text, 'No response text found');
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 'Error parsing response: ' || SQLERRM;
  END extract_response_text;

  -------------------------------------------------------------------------------
  -- EXTRACT_TOKEN_USAGE
  -------------------------------------------------------------------------------
  PROCEDURE extract_token_usage(
    p_api_response  IN  CLOB,
    p_input_tokens  OUT NUMBER,
    p_output_tokens OUT NUMBER
  )
  IS
  BEGIN
    APEX_JSON.PARSE(p_api_response);
    p_input_tokens  := APEX_JSON.GET_NUMBER('usage.input_tokens');
    p_output_tokens := APEX_JSON.GET_NUMBER('usage.output_tokens');
  EXCEPTION
    WHEN OTHERS THEN
      p_input_tokens  := NULL;
      p_output_tokens := NULL;
  END extract_token_usage;

  -------------------------------------------------------------------------------
  -- LOG_INTERACTION
  -------------------------------------------------------------------------------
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
  )
  IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO apex_ai_interactions (
      session_id, app_id, page_id, use_case_code,
      user_message, ai_response,
      tokens_input, tokens_output, model_used,
      status, error_message
    ) VALUES (
      p_session_id, p_app_id, p_page_id, p_use_case_code,
      p_user_message, p_ai_response,
      p_tokens_input, p_tokens_output, p_model_used,
      p_status, p_error_message
    ) RETURNING interaction_id INTO p_interaction_id;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      p_interaction_id := NULL;
  END log_interaction;

  -------------------------------------------------------------------------------
  -- CHECK_RATE_LIMIT
  -------------------------------------------------------------------------------
  FUNCTION check_rate_limit(
    p_session_id IN VARCHAR2
  ) RETURN BOOLEAN
  IS
    l_count    NUMBER;
    l_max_calls NUMBER;
  BEGIN
    l_max_calls := NVL(TO_NUMBER(get_config('MAX_CALLS_PER_SESSION')), 50);

    SELECT COUNT(*) INTO l_count
      FROM apex_ai_interactions
     WHERE session_id = p_session_id
       AND created_at > SYSTIMESTAMP - INTERVAL '24' HOUR;

    RETURN l_count < l_max_calls;
  END check_rate_limit;

  -------------------------------------------------------------------------------
  -- ASK_AI (High-level orchestrator)
  -------------------------------------------------------------------------------
  FUNCTION ask_ai(
    p_use_case_code IN VARCHAR2,
    p_user_message  IN CLOB,
    p_app_id        IN NUMBER          DEFAULT NULL,
    p_page_id       IN NUMBER          DEFAULT NULL,
    p_tables        IN APEX_T_VARCHAR2 DEFAULT NULL
  ) RETURN CLOB
  IS
    l_system_prompt  CLOB;
    l_context        CLOB;
    l_final_prompt   CLOB;
    l_api_response   CLOB;
    l_response_text  CLOB;
    l_session_id     VARCHAR2(100);
    l_interaction_id NUMBER;
    l_tokens_in      NUMBER;
    l_tokens_out     NUMBER;
    l_model          VARCHAR2(100);
  BEGIN
    -- Get session ID
    l_session_id := V('APP_SESSION');

    -- Check rate limit
    IF NOT check_rate_limit(NVL(l_session_id, 'ANONYMOUS')) THEN
      RETURN 'ERRO: Limite de chamadas por sessao atingido. Tente novamente mais tarde.';
    END IF;

    -- Get prompt template
    BEGIN
      SELECT system_prompt INTO l_system_prompt
        FROM apex_ai_prompt_templates
       WHERE use_case_code = UPPER(p_use_case_code)
         AND is_active = 'Y';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RETURN 'ERRO: Template de prompt nao encontrado para: ' || p_use_case_code;
    END;

    -- Build context
    IF p_app_id IS NOT NULL THEN
      l_context := apex_schema_pkg.build_context_payload(
        p_app_id  => p_app_id,
        p_page_id => p_page_id,
        p_tables  => p_tables
      );
    ELSE
      l_context := apex_schema_pkg.get_full_schema_summary;
    END IF;

    -- Replace placeholders in system prompt
    l_final_prompt := REPLACE(l_system_prompt, '{schema_context}', l_context);
    l_final_prompt := REPLACE(l_final_prompt, '{apex_context}', NVL(
      CASE WHEN p_page_id IS NOT NULL
        THEN apex_schema_pkg.get_apex_page_context(p_app_id, p_page_id)
        ELSE '' END, ''));
    l_final_prompt := REPLACE(l_final_prompt, '{page_context}',
      CASE WHEN p_page_id IS NOT NULL
        THEN apex_schema_pkg.get_apex_page_context(p_app_id, p_page_id)
        ELSE 'No page context provided' END);
    l_final_prompt := REPLACE(l_final_prompt, '{app_context}', l_context);

    -- Get model
    l_model := NVL(get_config('API_MODEL'), 'claude-sonnet-4-20250514');

    -- Call Claude API
    l_api_response := call_claude_api(
      p_system_prompt => l_final_prompt,
      p_user_message  => p_user_message,
      p_model         => l_model
    );

    -- Extract response text
    l_response_text := extract_response_text(l_api_response);

    -- Extract token usage
    extract_token_usage(l_api_response, l_tokens_in, l_tokens_out);

    -- Log interaction
    log_interaction(
      p_session_id     => NVL(l_session_id, 'ANONYMOUS'),
      p_app_id         => p_app_id,
      p_page_id        => p_page_id,
      p_use_case_code  => UPPER(p_use_case_code),
      p_user_message   => p_user_message,
      p_ai_response    => l_response_text,
      p_tokens_input   => l_tokens_in,
      p_tokens_output  => l_tokens_out,
      p_model_used     => l_model,
      p_status         => 'SUCCESS',
      p_interaction_id => l_interaction_id
    );

    RETURN l_response_text;

  EXCEPTION
    WHEN OTHERS THEN
      -- Log error
      log_interaction(
        p_session_id     => NVL(l_session_id, 'ANONYMOUS'),
        p_app_id         => p_app_id,
        p_page_id        => p_page_id,
        p_use_case_code  => UPPER(p_use_case_code),
        p_user_message   => p_user_message,
        p_ai_response    => NULL,
        p_status         => 'ERROR',
        p_error_message  => SQLERRM,
        p_interaction_id => l_interaction_id
      );
      RETURN 'ERRO: ' || SQLERRM;
  END ask_ai;

END apex_ai_pkg;
/
