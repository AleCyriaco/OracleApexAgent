SET DEFINE OFF
SET SERVEROUTPUT ON

-- ============================================================================
-- Setup AI Assistant Page (Page 2) - Regions, Items, Buttons, Processes
-- Must run as APEX_AI connected to FREEPDB1
-- ============================================================================
DECLARE
  l_app_id       NUMBER := 100;
  l_page_id      NUMBER := 2;
  l_region_id    NUMBER;
  l_region_id2   NUMBER;
  l_region_id3   NUMBER;
BEGIN
  -- Set APEX workspace context
  FOR rec IN (SELECT workspace_id FROM apex_workspaces WHERE workspace = 'APEX_AI') LOOP
    APEX_UTIL.SET_SECURITY_GROUP_ID(rec.workspace_id);
  END LOOP;

  -- =========================================================================
  -- Region 1: AI Chat Input
  -- =========================================================================
  INSERT INTO apex_application_page_regions (
    flow_id, page_id, region_name, source_type, display_sequence, region_template
  ) VALUES (
    l_app_id, l_page_id, 'AI Chat', 'STATIC', 10, NULL
  );
  -- This won't work directly - APEX internal tables aren't directly insertable
  -- We need to use APEX Builder APIs
  NULL;
END;
/
