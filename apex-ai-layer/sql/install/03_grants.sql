-- ============================================================================
-- APEX AI Layer - Grants
-- Run as SYS or DBA to grant necessary privileges to APEX_AI schema
-- ============================================================================

PROMPT >> Granting privileges to APEX_AI...

-- Required for UTL_HTTP (alternative to APEX_WEB_SERVICE)
GRANT EXECUTE ON UTL_HTTP TO APEX_AI;
GRANT EXECUTE ON DBMS_CRYPTO TO APEX_AI;
GRANT EXECUTE ON DBMS_SQL TO APEX_AI;

-- ACL for outbound HTTP to Claude API
BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host => 'api.anthropic.com',
    ace  => xs$ace_type(
      privilege_list => xs$name_list('connect','resolve'),
      principal_name => 'APEX_AI',
      principal_type => xs_acl.ptype_db
    )
  );
END;
/

-- ACL for HTTPS (port 443)
BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host       => 'api.anthropic.com',
    lower_port => 443,
    upper_port => 443,
    ace        => xs$ace_type(
      privilege_list => xs$name_list('connect'),
      principal_name => 'APEX_AI',
      principal_type => xs_acl.ptype_db
    )
  );
END;
/

-- Oracle Wallet for HTTPS (SSL) - create if needed
-- Note: You may need to configure a wallet with CA certificates
-- for HTTPS connections to api.anthropic.com

PROMPT >> Grants applied successfully!
