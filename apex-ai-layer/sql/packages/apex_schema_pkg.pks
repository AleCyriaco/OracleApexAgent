CREATE OR REPLACE PACKAGE apex_schema_pkg
AUTHID CURRENT_USER
AS
  -- ============================================================================
  -- APEX AI Layer - Schema Introspection Package
  -- Purpose: Build context payloads from Oracle schema and APEX metadata
  -- ============================================================================

  -- Returns JSON with column names, types, comments, PKs, FKs, sample data
  FUNCTION get_table_context(
    p_table_name  IN VARCHAR2,
    p_owner       IN VARCHAR2 DEFAULT USER,
    p_sample_rows IN NUMBER   DEFAULT 5
  ) RETURN CLOB;

  -- Returns JSON with APEX page metadata (regions, items, processes, DAs)
  FUNCTION get_apex_page_context(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER
  ) RETURN CLOB;

  -- Returns compact JSON summary of all tables/columns in schema
  FUNCTION get_full_schema_summary(
    p_owner IN VARCHAR2 DEFAULT USER
  ) RETURN CLOB;

  -- Assembles final context JSON for Claude system prompt
  FUNCTION build_context_payload(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER            DEFAULT NULL,
    p_tables  IN APEX_T_VARCHAR2   DEFAULT NULL
  ) RETURN CLOB;

  -- Returns JSON with FK relationships for given tables
  FUNCTION get_fk_relationships(
    p_owner  IN VARCHAR2 DEFAULT USER,
    p_tables IN APEX_T_VARCHAR2 DEFAULT NULL
  ) RETURN CLOB;

END apex_schema_pkg;
/
