# ============================================================================
# APEX AI Layer - Oracle 23ai Free + APEX Docker Image
# Base: gvenzl/oracle-free:23-slim-faststart
# Build: docker build -t oracle26ai-apex:latest .
# ============================================================================

FROM gvenzl/oracle-free:23-slim-faststart

USER root

# Install required tools
RUN microdnf install -y \
    curl \
    openssl \
    unzip \
    && microdnf clean all

# Create wallet directory
RUN mkdir -p /opt/oracle/wallet && \
    chown -R oracle:oinstall /opt/oracle/wallet

# Copy DB init scripts (run once on first container start)
COPY scripts/init/ /container-entrypoint-initdb.d/

# Copy application SQL files (available inside container)
COPY apex-ai-layer/ /opt/oracle/apex-ai-layer/
RUN chown -R oracle:oinstall /opt/oracle/apex-ai-layer

USER oracle

# Expose Oracle DB and APEX/ORDS ports
EXPOSE 1521 8080

# Health check via sqlplus
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=10 \
  CMD $ORACLE_BASE/checkDBStatus.sh
