SET DEFINE OFF
SET SERVEROUTPUT ON
SET FEEDBACK ON

-- ============================================================================
-- APEX AI Layer - Application Setup via WWV_FLOW_API
-- Creates pages, regions, items, buttons, processes for App 100
-- Run as SYS or schema owner with APEX workspace context set
-- ============================================================================

DECLARE
  l_ws_id NUMBER;
BEGIN
  -- Get workspace ID
  SELECT workspace_id INTO l_ws_id
    FROM apex_workspaces WHERE workspace = 'APEX_AI';

  APEX_UTIL.SET_SECURITY_GROUP_ID(l_ws_id);
  WWV_FLOW_API.SET_FLOW_ID(100);

  ---------------------------------------------------------
  -- PAGE 2: AI Assistant - Add regions and items
  ---------------------------------------------------------

  -- Region: Use Case Selector
  WWV_FLOW_API.CREATE_PAGE_PLUG(
    p_flow_id      => 100,
    p_page_id      => 2,
    p_plug_name    => 'Configuracao',
    p_region_template_id => (SELECT region_template_id FROM apex_application_temp_region WHERE application_id=100 AND template_name='Standard' AND ROWNUM=1),
    p_plug_display_sequence => 10,
    p_plug_source_type => 'NATIVE_STATIC',
    p_plug_display_point => 'BODY'
  );

  DBMS_OUTPUT.PUT_LINE('Page 2 regions created');
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
    ROLLBACK;
END;
/
