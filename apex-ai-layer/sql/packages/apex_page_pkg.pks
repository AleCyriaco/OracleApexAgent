CREATE OR REPLACE PACKAGE apex_page_pkg
AUTHID CURRENT_USER
AS
  -- ============================================================================
  -- APEX AI Layer - Page & Report Generation Package
  -- Purpose: Apply AI-generated output to APEX applications
  -- ============================================================================

  -- Generate validated SELECT for an Interactive Report
  FUNCTION generate_ir_sql(
    p_description IN VARCHAR2,
    p_app_id      IN NUMBER,
    p_tables      IN APEX_T_VARCHAR2 DEFAULT NULL
  ) RETURN CLOB;

  -- Suggest improvements for an existing page
  FUNCTION suggest_page_improvements(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER
  ) RETURN CLOB;

  -- Generate documentation for a page
  FUNCTION explain_page(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER
  ) RETURN CLOB;

  -- Generate documentation for entire application
  FUNCTION document_app(
    p_app_id IN NUMBER
  ) RETURN CLOB;

  -- Validate a SELECT statement (parse only, no execute)
  FUNCTION validate_sql(
    p_sql IN CLOB
  ) RETURN VARCHAR2;  -- 'VALID' or error message

  -- Check if SQL contains only SELECT (no DDL/DML)
  FUNCTION is_safe_sql(
    p_sql IN CLOB
  ) RETURN BOOLEAN;

  -- Save generated artifact linked to interaction
  PROCEDURE save_artifact(
    p_interaction_id  IN NUMBER,
    p_artifact_type   IN VARCHAR2,
    p_artifact_content IN CLOB,
    p_artifact_id     OUT NUMBER
  );

  -- Mark artifact as applied
  PROCEDURE mark_artifact_applied(
    p_artifact_id IN NUMBER,
    p_applied_by  IN VARCHAR2 DEFAULT NULL
  );

END apex_page_pkg;
/
