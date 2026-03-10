CREATE OR REPLACE PACKAGE BODY apex_page_pkg
AS
  -- ============================================================================
  -- APEX AI Layer - Page & Report Generation Package Body
  -- ============================================================================

  -------------------------------------------------------------------------------
  -- IS_SAFE_SQL
  -------------------------------------------------------------------------------
  FUNCTION is_safe_sql(
    p_sql IN CLOB
  ) RETURN BOOLEAN
  IS
    l_upper_sql CLOB;
    l_forbidden APEX_T_VARCHAR2 := APEX_T_VARCHAR2(
      'INSERT ', 'UPDATE ', 'DELETE ', 'DROP ', 'CREATE ', 'ALTER ',
      'TRUNCATE ', 'GRANT ', 'REVOKE ', 'MERGE ', 'EXECUTE ',
      'CALL ', 'BEGIN ', 'DECLARE '
    );
  BEGIN
    l_upper_sql := UPPER(TRIM(p_sql));

    -- Must start with SELECT or WITH
    IF NOT (l_upper_sql LIKE 'SELECT%' OR l_upper_sql LIKE 'WITH%') THEN
      RETURN FALSE;
    END IF;

    -- Check for forbidden keywords
    FOR i IN 1..l_forbidden.COUNT LOOP
      IF INSTR(l_upper_sql, l_forbidden(i)) > 0 THEN
        -- Check it's not inside a string literal (basic check)
        IF REGEXP_COUNT(
          SUBSTR(l_upper_sql, 1, INSTR(l_upper_sql, l_forbidden(i))),
          ''''
        ) MOD 2 = 0 THEN
          RETURN FALSE;
        END IF;
      END IF;
    END LOOP;

    RETURN TRUE;
  END is_safe_sql;

  -------------------------------------------------------------------------------
  -- VALIDATE_SQL
  -------------------------------------------------------------------------------
  FUNCTION validate_sql(
    p_sql IN CLOB
  ) RETURN VARCHAR2
  IS
    l_cursor INTEGER;
  BEGIN
    -- Safety check first
    IF NOT is_safe_sql(p_sql) THEN
      RETURN 'UNSAFE: SQL contains forbidden DDL/DML keywords. Only SELECT allowed.';
    END IF;

    -- Parse check
    l_cursor := DBMS_SQL.OPEN_CURSOR;
    BEGIN
      DBMS_SQL.PARSE(l_cursor, p_sql, DBMS_SQL.NATIVE);
      DBMS_SQL.CLOSE_CURSOR(l_cursor);
      RETURN 'VALID';
    EXCEPTION
      WHEN OTHERS THEN
        IF DBMS_SQL.IS_OPEN(l_cursor) THEN
          DBMS_SQL.CLOSE_CURSOR(l_cursor);
        END IF;
        RETURN 'INVALID: ' || SQLERRM;
    END;
  END validate_sql;

  -------------------------------------------------------------------------------
  -- GENERATE_IR_SQL
  -------------------------------------------------------------------------------
  FUNCTION generate_ir_sql(
    p_description IN VARCHAR2,
    p_app_id      IN NUMBER,
    p_tables      IN APEX_T_VARCHAR2 DEFAULT NULL
  ) RETURN CLOB
  IS
    l_ai_sql      CLOB;
    l_validation  VARCHAR2(4000);
    l_result      CLOB;
  BEGIN
    -- Call AI to generate SQL
    l_ai_sql := apex_ai_pkg.ask_ai(
      p_use_case_code => 'GEN_IR_SQL',
      p_user_message  => p_description,
      p_app_id        => p_app_id,
      p_tables        => p_tables
    );

    -- Clean up response (remove possible markdown fences)
    l_ai_sql := TRIM(l_ai_sql);
    IF l_ai_sql LIKE '```%' THEN
      l_ai_sql := REGEXP_REPLACE(l_ai_sql, '^```(sql)?', '');
      l_ai_sql := REGEXP_REPLACE(l_ai_sql, '```$', '');
      l_ai_sql := TRIM(l_ai_sql);
    END IF;

    -- Validate generated SQL
    l_validation := validate_sql(l_ai_sql);

    -- Build result JSON
    APEX_JSON.INITIALIZE_CLOB_OUTPUT;
    APEX_JSON.OPEN_OBJECT;
    APEX_JSON.WRITE('sql', l_ai_sql);
    APEX_JSON.WRITE('validation', l_validation);
    APEX_JSON.WRITE('is_valid', CASE WHEN l_validation = 'VALID' THEN TRUE ELSE FALSE END);
    APEX_JSON.WRITE('description', p_description);
    APEX_JSON.CLOSE_OBJECT;
    l_result := APEX_JSON.GET_CLOB_OUTPUT;
    APEX_JSON.FREE_OUTPUT;

    RETURN l_result;

  EXCEPTION
    WHEN OTHERS THEN
      APEX_JSON.INITIALIZE_CLOB_OUTPUT;
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('error', TRUE);
      APEX_JSON.WRITE('message', SQLERRM);
      APEX_JSON.CLOSE_OBJECT;
      l_result := APEX_JSON.GET_CLOB_OUTPUT;
      APEX_JSON.FREE_OUTPUT;
      RETURN l_result;
  END generate_ir_sql;

  -------------------------------------------------------------------------------
  -- SUGGEST_PAGE_IMPROVEMENTS
  -------------------------------------------------------------------------------
  FUNCTION suggest_page_improvements(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER
  ) RETURN CLOB
  IS
  BEGIN
    RETURN apex_ai_pkg.ask_ai(
      p_use_case_code => 'IMPROVE_PAGE',
      p_user_message  => 'Analise esta pagina e sugira melhorias de UX, performance e acessibilidade.',
      p_app_id        => p_app_id,
      p_page_id       => p_page_id
    );
  END suggest_page_improvements;

  -------------------------------------------------------------------------------
  -- EXPLAIN_PAGE
  -------------------------------------------------------------------------------
  FUNCTION explain_page(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER
  ) RETURN CLOB
  IS
  BEGIN
    RETURN apex_ai_pkg.ask_ai(
      p_use_case_code => 'EXPLAIN_PAGE',
      p_user_message  => 'Documente esta pagina APEX de forma tecnica e objetiva.',
      p_app_id        => p_app_id,
      p_page_id       => p_page_id
    );
  END explain_page;

  -------------------------------------------------------------------------------
  -- DOCUMENT_APP
  -------------------------------------------------------------------------------
  FUNCTION document_app(
    p_app_id IN NUMBER
  ) RETURN CLOB
  IS
  BEGIN
    RETURN apex_ai_pkg.ask_ai(
      p_use_case_code => 'DOC_APP',
      p_user_message  => 'Gere documentacao completa desta aplicacao APEX.',
      p_app_id        => p_app_id
    );
  END document_app;

  -------------------------------------------------------------------------------
  -- SAVE_ARTIFACT
  -------------------------------------------------------------------------------
  PROCEDURE save_artifact(
    p_interaction_id   IN NUMBER,
    p_artifact_type    IN VARCHAR2,
    p_artifact_content IN CLOB,
    p_artifact_id      OUT NUMBER
  )
  IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO apex_ai_artifacts (
      interaction_id, artifact_type, artifact_content
    ) VALUES (
      p_interaction_id, UPPER(p_artifact_type), p_artifact_content
    ) RETURNING artifact_id INTO p_artifact_id;
    COMMIT;
  END save_artifact;

  -------------------------------------------------------------------------------
  -- MARK_ARTIFACT_APPLIED
  -------------------------------------------------------------------------------
  PROCEDURE mark_artifact_applied(
    p_artifact_id IN NUMBER,
    p_applied_by  IN VARCHAR2 DEFAULT NULL
  )
  IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    UPDATE apex_ai_artifacts
       SET applied_flag = 'Y',
           applied_at   = SYSTIMESTAMP,
           applied_by   = NVL(p_applied_by, V('APP_USER'))
     WHERE artifact_id = p_artifact_id;
    COMMIT;
  END mark_artifact_applied;

END apex_page_pkg;
/
