#!/bin/bash
# ============================================================================
# APEX AI Layer - Schema creation (runs once on first container start)
# Executed by gvenzl/oracle-free init mechanism
# ============================================================================

set -e

SCHEMA="${APEX_AI_SCHEMA:-APEX_AI}"
SCHEMA_PWD="${APEX_AI_PASSWORD:-ApexAI_P@ssw0rd}"
PDB="${ORACLE_PDB:-FREEPDB1}"
WALLET_PWD="${WALLET_PWD:-}"

echo "============================================================"
echo " Creating schema: ${SCHEMA} in PDB: ${PDB}"
echo "============================================================"

# Create schema
sqlplus -S sys/"${ORACLE_PWD}"@localhost:1521/"${PDB}" as sysdba <<EOF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

-- Create schema user
CREATE USER ${SCHEMA} IDENTIFIED BY "${SCHEMA_PWD}"
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA UNLIMITED ON USERS;

-- Required privileges
GRANT CREATE SESSION        TO ${SCHEMA};
GRANT CREATE TABLE          TO ${SCHEMA};
GRANT CREATE SEQUENCE       TO ${SCHEMA};
GRANT CREATE PROCEDURE      TO ${SCHEMA};
GRANT CREATE VIEW           TO ${SCHEMA};
GRANT CREATE TRIGGER        TO ${SCHEMA};
GRANT EXECUTE ON UTL_HTTP   TO ${SCHEMA};
GRANT EXECUTE ON DBMS_CRYPTO TO ${SCHEMA};
GRANT EXECUTE ON DBMS_SQL   TO ${SCHEMA};

-- ACL for outbound HTTPS to Claude API
BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host       => 'api.anthropic.com',
    lower_port => 443,
    upper_port => 443,
    ace        => xs\$ace_type(
      privilege_list => xs\$name_list('connect','resolve'),
      principal_name => '${SCHEMA}',
      principal_type => xs_acl.ptype_db
    )
  );
END;
/

COMMIT;
EXIT 0;
EOF

echo "Schema ${SCHEMA} created."

# ----------------------------------------------------------------
# Oracle Wallet setup (only if WALLET_PWD is set)
# ----------------------------------------------------------------
if [ -n "${WALLET_PWD}" ]; then
  echo "Setting up Oracle Wallet for HTTPS..."
  WALLET_DIR=/opt/oracle/wallet

  # Create wallet
  "${ORACLE_HOME}/bin/orapki" wallet create \
    -wallet "${WALLET_DIR}" \
    -pwd "${WALLET_PWD}" \
    -auto_login 2>/dev/null || true

  # Import OS trusted CA certs
  if [ -f /etc/ssl/certs/ca-bundle.crt ]; then
    # Split bundle and import each cert
    csplit -z -f /tmp/apex_ai_cert_ /etc/ssl/certs/ca-bundle.crt \
      '/-----BEGIN CERTIFICATE-----/' '{*}' 2>/dev/null || true
    for cert in /tmp/apex_ai_cert_*; do
      "${ORACLE_HOME}/bin/orapki" wallet add \
        -wallet "${WALLET_DIR}" \
        -trusted_cert -cert "${cert}" \
        -pwd "${WALLET_PWD}" 2>/dev/null || true
    done
    rm -f /tmp/apex_ai_cert_*
  fi

  echo "Wallet configured at ${WALLET_DIR}"

  # Store wallet config in DB
  sqlplus -S "${SCHEMA}"/"${SCHEMA_PWD}"@localhost:1521/"${PDB}" <<EOF2
BEGIN
  UPDATE apex_ai_config SET config_value = 'file:${WALLET_DIR}' WHERE config_key = 'WALLET_PATH';
  IF SQL%ROWCOUNT = 0 THEN
    INSERT INTO apex_ai_config (config_key, config_value, description)
    VALUES ('WALLET_PATH', 'file:${WALLET_DIR}', 'Oracle Wallet path for HTTPS');
  END IF;
  UPDATE apex_ai_config SET config_value = '${WALLET_PWD}' WHERE config_key = 'WALLET_PWD';
  IF SQL%ROWCOUNT = 0 THEN
    INSERT INTO apex_ai_config (config_key, config_value, description)
    VALUES ('WALLET_PWD', '${WALLET_PWD}', 'Oracle Wallet password');
  END IF;
  COMMIT;
END;
/
EXIT 0;
EOF2
else
  echo "WALLET_PWD not set - using OS trust store (Oracle 23ai default). No wallet created."
fi

echo "============================================================"
echo " Init script 01 completed."
echo "============================================================"
