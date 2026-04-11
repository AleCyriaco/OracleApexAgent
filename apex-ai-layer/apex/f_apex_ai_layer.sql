-- ============================================================================
-- APEX AI Layer - Application Export
-- APEX Version: 24.2.0
-- Import via: APEX App Builder > Import > Application
-- ============================================================================
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
-- SET ENVIRONMENT
--------------------------------------------------------------------------------
begin
wwv_flow_imp.import_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
end;
/
--------------------------------------------------------------------------------
-- DELETE EXISTING APP
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp.remove_flow(wwv_flow.g_flow_id);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- CREATE APPLICATION
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_imp_workspace.create_flow(
 p_id=>wwv_flow.g_flow_id
,p_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
,p_name=>nvl(wwv_flow_application_install.get_application_name, 'APEX AI Layer')
,p_alias=>nvl(wwv_flow_application_install.get_application_alias, 'APEX-AI-LAYER')
,p_page_view_logging=>'YES'
,p_page_protection_enabled_y_n=>'Y'
,p_checksum_salt=>'A9F3B7E2C1D4F8A6B3E7D9C2A4F1B8E3'
,p_checksum_salt_last_reset=>'19990804000000'
,p_bookmark_checksum_function=>'SH512'
,p_max_session_length_sec=>28800
,p_compatibility_mode=>'24.2'
,p_flow_language=>'pt-br'
,p_flow_language_derived_from=>'FLOW_PRIMARY_LANGUAGE'
,p_date_time_format=>'DD/MM/YYYY HH24:MI'
,p_timestamp_format=>'DS'
,p_timestamp_tz_format=>'DS'
,p_direction_right_to_left=>'N'
,p_flow_image_prefix=>nvl(wwv_flow_application_install.get_image_prefix, '')
,p_authentication_id=>wwv_flow_imp.id(10200000000000700)
,p_application_tab_set=>1
,p_logo_type=>'T'
,p_logo_text=>'✨ APEX AI'
,p_public_user=>'APEX_PUBLIC_USER'
,p_proxy_server=>nvl(wwv_flow_application_install.get_proxy, '')
,p_no_proxy_domains=>nvl(wwv_flow_application_install.get_no_proxy_domains, '')
,p_flow_version=>'1.0'
,p_flow_status=>'AVAILABLE_W_EDIT_LINK'
,p_exact_substitutions_only=>'Y'
,p_browser_cache=>'N'
,p_browser_frame=>'S'
,p_deep_linking=>'Y'
,p_runtime_api_usage=>'T'
,p_authorize_public_pages_yn=>'Y'
,p_rejoin_existing_sessions=>'P'
,p_csv_encoding=>'Y'
,p_substitution_string_01=>'APP_NAME'
,p_substitution_value_01=>'APEX AI Layer'
,p_file_prefix=>nvl(wwv_flow_application_install.get_static_app_file_prefix, '')
,p_print_server_type=>'INSTANCE'
,p_file_storage=>'DB'
,p_is_pwa=>'N'
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- AUTHENTICATION SCHEME
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_shared.create_authentication(
 p_id=>wwv_flow_imp.id(10200000000000700)
,p_name=>'APEX Authentication'
,p_scheme_type=>'NATIVE_APEX_ACCOUNTS'
,p_use_secure_cookie_yn=>'N'
,p_ras_mode=>0
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- NAVIGATION LIST
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_shared.create_list(
 p_id=>wwv_flow_imp.id(10200000000000800)
,p_name=>'Navigation Menu'
,p_list_status=>'PUBLIC'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(10200000000000801)
,p_list_item_display_sequence=>10
,p_list_item_link_text=>'Início'
,p_list_item_link_target=>'f?p=&APP_ID.:1:&SESSION.::&DEBUG.::'
,p_list_item_icon=>'fa-home'
,p_list_id=>wwv_flow_imp.id(10200000000000800)
,p_is_current_list_item=>'YES'
,p_list_item_current_type=>'TARGET_PAGE'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(10200000000000802)
,p_list_item_display_sequence=>20
,p_list_item_link_text=>'Assistente IA'
,p_list_item_link_target=>'f?p=&APP_ID.:2:&SESSION.::&DEBUG.::'
,p_list_item_icon=>'fa-magic'
,p_list_id=>wwv_flow_imp.id(10200000000000800)
,p_is_current_list_item=>'YES'
,p_list_item_current_type=>'TARGET_PAGE'
);
wwv_flow_imp_shared.create_list_item(
 p_id=>wwv_flow_imp.id(10200000000000803)
,p_list_item_display_sequence=>30
,p_list_item_link_text=>'Administração'
,p_list_item_link_target=>'f?p=&APP_ID.:3:&SESSION.::&DEBUG.::'
,p_list_item_icon=>'fa-cog'
,p_list_id=>wwv_flow_imp.id(10200000000000800)
,p_is_current_list_item=>'YES'
,p_list_item_current_type=>'TARGET_PAGE'
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- BREADCRUMB
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_shared.create_menu(
 p_id=>wwv_flow_imp.id(10200000000000820)
,p_name=>'Breadcrumb'
);
wwv_flow_imp_shared.create_menu_option(
 p_id=>wwv_flow_imp.id(10200000000000821)
,p_parent_id=>0
,p_option_sequence=>10
,p_short_name=>'Início'
,p_link=>'f?p=&APP_ID.:1:&SESSION.'
,p_page_id=>1
);
wwv_flow_imp_shared.create_menu_option(
 p_id=>wwv_flow_imp.id(10200000000000822)
,p_parent_id=>wwv_flow_imp.id(10200000000000821)
,p_option_sequence=>20
,p_short_name=>'Assistente IA'
,p_link=>'f?p=&APP_ID.:2:&SESSION.'
,p_page_id=>2
);
wwv_flow_imp_shared.create_menu_option(
 p_id=>wwv_flow_imp.id(10200000000000823)
,p_parent_id=>wwv_flow_imp.id(10200000000000821)
,p_option_sequence=>30
,p_short_name=>'Administração'
,p_link=>'f?p=&APP_ID.:3:&SESSION.'
,p_page_id=>3
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- LOV: USE CASES
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_shared.create_list_of_values(
 p_id=>wwv_flow_imp.id(10200000000000850)
,p_lov_name=>'LOV_USE_CASES'
,p_lov_query=>'.'||wwv_flow_imp.id(10200000000000850)||'.'
,p_location=>'STATIC'
);
wwv_flow_imp_shared.create_static_lov_data(
 p_id=>wwv_flow_imp.id(10200000000000851)
,p_lov_disp_sequence=>10
,p_lov_disp_value=>'Gerar SQL para Relatório'
,p_lov_return_value=>'GEN_IR_SQL'
);
wwv_flow_imp_shared.create_static_lov_data(
 p_id=>wwv_flow_imp.id(10200000000000852)
,p_lov_disp_sequence=>20
,p_lov_disp_value=>'Explicar Página'
,p_lov_return_value=>'EXPLAIN_PAGE'
);
wwv_flow_imp_shared.create_static_lov_data(
 p_id=>wwv_flow_imp.id(10200000000000853)
,p_lov_disp_sequence=>30
,p_lov_disp_value=>'Sugerir Melhorias'
,p_lov_return_value=>'IMPROVE_PAGE'
);
wwv_flow_imp_shared.create_static_lov_data(
 p_id=>wwv_flow_imp.id(10200000000000854)
,p_lov_disp_sequence=>40
,p_lov_disp_value=>'Gerar Validação PL/SQL'
,p_lov_return_value=>'GEN_VALIDATION'
);
wwv_flow_imp_shared.create_static_lov_data(
 p_id=>wwv_flow_imp.id(10200000000000855)
,p_lov_disp_sequence=>50
,p_lov_disp_value=>'Detectar Queries Lentas'
,p_lov_return_value=>'DETECT_SLOW'
);
wwv_flow_imp_shared.create_static_lov_data(
 p_id=>wwv_flow_imp.id(10200000000000856)
,p_lov_disp_sequence=>60
,p_lov_disp_value=>'Documentar Aplicação'
,p_lov_return_value=>'DOC_APP'
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- PAGE 1: INÍCIO (HOME)
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_page.create_page(
 p_id=>1
,p_name=>'Início'
,p_alias=>'INICIO'
,p_step_title=>'APEX AI Layer - Início'
,p_autocomplete_on_off=>'OFF'
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'18'
);
-- Breadcrumb region
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000101)
,p_plug_name=>'Breadcrumb'
,p_region_name=>'breadcrumb_p1'
,p_plug_display_sequence=>10
,p_plug_template=>wwv_flow_imp.id(0)
,p_plug_display_point=>'REGION_POSITION_01'
,p_menu_id=>wwv_flow_imp.id(10200000000000820)
,p_plug_source_type=>'NATIVE_BREADCRUMB'
,p_menu_child_id=>wwv_flow_imp.id(10200000000000821)
);
-- Stats Cards region
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000102)
,p_plug_name=>'Estatísticas'
,p_region_name=>'stats_p1'
,p_plug_display_sequence=>20
,p_plug_template=>wwv_flow_imp.id(0)
,p_plug_display_point=>'BODY'
,p_plug_source_type=>'NATIVE_CARDS'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'SELECT',
'  ''Total Interações'' AS card_title,',
'  TO_CHAR(COUNT(*)) AS card_text,',
'  ''fa-comments-o'' AS card_icon,',
'  ''u-color-1'' AS card_color,',
'  NULL AS card_link',
'FROM apex_ai_interactions',
'UNION ALL',
'SELECT',
'  ''Hoje'',',
'  TO_CHAR(COUNT(*)),',
'  ''fa-calendar'',',
'  ''u-color-2'',',
'  NULL',
'FROM apex_ai_interactions',
'WHERE TRUNC(created_at) = TRUNC(SYSDATE)',
'UNION ALL',
'SELECT',
'  ''Modelos Usados'',',
'  TO_CHAR(COUNT(DISTINCT model_used)),',
'  ''fa-cube'',',
'  ''u-color-3'',',
'  NULL',
'FROM apex_ai_interactions',
'UNION ALL',
'SELECT',
'  ''Templates Ativos'',',
'  TO_CHAR(COUNT(*)),',
'  ''fa-file-text-o'',',
'  ''u-color-4'',',
'  NULL',
'FROM apex_ai_prompt_templates',
'WHERE is_active = ''Y'''
))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'card_title_column', 'CARD_TITLE',
  'card_text_column', 'CARD_TEXT',
  'card_icon_source', 'COLUMN',
  'card_icon_column', 'CARD_ICON',
  'card_color_column', 'CARD_COLOR'
)).to_clob
);
-- Quick Actions region
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000103)
,p_plug_name=>'Ações Rápidas'
,p_region_name=>'actions_p1'
,p_plug_display_sequence=>30
,p_plug_template=>wwv_flow_imp.id(0)
,p_plug_display_point=>'BODY'
,p_plug_source_type=>'NATIVE_STATIC_CONTENT'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<div class="t-Cards t-Cards--compact t-Cards--displayIcons t-Cards--3cols">',
'  <ul class="t-Cards-items">',
'    <li class="t-Cards-item">',
'      <a href="f?p=&APP_ID.:2:&SESSION.::&DEBUG.::P2_USE_CASE:GEN_IR_SQL" class="t-Card">',
'        <div class="t-Card-wrap">',
'          <div class="t-Card-icon"><span class="t-Icon fa-database"></span></div>',
'          <div class="t-Card-titleWrap"><h3 class="t-Card-title">Gerar SQL IR</h3></div>',
'          <div class="t-Card-body">Gere SQL para Relatórios Interativos em linguagem natural</div>',
'        </div>',
'      </a>',
'    </li>',
'    <li class="t-Cards-item">',
'      <a href="f?p=&APP_ID.:2:&SESSION.::&DEBUG.::P2_USE_CASE:IMPROVE_PAGE" class="t-Card">',
'        <div class="t-Card-wrap">',
'          <div class="t-Card-icon"><span class="t-Icon fa-lightbulb-o"></span></div>',
'          <div class="t-Card-titleWrap"><h3 class="t-Card-title">Melhorar Página</h3></div>',
'          <div class="t-Card-body">Sugestões de UX, performance e acessibilidade</div>',
'        </div>',
'      </a>',
'    </li>',
'    <li class="t-Cards-item">',
'      <a href="f?p=&APP_ID.:2:&SESSION.::&DEBUG.::P2_USE_CASE:EXPLAIN_PAGE" class="t-Card">',
'        <div class="t-Card-wrap">',
'          <div class="t-Card-icon"><span class="t-Icon fa-book"></span></div>',
'          <div class="t-Card-titleWrap"><h3 class="t-Card-title">Documentar Página</h3></div>',
'          <div class="t-Card-body">Gere documentação técnica automática em PT-BR</div>',
'        </div>',
'      </a>',
'    </li>',
'    <li class="t-Cards-item">',
'      <a href="f?p=&APP_ID.:2:&SESSION.::&DEBUG.::P2_USE_CASE:GEN_VALIDATION" class="t-Card">',
'        <div class="t-Card-wrap">',
'          <div class="t-Card-icon"><span class="t-Icon fa-check-circle-o"></span></div>',
'          <div class="t-Card-titleWrap"><h3 class="t-Card-title">Gerar Validação</h3></div>',
'          <div class="t-Card-body">Crie validações PL/SQL a partir de regras de negócio</div>',
'        </div>',
'      </a>',
'    </li>',
'    <li class="t-Cards-item">',
'      <a href="f?p=&APP_ID.:2:&SESSION.::&DEBUG.::P2_USE_CASE:DETECT_SLOW" class="t-Card">',
'        <div class="t-Card-wrap">',
'          <div class="t-Card-icon"><span class="t-Icon fa-tachometer"></span></div>',
'          <div class="t-Card-titleWrap"><h3 class="t-Card-title">Detectar Lentidão</h3></div>',
'          <div class="t-Card-body">Identifique queries lentas e sugira índices</div>',
'        </div>',
'      </a>',
'    </li>',
'    <li class="t-Cards-item">',
'      <a href="f?p=&APP_ID.:2:&SESSION.::&DEBUG.::P2_USE_CASE:DOC_APP" class="t-Card">',
'        <div class="t-Card-wrap">',
'          <div class="t-Card-icon"><span class="t-Icon fa-files-o"></span></div>',
'          <div class="t-Card-titleWrap"><h3 class="t-Card-title">Documentar App</h3></div>',
'          <div class="t-Card-body">Documentação completa da aplicação APEX</div>',
'        </div>',
'      </a>',
'    </li>',
'  </ul>',
'</div>'
))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML'
)).to_clob
);
-- Recent interactions
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000104)
,p_plug_name=>'Últimas Interações'
,p_region_name=>'recent_p1'
,p_plug_display_sequence=>40
,p_plug_template=>wwv_flow_imp.id(0)
,p_plug_display_point=>'BODY'
,p_plug_source_type=>'NATIVE_IR'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'SELECT',
'  interaction_id     AS "ID",',
'  use_case_code      AS "Caso de Uso",',
'  session_id         AS "Sessão",',
'  app_id             AS "App",',
'  page_id            AS "Página",',
'  status             AS "Status",',
'  tokens_input       AS "Tokens Entrada",',
'  tokens_output      AS "Tokens Saída",',
'  model_used         AS "Modelo",',
'  TO_CHAR(created_at, ''DD/MM/YYYY HH24:MI:SS'') AS "Criado em",',
'  created_by         AS "Usuário"',
'FROM apex_ai_interactions',
'ORDER BY created_at DESC'
))
);
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id(10200000000000105)
,p_max_row_count=>'1000'
,p_show_nulls_as=>'-'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_report_list_mode=>'TABS'
,p_show_detail_link=>'N'
,p_show_notify=>'Y'
,p_download_formats=>'CSV:HTML:XLSX:PDF'
,p_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
,p_internal_uid=>10200000000000105
);
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(10200000000000106)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'DEFAULT'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'ID:Caso de Uso:Sessão:App:Página:Status:Tokens Entrada:Tokens Saída:Modelo:Criado em:Usuário'
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- PAGE 2: ASSISTENTE IA
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_page.create_page(
 p_id=>2
,p_name=>'Assistente IA'
,p_alias=>'ASSISTENTE-IA'
,p_step_title=>'Assistente IA'
,p_autocomplete_on_off=>'OFF'
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'18'
,p_javascript_code_onload=>wwv_flow_string.join(wwv_flow_t_varchar2(
'// Auto-resize textarea',
'document.getElementById("P2_MENSAGEM") && document.getElementById("P2_MENSAGEM").addEventListener("input", function() {',
'  this.style.height = "auto";',
'  this.style.height = (this.scrollHeight) + "px";',
'});',
'// Focus on message field',
'setTimeout(function() {',
'  var el = document.getElementById("P2_MENSAGEM");',
'  if (el) el.focus();',
'}, 300);'
))
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'#ai-response-area { font-family: monospace; white-space: pre-wrap; background: #f8f9fa; border: 1px solid #dee2e6; border-radius: 4px; padding: 12px; min-height: 120px; max-height: 500px; overflow-y: auto; }',
'#ai-response-area.loading { opacity: 0.6; }',
'.ai-copy-btn { margin-top: 8px; }',
'#P2_MENSAGEM { min-height: 80px; resize: vertical; }'
))
);
-- Breadcrumb
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000201)
,p_plug_name=>'Breadcrumb'
,p_region_name=>'breadcrumb_p2'
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_01'
,p_menu_id=>wwv_flow_imp.id(10200000000000820)
,p_plug_source_type=>'NATIVE_BREADCRUMB'
,p_menu_child_id=>wwv_flow_imp.id(10200000000000822)
);
-- Input region
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000202)
,p_plug_name=>'Configurar Consulta'
,p_region_name=>'input_region_p2'
,p_plug_display_sequence=>20
,p_plug_display_point=>'BODY'
,p_plug_template=>wwv_flow_imp.id(0)
,p_region_template_options=>'#DEFAULT#:t-Region--stacked'
,p_plug_source_type=>'NATIVE_STATIC_CONTENT'
,p_plug_source=>''
);
-- Use case select
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000210)
,p_name=>'P2_USE_CASE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_prompt=>'Tipo de Assistência'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>'LOV_USE_CASES'
,p_lov_display_null=>'YES'
,p_lov_null_text=>'-- Selecione --'
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_is_required=>'Y'
,p_item_comment=>'Use case selector'
);
-- App ID
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000211)
,p_name=>'P2_APP_ID'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_prompt=>'App ID (opcional)'
,p_display_as=>'NATIVE_NUMBER_FIELD'
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_item_comment=>'APEX application ID for context'
);
-- Page ID
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000212)
,p_name=>'P2_PAGE_ID'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_prompt=>'Página ID (opcional)'
,p_display_as=>'NATIVE_NUMBER_FIELD'
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_item_comment=>'APEX page ID for context'
);
-- Message textarea
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000213)
,p_name=>'P2_MENSAGEM'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_prompt=>'Sua Solicitação'
,p_display_as=>'NATIVE_TEXTAREA'
,p_cSize=>80
,p_cMaxlength=>32767
,p_cHeight=>5
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_is_required=>'Y'
,p_item_comment=>'Natural language request to AI'
);
-- Submit button
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10200000000000220)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_button_name=>'ENVIAR'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--primary:t-Button--iconLeft'
,p_button_template_id=>wwv_flow_imp.id(0)
,p_button_image_alt=>'✨ Enviar ao IA'
,p_button_position=>'BELOW_BOX'
,p_button_condition_type=>'NEVER'
);
-- Async send button (submits via AJAX)
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10200000000000221)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_button_name=>'BTN_ENVIAR_IA'
,p_button_action=>'DEFINED_BY_DA'
,p_button_template_options=>'#DEFAULT#:t-Button--primary:t-Button--iconLeft'
,p_button_template_id=>wwv_flow_imp.id(0)
,p_button_image_alt=>'✨ Enviar ao IA'
,p_button_position=>'BELOW_BOX'
,p_button_css_classes=>'ai-send-btn'
,p_icon_css_classes=>'fa-paper-plane'
);
-- Limpar button
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10200000000000222)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(10200000000000202)
,p_button_name=>'BTN_LIMPAR'
,p_button_action=>'DEFINED_BY_DA'
,p_button_template_options=>'#DEFAULT#:t-Button--simple'
,p_button_template_id=>wwv_flow_imp.id(0)
,p_button_image_alt=>'Limpar'
,p_button_position=>'BELOW_BOX'
);
-- Response region
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000230)
,p_plug_name=>'Resposta do IA'
,p_region_name=>'response_region_p2'
,p_plug_display_sequence=>30
,p_plug_display_point=>'BODY'
,p_plug_template=>wwv_flow_imp.id(0)
,p_region_template_options=>'#DEFAULT#:t-Region--stacked'
,p_plug_source_type=>'NATIVE_STATIC_CONTENT'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<div id="ai-response-area"><em class="t-Form-itemDesc">A resposta aparecerá aqui...</em></div>',
'<div style="margin-top:8px; display:flex; gap:8px;">',
'  <button type="button" class="t-Button t-Button--small ai-copy-btn" id="btn-copy-response" style="display:none">',
'    <span class="t-Icon fa-copy"></span> Copiar',
'  </button>',
'  <button type="button" class="t-Button t-Button--small t-Button--success" id="btn-save-artifact" style="display:none">',
'    <span class="t-Icon fa-save"></span> Salvar Artefato',
'  </button>',
'</div>',
'<script>',
'document.getElementById("btn-copy-response") && document.getElementById("btn-copy-response").addEventListener("click", function() {',
'  var txt = document.getElementById("ai-response-area").innerText;',
'  navigator.clipboard.writeText(txt).then(function() {',
'    apex.message.showPageSuccess("Copiado para a área de transferência!");',
'  });',
'});',
'</script>'
))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML'
)).to_clob
);
-- Hidden: interaction ID for save artifact
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000240)
,p_name=>'P2_INTERACTION_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(10200000000000230)
,p_display_as=>'NATIVE_HIDDEN'
,p_field_template=>wwv_flow_imp.id(0)
);
-- DA: Send to AI via AJAX
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(10200000000000250)
,p_name=>'Enviar ao IA'
,p_event_sequence=>10
,p_triggering_element_type=>'BUTTON'
,p_triggering_button_id=>wwv_flow_imp.id(10200000000000221)
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'click'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(10200000000000251)
,p_event_id=>wwv_flow_imp.id(10200000000000250)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attribute_01=>wwv_flow_string.join(wwv_flow_t_varchar2(
'var useCase = $v("P2_USE_CASE");',
'var mensagem = $v("P2_MENSAGEM");',
'if (!useCase || !mensagem) {',
'  apex.message.showErrors([{type:"error",location:"page",message:"Preencha o tipo de assistência e a solicitação."}]);',
'  return;',
'}',
'var responseArea = document.getElementById("ai-response-area");',
'responseArea.innerHTML = ''<span class="t-Icon fa-spinner fa-spin"></span> Processando...'';',
'responseArea.classList.add("loading");',
'document.getElementById("btn-copy-response").style.display = "none";',
'document.getElementById("btn-save-artifact").style.display = "none";',
'apex.server.process("CALL_AI", {',
'  x01: useCase,',
'  x02: mensagem,',
'  x03: $v("P2_APP_ID"),',
'  x04: $v("P2_PAGE_ID")',
'}, {',
'  dataType: "json",',
'  success: function(data) {',
'    responseArea.classList.remove("loading");',
'    if (data.error) {',
'      responseArea.innerHTML = ''<span style="color:red">Erro: '' + apex.util.escapeHTML(data.error) + ''</span>'';',
'    } else {',
'      responseArea.innerText = data.response;',
'      $s("P2_INTERACTION_ID", data.interaction_id || "");',
'      document.getElementById("btn-copy-response").style.display = "inline-flex";',
'      document.getElementById("btn-save-artifact").style.display = "inline-flex";',
'    }',
'  },',
'  error: function(xhr) {',
'    responseArea.classList.remove("loading");',
'    responseArea.innerHTML = ''<span style="color:red">Erro de comunicação: '' + xhr.statusText + ''</span>'';',
'  }',
'});'
))
);
-- DA: Clear
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(10200000000000260)
,p_name=>'Limpar'
,p_event_sequence=>20
,p_triggering_element_type=>'BUTTON'
,p_triggering_button_id=>wwv_flow_imp.id(10200000000000222)
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'click'
);
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(10200000000000261)
,p_event_id=>wwv_flow_imp.id(10200000000000260)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attribute_01=>wwv_flow_string.join(wwv_flow_t_varchar2(
'$s("P2_MENSAGEM", "");',
'$s("P2_USE_CASE", "");',
'$s("P2_APP_ID", "");',
'$s("P2_PAGE_ID", "");',
'$s("P2_INTERACTION_ID", "");',
'var responseArea = document.getElementById("ai-response-area");',
'responseArea.innerHTML = ''<em class="t-Form-itemDesc">A resposta aparecerá aqui...</em>'';',
'document.getElementById("btn-copy-response").style.display = "none";',
'document.getElementById("btn-save-artifact").style.display = "none";'
))
);
-- AJAX Process: CALL_AI
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10200000000000270)
,p_process_sequence=>10
,p_process_point=>'AJAX_CALLBACK'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'CALL_AI'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'DECLARE',
'  l_use_case   VARCHAR2(50)  := apex_application.g_x01;',
'  l_message    CLOB          := apex_application.g_x02;',
'  l_app_id     NUMBER        := TO_NUMBER(NULLIF(apex_application.g_x03, ''''));',
'  l_page_id    NUMBER        := TO_NUMBER(NULLIF(apex_application.g_x04, ''''));',
'  l_response   CLOB;',
'  l_int_id     NUMBER;',
'BEGIN',
'  l_response := apex_ai_pkg.ask_ai(',
'    p_use_case_code => l_use_case,',
'    p_user_message  => l_message,',
'    p_app_id        => l_app_id,',
'    p_page_id       => l_page_id',
'  );',
'  -- Get last interaction ID for save artifact',
'  BEGIN',
'    SELECT MAX(interaction_id) INTO l_int_id',
'      FROM apex_ai_interactions',
'     WHERE session_id = V(''APP_SESSION'');',
'  EXCEPTION WHEN OTHERS THEN l_int_id := NULL;',
'  END;',
'  apex_json.open_object;',
'  apex_json.write(''response'', l_response);',
'  apex_json.write(''interaction_id'', l_int_id);',
'  apex_json.close_object;',
'EXCEPTION',
'  WHEN OTHERS THEN',
'    apex_json.open_object;',
'    apex_json.write(''error'', SQLERRM);',
'    apex_json.close_object;',
'END;'
))
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- PAGE 3: ADMINISTRAÇÃO
--------------------------------------------------------------------------------
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>nvl(wwv_flow_application_install.get_workspace_id, 1000000)
,p_default_application_id=>nvl(wwv_flow_application_install.get_application_id, 200)
,p_default_id_offset=>nvl(wwv_flow_application_install.get_offset, 10200000000000000)
,p_default_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
);
wwv_flow_imp_page.create_page(
 p_id=>3
,p_name=>'Administração'
,p_alias=>'ADMINISTRACAO'
,p_step_title=>'Administração'
,p_autocomplete_on_off=>'OFF'
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'18'
);
-- Breadcrumb
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000301)
,p_plug_name=>'Breadcrumb'
,p_region_name=>'breadcrumb_p3'
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_01'
,p_menu_id=>wwv_flow_imp.id(10200000000000820)
,p_plug_source_type=>'NATIVE_BREADCRUMB'
,p_menu_child_id=>wwv_flow_imp.id(10200000000000823)
);
-- Config region
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000302)
,p_plug_name=>'Configuração da API'
,p_region_name=>'config_region_p3'
,p_plug_display_sequence=>20
,p_plug_display_point=>'BODY'
,p_plug_template=>wwv_flow_imp.id(0)
,p_region_template_options=>'#DEFAULT#:t-Region--stacked'
,p_plug_source_type=>'NATIVE_STATIC_CONTENT'
,p_plug_source=>''
);
-- API Key field
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000310)
,p_name=>'P3_API_KEY'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_prompt=>'Claude API Key'
,p_display_as=>'NATIVE_PASSWORD'
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_item_comment=>'Enter your Anthropic API key (sk-ant-...)'
);
-- Model field
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000311)
,p_name=>'P3_MODEL'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_prompt=>'Modelo Claude'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>50
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_item_comment=>'e.g. claude-sonnet-4-20250514'
);
-- Max tokens field
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000312)
,p_name=>'P3_MAX_TOKENS'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_prompt=>'Max Tokens'
,p_display_as=>'NATIVE_NUMBER_FIELD'
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
);
-- Rate limit field
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000313)
,p_name=>'P3_MAX_CALLS'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_prompt=>'Max Chamadas por Sessão'
,p_display_as=>'NATIVE_NUMBER_FIELD'
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
);
-- Wallet path
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10200000000000314)
,p_name=>'P3_WALLET_PATH'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_prompt=>'Wallet Path (opcional)'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>60
,p_field_template=>wwv_flow_imp.id(0)
,p_item_template_options=>'#DEFAULT#'
,p_item_comment=>'Leave empty for Oracle 23ai OS trust store. e.g. file:/opt/oracle/wallet'
);
-- Save button
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10200000000000320)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_button_name=>'SALVAR_CONFIG'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--primary'
,p_button_template_id=>wwv_flow_imp.id(0)
,p_button_image_alt=>'Salvar Configurações'
,p_button_position=>'BELOW_BOX'
,p_button_request=>'SALVAR_CONFIG'
);
-- Test connection button
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10200000000000321)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(10200000000000302)
,p_button_name=>'TESTAR_CONEXAO'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--success'
,p_button_template_id=>wwv_flow_imp.id(0)
,p_button_image_alt=>'Testar Conexão'
,p_button_position=>'BELOW_BOX'
,p_button_request=>'TESTAR_CONEXAO'
);
-- Prompt Templates IR
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10200000000000330)
,p_plug_name=>'Templates de Prompt'
,p_region_name=>'templates_region_p3'
,p_plug_display_sequence=>30
,p_plug_display_point=>'BODY'
,p_plug_template=>wwv_flow_imp.id(0)
,p_plug_source_type=>'NATIVE_IR'
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'SELECT',
'  template_id        AS "ID",',
'  use_case_code      AS "Código",',
'  template_name      AS "Nome",',
'  is_active          AS "Ativo",',
'  version            AS "Versão",',
'  TO_CHAR(updated_at, ''DD/MM/YYYY HH24:MI'') AS "Atualizado",',
'  updated_by         AS "Atualizado por"',
'FROM apex_ai_prompt_templates',
'ORDER BY template_id'
))
);
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id(10200000000000331)
,p_max_row_count=>'500'
,p_show_nulls_as=>'-'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_report_list_mode=>'TABS'
,p_show_detail_link=>'N'
,p_show_notify=>'Y'
,p_owner=>nvl(wwv_flow_application_install.get_schema, 'APEX_AI')
,p_internal_uid=>10200000000000331
);
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(10200000000000332)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'TEMPLATES_DEFAULT'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'ID:Código:Nome:Ativo:Versão:Atualizado:Atualizado por'
);
-- Process: Load config on page load
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10200000000000340)
,p_process_sequence=>10
,p_process_point=>'AFTER_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Carregar Configurações'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'BEGIN',
'  :P3_MODEL      := apex_ai_pkg.get_config(''API_MODEL'');',
'  :P3_MAX_TOKENS := apex_ai_pkg.get_config(''API_MAX_TOKENS'');',
'  :P3_MAX_CALLS  := apex_ai_pkg.get_config(''MAX_CALLS_PER_SESSION'');',
'  :P3_WALLET_PATH := apex_ai_pkg.get_config(''WALLET_PATH'');',
'  -- Do not pre-fill API key (security)',
'END;'
))
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
);
-- Process: Save config
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10200000000000341)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Salvar Configurações'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'BEGIN',
'  IF :REQUEST = ''SALVAR_CONFIG'' THEN',
'    IF :P3_API_KEY IS NOT NULL THEN',
'      apex_ai_pkg.set_config(''API_KEY'', :P3_API_KEY);',
'    END IF;',
'    IF :P3_MODEL IS NOT NULL THEN',
'      apex_ai_pkg.set_config(''API_MODEL'', :P3_MODEL);',
'    END IF;',
'    IF :P3_MAX_TOKENS IS NOT NULL THEN',
'      apex_ai_pkg.set_config(''API_MAX_TOKENS'', TO_CHAR(:P3_MAX_TOKENS));',
'    END IF;',
'    IF :P3_MAX_CALLS IS NOT NULL THEN',
'      apex_ai_pkg.set_config(''MAX_CALLS_PER_SESSION'', TO_CHAR(:P3_MAX_CALLS));',
'    END IF;',
'    apex_ai_pkg.set_config(''WALLET_PATH'', :P3_WALLET_PATH);',
'    apex_application.g_print_success_message := ''Configurações salvas com sucesso!'';',
'  END IF;',
'END;'
))
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SALVAR_CONFIG'
,p_process_when_type=>'REQUEST_EQUALS_CONDITION'
);
-- Process: Test connection
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10200000000000342)
,p_process_sequence=>30
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Testar Conexão Claude API'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'DECLARE',
'  l_response CLOB;',
'BEGIN',
'  l_response := apex_ai_pkg.call_claude_api(',
'    p_system_prompt => ''Você é um assistente de teste. Responda apenas: OK'',' ,
'    p_user_message  => ''ping'',',
'    p_max_tokens    => 10',
'  );',
'  IF l_response LIKE ''%error%'' OR l_response LIKE ''%Error%'' THEN',
'    apex_error.add_error(',
'      p_message => ''Falha na conexão: '' || SUBSTR(l_response, 1, 500),',
'      p_display_location => apex_error.c_inline_in_notification',
'    );',
'  ELSE',
'    apex_application.g_print_success_message := ''Conexão com Claude API: OK! Resposta: '' || SUBSTR(apex_ai_pkg.extract_response_text(l_response), 1, 100);',
'  END IF;',
'END;'
))
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'TESTAR_CONEXAO'
,p_process_when_type=>'REQUEST_EQUALS_CONDITION'
);
wwv_flow_imp.component_end;
end;
/
--------------------------------------------------------------------------------
-- END ENVIRONMENT
--------------------------------------------------------------------------------
begin
wwv_flow_imp.import_end(p_auto_install_sup_obj => nvl(wwv_flow_application_install.get_auto_install_sup_obj, false));
commit;
end;
/
set verify on feedback on define on
prompt  ...done - APEX AI Layer app created successfully!
