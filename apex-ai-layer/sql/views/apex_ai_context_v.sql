-- ============================================================================
-- APEX AI Layer - Context Metadata View
-- Joins interaction data with artifacts and templates
-- ============================================================================

CREATE OR REPLACE VIEW apex_ai_context_v AS
SELECT
  i.interaction_id,
  i.session_id,
  i.app_id,
  i.page_id,
  i.use_case_code,
  pt.template_name,
  i.user_message,
  i.ai_response,
  i.tokens_input,
  i.tokens_output,
  i.tokens_input + NVL(i.tokens_output, 0) AS total_tokens,
  i.model_used,
  i.status,
  i.error_message,
  i.created_at,
  i.created_by,
  a.artifact_id,
  a.artifact_type,
  a.artifact_content,
  a.applied_flag,
  a.applied_at,
  a.applied_by
FROM apex_ai_interactions i
LEFT JOIN apex_ai_prompt_templates pt
  ON pt.use_case_code = i.use_case_code
LEFT JOIN apex_ai_artifacts a
  ON a.interaction_id = i.interaction_id
ORDER BY i.created_at DESC;

COMMENT ON TABLE apex_ai_context_v IS 'Consolidated view of AI interactions with templates and artifacts';
/
