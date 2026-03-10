CREATE OR REPLACE PACKAGE BODY apex_schema_pkg
AS
  -- ============================================================================
  -- APEX AI Layer - Schema Introspection Package Body
  -- ============================================================================

  -------------------------------------------------------------------------------
  -- GET_TABLE_CONTEXT
  -------------------------------------------------------------------------------
  FUNCTION get_table_context(
    p_table_name  IN VARCHAR2,
    p_owner       IN VARCHAR2 DEFAULT USER,
    p_sample_rows IN NUMBER   DEFAULT 5
  ) RETURN CLOB
  IS
    l_result CLOB;
    l_sample CLOB;
    l_cursor INTEGER;
    l_col_cnt INTEGER;
    l_desc_tab DBMS_SQL.DESC_TAB;
    l_val VARCHAR2(4000);
    l_status INTEGER;
    l_row_count NUMBER := 0;
  BEGIN
    DBMS_LOB.CREATETEMPORARY(l_result, TRUE);

    -- Table info + columns
    APEX_JSON.INITIALIZE_CLOB_OUTPUT;
    APEX_JSON.OPEN_OBJECT;
    APEX_JSON.WRITE('table_name', p_table_name);
    APEX_JSON.WRITE('owner', p_owner);

    -- Columns array
    APEX_JSON.OPEN_ARRAY('columns');
    FOR rec IN (
      SELECT c.column_name,
             c.data_type,
             c.data_length,
             c.data_precision,
             c.data_scale,
             c.nullable,
             cc.comments,
             CASE WHEN pk.column_name IS NOT NULL THEN 'Y' ELSE 'N' END AS is_pk
        FROM all_tab_columns c
        LEFT JOIN all_col_comments cc
          ON cc.owner = c.owner AND cc.table_name = c.table_name AND cc.column_name = c.column_name
        LEFT JOIN (
          SELECT acc.column_name
            FROM all_constraints ac
            JOIN all_cons_columns acc ON acc.constraint_name = ac.constraint_name AND acc.owner = ac.owner
           WHERE ac.owner = p_owner AND ac.table_name = p_table_name AND ac.constraint_type = 'P'
        ) pk ON pk.column_name = c.column_name
       WHERE c.owner = p_owner AND c.table_name = UPPER(p_table_name)
       ORDER BY c.column_id
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('name', rec.column_name);
      APEX_JSON.WRITE('type', rec.data_type);
      APEX_JSON.WRITE('nullable', rec.nullable);
      APEX_JSON.WRITE('is_pk', rec.is_pk);
      IF rec.comments IS NOT NULL THEN
        APEX_JSON.WRITE('comment', rec.comments);
      END IF;
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    -- Foreign keys
    APEX_JSON.OPEN_ARRAY('foreign_keys');
    FOR rec IN (
      SELECT acc.column_name AS fk_column,
             ac.r_constraint_name,
             acc2.table_name AS ref_table,
             acc2.column_name AS ref_column
        FROM all_constraints ac
        JOIN all_cons_columns acc
          ON acc.constraint_name = ac.constraint_name AND acc.owner = ac.owner
        JOIN all_cons_columns acc2
          ON acc2.constraint_name = ac.r_constraint_name AND acc2.owner = ac.r_owner
       WHERE ac.owner = p_owner
         AND ac.table_name = UPPER(p_table_name)
         AND ac.constraint_type = 'R'
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('column', rec.fk_column);
      APEX_JSON.WRITE('references_table', rec.ref_table);
      APEX_JSON.WRITE('references_column', rec.ref_column);
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    -- Sample data (up to p_sample_rows)
    BEGIN
      APEX_JSON.OPEN_ARRAY('sample_data');

      l_cursor := DBMS_SQL.OPEN_CURSOR;
      DBMS_SQL.PARSE(l_cursor,
        'SELECT * FROM ' || DBMS_ASSERT.ENQUOTE_NAME(p_owner) || '.' || DBMS_ASSERT.ENQUOTE_NAME(p_table_name) ||
        ' FETCH FIRST ' || TO_CHAR(p_sample_rows) || ' ROWS ONLY',
        DBMS_SQL.NATIVE);
      DBMS_SQL.DESCRIBE_COLUMNS(l_cursor, l_col_cnt, l_desc_tab);

      FOR i IN 1..l_col_cnt LOOP
        DBMS_SQL.DEFINE_COLUMN(l_cursor, i, l_val, 4000);
      END LOOP;

      l_status := DBMS_SQL.EXECUTE(l_cursor);
      WHILE DBMS_SQL.FETCH_ROWS(l_cursor) > 0 AND l_row_count < p_sample_rows LOOP
        APEX_JSON.OPEN_OBJECT;
        FOR i IN 1..l_col_cnt LOOP
          DBMS_SQL.COLUMN_VALUE(l_cursor, i, l_val);
          APEX_JSON.WRITE(l_desc_tab(i).col_name, l_val);
        END LOOP;
        APEX_JSON.CLOSE_OBJECT;
        l_row_count := l_row_count + 1;
      END LOOP;
      DBMS_SQL.CLOSE_CURSOR(l_cursor);

      APEX_JSON.CLOSE_ARRAY;
    EXCEPTION
      WHEN OTHERS THEN
        IF DBMS_SQL.IS_OPEN(l_cursor) THEN
          DBMS_SQL.CLOSE_CURSOR(l_cursor);
        END IF;
        APEX_JSON.WRITE('sample_data_error', SQLERRM);
    END;

    APEX_JSON.CLOSE_OBJECT;
    l_result := APEX_JSON.GET_CLOB_OUTPUT;
    APEX_JSON.FREE_OUTPUT;

    RETURN l_result;
  END get_table_context;

  -------------------------------------------------------------------------------
  -- GET_APEX_PAGE_CONTEXT
  -------------------------------------------------------------------------------
  FUNCTION get_apex_page_context(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER
  ) RETURN CLOB
  IS
    l_result CLOB;
  BEGIN
    APEX_JSON.INITIALIZE_CLOB_OUTPUT;
    APEX_JSON.OPEN_OBJECT;
    APEX_JSON.WRITE('app_id', p_app_id);
    APEX_JSON.WRITE('page_id', p_page_id);

    -- Page info
    FOR rec IN (
      SELECT page_name, page_mode, page_function, page_comment
        FROM apex_application_pages
       WHERE application_id = p_app_id AND page_id = p_page_id
    ) LOOP
      APEX_JSON.WRITE('page_name', rec.page_name);
      APEX_JSON.WRITE('page_mode', rec.page_mode);
      APEX_JSON.WRITE('page_function', rec.page_function);
    END LOOP;

    -- Regions
    APEX_JSON.OPEN_ARRAY('regions');
    FOR rec IN (
      SELECT region_id, region_name, source_type, region_source
        FROM apex_application_page_regions
       WHERE application_id = p_app_id AND page_id = p_page_id
       ORDER BY display_sequence
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('region_name', rec.region_name);
      APEX_JSON.WRITE('source_type', rec.source_type);
      IF rec.region_source IS NOT NULL AND LENGTH(rec.region_source) <= 2000 THEN
        APEX_JSON.WRITE('source', rec.region_source);
      END IF;
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    -- Items
    APEX_JSON.OPEN_ARRAY('items');
    FOR rec IN (
      SELECT item_name, display_as, label, item_source_type
        FROM apex_application_page_items
       WHERE application_id = p_app_id AND page_id = p_page_id
       ORDER BY display_sequence
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('item_name', rec.item_name);
      APEX_JSON.WRITE('display_as', rec.display_as);
      APEX_JSON.WRITE('label', rec.label);
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    -- Processes
    APEX_JSON.OPEN_ARRAY('processes');
    FOR rec IN (
      SELECT process_name, process_type, process_point
        FROM apex_application_page_proc
       WHERE application_id = p_app_id AND page_id = p_page_id
       ORDER BY execution_sequence
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('process_name', rec.process_name);
      APEX_JSON.WRITE('process_type', rec.process_type);
      APEX_JSON.WRITE('process_point', rec.process_point);
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    -- Dynamic Actions
    APEX_JSON.OPEN_ARRAY('dynamic_actions');
    FOR rec IN (
      SELECT dynamic_action_name, when_event_name, when_element
        FROM apex_application_page_da
       WHERE application_id = p_app_id AND page_id = p_page_id
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('name', rec.dynamic_action_name);
      APEX_JSON.WRITE('event', rec.when_event_name);
      APEX_JSON.WRITE('trigger', rec.when_element);
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    APEX_JSON.CLOSE_OBJECT;
    l_result := APEX_JSON.GET_CLOB_OUTPUT;
    APEX_JSON.FREE_OUTPUT;

    RETURN l_result;
  END get_apex_page_context;

  -------------------------------------------------------------------------------
  -- GET_FULL_SCHEMA_SUMMARY
  -------------------------------------------------------------------------------
  FUNCTION get_full_schema_summary(
    p_owner IN VARCHAR2 DEFAULT USER
  ) RETURN CLOB
  IS
    l_result CLOB;
  BEGIN
    APEX_JSON.INITIALIZE_CLOB_OUTPUT;
    APEX_JSON.OPEN_OBJECT;
    APEX_JSON.WRITE('owner', p_owner);

    APEX_JSON.OPEN_ARRAY('tables');
    FOR rec IN (
      SELECT t.table_name,
             t.num_rows,
             (SELECT COUNT(*) FROM all_tab_columns c WHERE c.owner = t.owner AND c.table_name = t.table_name) AS col_count,
             tc.comments AS table_comment
        FROM all_tables t
        LEFT JOIN all_tab_comments tc ON tc.owner = t.owner AND tc.table_name = t.table_name
       WHERE t.owner = p_owner
         AND t.table_name NOT LIKE 'APEX$%'
         AND t.table_name NOT LIKE 'APEX_AI_%'  -- exclude our own tables
       ORDER BY t.table_name
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('table_name', rec.table_name);
      APEX_JSON.WRITE('columns', rec.col_count);
      APEX_JSON.WRITE('rows', rec.num_rows);
      IF rec.table_comment IS NOT NULL THEN
        APEX_JSON.WRITE('comment', rec.table_comment);
      END IF;
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;
    APEX_JSON.CLOSE_ARRAY;

    APEX_JSON.CLOSE_OBJECT;
    l_result := APEX_JSON.GET_CLOB_OUTPUT;
    APEX_JSON.FREE_OUTPUT;

    RETURN l_result;
  END get_full_schema_summary;

  -------------------------------------------------------------------------------
  -- BUILD_CONTEXT_PAYLOAD
  -------------------------------------------------------------------------------
  FUNCTION build_context_payload(
    p_app_id  IN NUMBER,
    p_page_id IN NUMBER            DEFAULT NULL,
    p_tables  IN APEX_T_VARCHAR2   DEFAULT NULL
  ) RETURN CLOB
  IS
    l_result CLOB;
    l_schema_summary CLOB;
    l_page_context   CLOB;
    l_table_context  CLOB;
  BEGIN
    DBMS_LOB.CREATETEMPORARY(l_result, TRUE);

    APEX_JSON.INITIALIZE_CLOB_OUTPUT;
    APEX_JSON.OPEN_OBJECT;

    -- Always include schema summary
    l_schema_summary := get_full_schema_summary;
    APEX_JSON.WRITE('schema_summary', l_schema_summary);

    -- Include page context if page_id provided
    IF p_page_id IS NOT NULL THEN
      l_page_context := get_apex_page_context(p_app_id, p_page_id);
      APEX_JSON.WRITE('page_context', l_page_context);
    END IF;

    -- Include detailed table context for specified tables
    IF p_tables IS NOT NULL AND p_tables.COUNT > 0 THEN
      APEX_JSON.OPEN_ARRAY('table_details');
      FOR i IN 1..p_tables.COUNT LOOP
        l_table_context := get_table_context(p_tables(i));
        APEX_JSON.WRITE(l_table_context);
      END LOOP;
      APEX_JSON.CLOSE_ARRAY;
    END IF;

    APEX_JSON.CLOSE_OBJECT;
    l_result := APEX_JSON.GET_CLOB_OUTPUT;
    APEX_JSON.FREE_OUTPUT;

    RETURN l_result;
  END build_context_payload;

  -------------------------------------------------------------------------------
  -- GET_FK_RELATIONSHIPS
  -------------------------------------------------------------------------------
  FUNCTION get_fk_relationships(
    p_owner  IN VARCHAR2 DEFAULT USER,
    p_tables IN APEX_T_VARCHAR2 DEFAULT NULL
  ) RETURN CLOB
  IS
    l_result CLOB;
  BEGIN
    APEX_JSON.INITIALIZE_CLOB_OUTPUT;
    APEX_JSON.OPEN_ARRAY;

    FOR rec IN (
      SELECT ac.table_name,
             acc.column_name AS fk_column,
             acc2.table_name AS ref_table,
             acc2.column_name AS ref_column,
             ac.constraint_name
        FROM all_constraints ac
        JOIN all_cons_columns acc
          ON acc.constraint_name = ac.constraint_name AND acc.owner = ac.owner
        JOIN all_cons_columns acc2
          ON acc2.constraint_name = ac.r_constraint_name AND acc2.owner = ac.r_owner
       WHERE ac.owner = p_owner
         AND ac.constraint_type = 'R'
         AND (p_tables IS NULL
              OR ac.table_name MEMBER OF p_tables
              OR acc2.table_name MEMBER OF p_tables)
       ORDER BY ac.table_name, acc.position
    ) LOOP
      APEX_JSON.OPEN_OBJECT;
      APEX_JSON.WRITE('table', rec.table_name);
      APEX_JSON.WRITE('column', rec.fk_column);
      APEX_JSON.WRITE('ref_table', rec.ref_table);
      APEX_JSON.WRITE('ref_column', rec.ref_column);
      APEX_JSON.CLOSE_OBJECT;
    END LOOP;

    APEX_JSON.CLOSE_ARRAY;
    l_result := APEX_JSON.GET_CLOB_OUTPUT;
    APEX_JSON.FREE_OUTPUT;

    RETURN l_result;
  END get_fk_relationships;

END apex_schema_pkg;
/
