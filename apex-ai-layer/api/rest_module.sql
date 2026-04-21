-- ============================================================================
-- APEX AI Layer - ORDS REST Module
-- Run as APEX_AI schema owner after ORDS is enabled for the schema
-- Prerequisites:
--   EXEC ORDS.ENABLE_SCHEMA(p_enabled => TRUE, p_schema => 'APEX_AI', p_url_mapping_type => 'BASE_PATH', p_url_mapping_pattern => 'apex-ai', p_auto_rest_auth => TRUE);
-- ============================================================================

-- Enable ORDS for this schema (run as ORDS admin or schema owner with ORDS privs)
BEGIN
  ORDS.ENABLE_SCHEMA(
    p_enabled             => TRUE,
    p_schema              => 'APEX_AI',
    p_url_mapping_type    => 'BASE_PATH',
    p_url_mapping_pattern => 'apex-ai',
    p_auto_rest_auth      => FALSE  -- Set TRUE for production
  );
  COMMIT;
END;
/

-- ============================================================================
-- MODULE: apex-ai/v1
-- ============================================================================
BEGIN
  ORDS.DEFINE_MODULE(
    p_module_name    => 'apex-ai.v1',
    p_base_path      => '/v1/',
    p_items_per_page => 25,
    p_status         => 'PUBLISHED',
    p_comments       => 'APEX AI Layer REST API v1'
  );
  COMMIT;
END;
/

-- ============================================================================
-- TEMPLATE: /ask
-- POST /ords/apex-ai/v1/ask
-- Body: {"use_case":"GEN_IR_SQL","message":"...","app_id":100,"page_id":1}
-- ============================================================================
BEGIN
  ORDS.DEFINE_TEMPLATE(
    p_module_name    => 'apex-ai.v1',
    p_pattern        => 'ask',
    p_priority       => 0,
    p_etag_type      => 'HASH',
    p_comments       => 'Send a natural language request to AI'
  );
  COMMIT;
END;
/

BEGIN
  ORDS.DEFINE_HANDLER(
    p_module_name    => 'apex-ai.v1',
    p_pattern        => 'ask',
    p_method         => 'POST',
    p_source_type    => ORDS.source_type_plsql,
    p_items_per_page => 0,
    p_mimes_allowed  => 'application/json',
    p_comments       => 'Call AI with use case and message',
    p_source         => q'[
DECLARE
  l_body        CLOB;
  l_json        APEX_JSON.T_VALUES;
  l_use_case    VARCHAR2(50);
  l_message     CLOB;
  l_app_id      NUMBER;
  l_page_id     NUMBER;
  l_response    CLOB;
BEGIN
  -- Read request body
  l_body := :body_text;
  APEX_JSON.PARSE(l_json, l_body);

  l_use_case := APEX_JSON.GET_VARCHAR2(p_values => l_json, p_path => 'use_case');
  l_message  := APEX_JSON.GET_CLOB(p_values => l_json, p_path => 'message');
  l_app_id   := APEX_JSON.GET_NUMBER(p_values => l_json, p_path => 'app_id');
  l_page_id  := APEX_JSON.GET_NUMBER(p_values => l_json, p_path => 'page_id');

  IF l_use_case IS NULL OR l_message IS NULL THEN
    :status := 400;
    APEX_JSON.OPEN_OBJECT;
    APEX_JSON.WRITE('error', 'use_case and message are required');
    APEX_JSON.CLOSE_OBJECT;
    RETURN;
  END IF;

  l_response := apex_ai_pkg.ask_ai(
    p_use_case_code => l_use_case,
    p_user_message  => l_message,
    p_app_id        => l_app_id,
    p_page_id       => l_page_id
  );

  :status := 200;
  APEX_JSON.OPEN_OBJECT;
  APEX_JSON.WRITE('status', 'ok');
  APEX_JSON.WRITE('use_case', l_use_case);
  APEX_JSON.WRITE('response', l_response);
  APEX_JSON.CLOSE_OBJECT;

EXCEPTION
  WHEN OTHERS THEN
    :status := 500;
    APEX_JSON.OPEN_OBJECT;
    APEX_JSON.WRITE('error', SQLERRM);
    APEX_JSON.CLOSE_OBJECT;
END;
]'
  );
  COMMIT;
END;
/

-- ============================================================================
-- TEMPLATE: /interactions
-- GET /ords/apex-ai/v1/interactions
-- ============================================================================
BEGIN
  ORDS.DEFINE_TEMPLATE(
    p_module_name => 'apex-ai.v1',
    p_pattern     => 'interactions',
    p_priority    => 0,
    p_etag_type   => 'HASH',
    p_comments    => 'List recent AI interactions'
  );
  COMMIT;
END;
/

BEGIN
  ORDS.DEFINE_HANDLER(
    p_module_name    => 'apex-ai.v1',
    p_pattern        => 'interactions',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_collection_feed,
    p_items_per_page => 25,
    p_comments       => 'List recent interactions',
    p_source         => q'[
SELECT
  interaction_id,
  session_id,
  app_id,
  page_id,
  use_case_code,
  status,
  tokens_input,
  tokens_output,
  model_used,
  created_at,
  created_by
FROM apex_ai_interactions
ORDER BY created_at DESC
]'
  );
  COMMIT;
END;
/

-- ============================================================================
-- TEMPLATE: /config
-- GET /ords/apex-ai/v1/config  (list keys, no values for security)
-- ============================================================================
BEGIN
  ORDS.DEFINE_TEMPLATE(
    p_module_name => 'apex-ai.v1',
    p_pattern     => 'config',
    p_priority    => 0,
    p_etag_type   => 'HASH',
    p_comments    => 'Read/write configuration'
  );
  COMMIT;
END;
/

BEGIN
  ORDS.DEFINE_HANDLER(
    p_module_name    => 'apex-ai.v1',
    p_pattern        => 'config',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_collection_feed,
    p_items_per_page => 50,
    p_comments       => 'List config keys (values hidden for API_KEY)',
    p_source         => q'[
SELECT
  config_key,
  CASE WHEN config_key IN ('API_KEY', 'WALLET_PWD')
       THEN '***' ELSE config_value END AS config_value,
  description,
  updated_at
FROM apex_ai_config
ORDER BY config_key
]'
  );
  COMMIT;
END;
/

PROMPT REST module apex-ai.v1 created successfully!
PROMPT Endpoints:
PROMPT   POST /ords/apex-ai/v1/ask
PROMPT   GET  /ords/apex-ai/v1/interactions
PROMPT   GET  /ords/apex-ai/v1/config
