-- ============================================================================
-- APEX AI Layer - Sequences
-- Version: 1.0
-- Schema: APEX_AI
-- Note: Tables use GENERATED ALWAYS AS IDENTITY, so no explicit sequences
--       are needed for PKs. This file creates sequences for external use
--       (e.g., batch operations, custom ID generation).
-- ============================================================================

PROMPT >> Creating APEX_AI sequences...

-- Sequence for batch interaction logging (used in bulk operations)
CREATE SEQUENCE apex_ai_interaction_seq
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- Sequence for artifact versioning
CREATE SEQUENCE apex_ai_artifact_seq
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

-- Sequence for template versioning
CREATE SEQUENCE apex_ai_template_seq
  START WITH 1
  INCREMENT BY 1
  NOCACHE
  NOCYCLE;

PROMPT >> Sequences created successfully!
