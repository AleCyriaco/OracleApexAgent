SET DEFINE OFF
SET SERVEROUTPUT ON

-- ============================================================================
-- Page 2: AI Chat Assistant
-- ============================================================================
BEGIN
  APEX_APPLICATION.G_FLOW_ID := 100;

  -- Create Page 2
  APEX_PAGE.CREATE_PAGE(
    p_flow_id   => 100,
    p_page_id   => 2,
    p_name      => 'AI Assistant',
    p_alias     => 'AI-CHAT',
    p_step_title => 'AI Assistant',
    p_page_mode  => 'NORMAL'
  );

  -- Use Case selector
  APEX_PAGE.CREATE_PAGE_ITEM(
    p_flow_id       => 100,
    p_page_id       => 2,
    p_item_name     => 'P2_USE_CASE',
    p_display_as    => 'NATIVE_SELECT_LIST',
    p_label         => 'Tipo de Solicitacao',
    p_lov           => q'[SELECT template_name d, use_case_code r FROM apex_ai_prompt_templates WHERE is_active='Y' ORDER BY 1]',
    p_item_sequence => 10,
    p_region_id     => NULL
  );

  DBMS_OUTPUT.PUT_LINE('Page 2 created');
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Error creating pages: ' || SQLERRM);
    ROLLBACK;
END;
/
