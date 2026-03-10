SET DEFINE OFF
SET SERVEROUTPUT ON

DECLARE
  l_app_id NUMBER := 100;
BEGIN
  -- Set workspace context
  APEX_APPLICATION_INSTALL.SET_WORKSPACE('APEX_AI');
  APEX_APPLICATION_INSTALL.SET_APPLICATION_ID(l_app_id);
  APEX_APPLICATION_INSTALL.SET_SCHEMA('APEX_AI');

  -- Create application
  APEX_APPLICATION_INSTALL.GENERATE_APPLICATION_ID;
  l_app_id := APEX_APPLICATION_INSTALL.GET_APPLICATION_ID;

  APEX_APPLICATION.CREATE_APPLICATION(
    p_flow_id              => l_app_id,
    p_display_name         => 'APEX AI Layer',
    p_flow_language        => 'pt-br',
    p_flow_language_derived_from => 'FLOW_PRIMARY_LANGUAGE',
    p_date_format          => 'DD/MM/YYYY',
    p_date_time_format     => 'DD/MM/YYYY HH24:MI',
    p_timestamp_format     => 'DD/MM/YYYY HH24:MI',
    p_timestamp_tz_format  => 'DD/MM/YYYY HH24:MI',
    p_direction_right_to_left => 'N',
    p_flow_image_prefix    => APEX_APPLICATION.G_IMAGE_PREFIX,
    p_authentication       => 'APEX',
    p_availability_status  => 'AVAILABLE',
    p_exact_substitutions  => 'Y',
    p_substitution_string_01 => 'APP_NAME',
    p_substitution_value_01  => 'APEX AI Layer'
  );

  DBMS_OUTPUT.PUT_LINE('Application created with ID: ' || l_app_id);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
    ROLLBACK;
END;
/
