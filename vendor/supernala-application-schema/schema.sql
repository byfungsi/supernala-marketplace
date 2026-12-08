CREATE TABLE "account" (
  "id" TEXT PRIMARY KEY NOT NULL,
  "accountId" TEXT NOT NULL,
  "providerId" TEXT NOT NULL,
  "userId" TEXT NOT NULL REFERENCES "user"("id") ON DELETE CASCADE,
  "accessToken" TEXT,
  "refreshToken" TEXT,
  "idToken" TEXT,
  "accessTokenExpiresAt" INTEGER,
  "refreshTokenExpiresAt" INTEGER,
  "scope" TEXT,
  "password" TEXT,
  "createdAt" INTEGER NOT NULL,
  "updatedAt" INTEGER NOT NULL
);

CREATE TABLE account_study_queue (
  connection_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  queued_at INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE active_inference_runtime_policy (
  singleton INTEGER PRIMARY KEY NOT NULL CHECK (singleton = 1),
  policy_revision TEXT NOT NULL REFERENCES inference_runtime_policy_publications(policy_revision),
  activated_at INTEGER NOT NULL
);

CREATE TABLE agent_action_receipt_outbox (
  receipt_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  conversation_id TEXT NOT NULL,
  receipt_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  delivered_at INTEGER
, source_revision INTEGER NOT NULL DEFAULT 1
CHECK (source_revision >= 1)) WITHOUT ROWID;

CREATE TABLE agent_agent_direct_conversations (
  conversation_id TEXT PRIMARY KEY NOT NULL REFERENCES conversation_projections(conversation_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  first_agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  second_agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'retired')),
  CHECK (first_agent_id < second_agent_id)
) WITHOUT ROWID;

CREATE TABLE agent_backend_choices (
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  user_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  backend_json TEXT NOT NULL CHECK (json_valid(backend_json)),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (agent_id, user_id)
) WITHOUT ROWID;

CREATE TABLE agent_backends (
  agent_id TEXT PRIMARY KEY NOT NULL REFERENCES agent_profiles(agent_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  backend_json TEXT NOT NULL CHECK (json_valid(backend_json)),
  set_by_user_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE agent_bot_creation_operations (
  operation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  caller_agent_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  created_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE agent_browser_screenshot_grants (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  work_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  execution_id TEXT NOT NULL,
  generation INTEGER NOT NULL CHECK (generation >= 1),
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  upload_operation_id TEXT NOT NULL,
  file_id TEXT NOT NULL REFERENCES workspace_files(file_id),
  grant_id TEXT NOT NULL REFERENCES workspace_file_grants(grant_id),
  grant_version INTEGER NOT NULL CHECK (grant_version = 1),
  PRIMARY KEY (workspace_id, grant_id)
);

CREATE TABLE agent_carousel_export_grants (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  work_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  carousel_id TEXT NOT NULL REFERENCES carousels(carousel_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  file_id TEXT NOT NULL,
  grant_id TEXT NOT NULL,
  grant_version INTEGER NOT NULL CHECK (grant_version = 1),
  started_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, grant_id)
);

CREATE TABLE agent_chat_design_exports (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  design_id TEXT NOT NULL,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  file_id TEXT NOT NULL,
  grant_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, agent_id, conversation_id, invocation_id, file_id)
);

CREATE TABLE agent_conversation_file_reads (
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  first_read_at INTEGER NOT NULL,
  PRIMARY KEY (agent_id, conversation_id, file_id)
) WITHOUT ROWID;

CREATE TABLE agent_document_export_grants (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  work_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  execution_id TEXT NOT NULL,
  generation INTEGER NOT NULL CHECK (generation >= 1),
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  upload_operation_id TEXT NOT NULL,
  file_id TEXT NOT NULL REFERENCES workspace_files(file_id),
  grant_id TEXT NOT NULL REFERENCES workspace_file_grants(grant_id),
  grant_version INTEGER NOT NULL CHECK (grant_version = 1),
  PRIMARY KEY (workspace_id, grant_id)
);

CREATE TABLE agent_image_generation_grants (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  work_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  execution_id TEXT NOT NULL,
  generation INTEGER NOT NULL CHECK (generation >= 1),
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  operation_id TEXT NOT NULL REFERENCES image_generation_operations(operation_id),
  file_id TEXT NOT NULL REFERENCES workspace_files(file_id),
  grant_id TEXT NOT NULL REFERENCES workspace_file_grants(grant_id),
  grant_version INTEGER NOT NULL CHECK (grant_version = 1),
  PRIMARY KEY (workspace_id, grant_id)
);

CREATE TABLE agent_pinned_resources (
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  resource_kind TEXT NOT NULL,
  resource_id TEXT NOT NULL,
  position INTEGER NOT NULL CHECK (position >= 0),
  pinned_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, agent_id, resource_kind, resource_id)
) WITHOUT ROWID;

CREATE TABLE agent_plugin_grants (
  grant_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  catalog_snapshot_id TEXT NOT NULL REFERENCES plugin_catalog_snapshots(catalog_snapshot_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  client_operation_id TEXT NOT NULL,
  granted_at INTEGER NOT NULL,
  revoked_at INTEGER,
  updated_at INTEGER NOT NULL,
  UNIQUE (agent_id, connection_id),
  UNIQUE (workspace_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE agent_profiles (
  agent_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  version INTEGER NOT NULL CHECK (version >= 1),
  name TEXT NOT NULL,
  label TEXT,
  description TEXT NOT NULL,
  avatar TEXT,
  status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE agent_question_agent_message_watermarks (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  conversation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  message_sequence INTEGER NOT NULL CHECK (message_sequence >= 1),
  message_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, conversation_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE agent_question_owner_message_watermarks (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  conversation_id TEXT NOT NULL,
  message_sequence INTEGER NOT NULL CHECK (message_sequence >= 1),
  message_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, conversation_id)
) WITHOUT ROWID;

CREATE TABLE agent_question_turn_recoveries (
  question_id TEXT PRIMARY KEY NOT NULL REFERENCES agent_questions(question_id),
  status TEXT NOT NULL CHECK (status IN ('pending', 'completed', 'blocked')),
  attempts INTEGER NOT NULL CHECK (attempts >= 0),
  next_attempt_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE "agent_questions" (
  question_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  conversation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  client_operation_id TEXT NOT NULL,
  prompt TEXT NOT NULL,
  options_json TEXT NOT NULL,
  allow_custom_answer INTEGER NOT NULL CHECK (allow_custom_answer IN (0, 1)),
  purpose TEXT NOT NULL CHECK (purpose IN ('clarification', 'bot-onboarding')),
  status TEXT NOT NULL CHECK (status IN ('pending', 'answered', 'superseded', 'dismissed')),
  answer_tag TEXT CHECK (answer_tag IN ('Option', 'Custom')),
  answer_value TEXT,
  created_at INTEGER NOT NULL,
  answered_at INTEGER,
  thread_id TEXT,
  invoking_turn_id TEXT,
  tool_call_id TEXT,
  superseded_by_message_id TEXT,
  superseded_at INTEGER, admission_owner_message_sequence INTEGER NOT NULL DEFAULT 0
CHECK (admission_owner_message_sequence >= 0), agent_work_id TEXT, form_definition_json TEXT
  CHECK (form_definition_json IS NULL OR (json_valid(form_definition_json) AND length(CAST(form_definition_json AS BLOB)) <= 65536)), form_answer_json TEXT
  CHECK (form_answer_json IS NULL OR (json_valid(form_answer_json) AND length(CAST(form_answer_json AS BLOB)) <= 65536)), detail_answer_deadline_at INTEGER, closed_reason TEXT CHECK (
  closed_reason IS NULL OR closed_reason IN (
    'message',
    'turn-ended',
    'owner-stopped',
    'authorization-changed',
    'context-changed',
    'conversation-deleted',
    'work-ended'
  )
), answered_by_user_id TEXT,
  UNIQUE (owner_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE "agent_resource_assignments" (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  resource_kind TEXT NOT NULL
    CHECK (resource_kind IN (
      'tracker', 'database', 'site', 'form', 'design', 'portal', 'document', 'dashboard'
    )),
  resource_id TEXT NOT NULL,
  label TEXT NOT NULL,
  assigned_at INTEGER NOT NULL,
  removed_at INTEGER,
  PRIMARY KEY (workspace_id, agent_id, resource_kind, resource_id),
  FOREIGN KEY (workspace_id, agent_id) REFERENCES workspace_agents(workspace_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE agent_skill_assignments (
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  skill_id TEXT NOT NULL,
  assigned_at INTEGER NOT NULL,
  removed_at INTEGER,
  PRIMARY KEY (workspace_id, agent_id, skill_id),
  FOREIGN KEY (workspace_id, agent_id) REFERENCES workspace_agents(workspace_id, agent_id),
  FOREIGN KEY (workspace_id, skill_id) REFERENCES workspace_skills(workspace_id, skill_id)
) WITHOUT ROWID;

CREATE TABLE agent_turn_incident_recovery_requests (
  conversation_id TEXT PRIMARY KEY,
  owner_id TEXT NOT NULL,
  cutoff_at INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'completed')),
  updated_at INTEGER NOT NULL
);

CREATE TABLE agent_user_setting_operations (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  operation_id TEXT NOT NULL,
  input_json TEXT NOT NULL,
  occurred_at INTEGER NOT NULL,
  changed INTEGER NOT NULL CHECK (changed IN (0, 1)),
  applied INTEGER NOT NULL CHECK (applied IN (0, 1)),
  PRIMARY KEY (owner_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE agent_web_fetch_operations (
  client_operation_id TEXT PRIMARY KEY,
  owner_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL CHECK (request_fingerprint GLOB 'sha256:*'),
  status TEXT NOT NULL CHECK (status IN ('dispatched', 'completed')),
  result_json TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  FOREIGN KEY (workspace_id, agent_id)
    REFERENCES workspace_agents(workspace_id, agent_id),
  CHECK (
    (status = 'dispatched' AND result_json IS NULL)
    OR (status = 'completed' AND result_json IS NOT NULL)
  )
);

CREATE TABLE application_user_event_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  payload_kind TEXT NOT NULL CHECK (
    payload_kind IN (
      'agent-profiles',
      'memories',
      'workspace-membership',
      'account-preferences'
    )
  )
);

CREATE TABLE artifact_creation_operations (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL,
  request_identity TEXT NOT NULL,
  revision_id TEXT NOT NULL REFERENCES artifact_revisions(revision_id),
  PRIMARY KEY (workspace_id, operation_id),
  FOREIGN KEY (revision_id, workspace_id) REFERENCES artifact_revisions(revision_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE artifact_prepared_legacy_sweeps (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  swept_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE artifact_prepared_object_files (
  object_key TEXT NOT NULL,
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (object_key, file_id)
) WITHOUT ROWID;

CREATE TABLE artifact_references (
  reference_id TEXT PRIMARY KEY NOT NULL,
  artifact_id TEXT NOT NULL,
  revision_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  grant_id TEXT NOT NULL,
  display_name TEXT NOT NULL CHECK (length(display_name) BETWEEN 1 AND 255),
  media_type TEXT NOT NULL,
  byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 1 AND 100000000),
  status TEXT NOT NULL CHECK (status IN ('prepared', 'committed', 'failed')),
  message_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  committed_at INTEGER,
  FOREIGN KEY (artifact_id, workspace_id) REFERENCES artifacts(artifact_id, workspace_id),
  FOREIGN KEY (revision_id, artifact_id, file_id)
    REFERENCES artifact_revisions(revision_id, artifact_id, primary_file_id),
  FOREIGN KEY (workspace_id, conversation_id)
    REFERENCES workspace_conversations(workspace_id, conversation_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (grant_id) REFERENCES workspace_file_grants(grant_id),
  CHECK (
    (status = 'prepared' AND message_id IS NULL AND committed_at IS NULL)
    OR (status = 'committed' AND message_id IS NOT NULL AND committed_at IS NOT NULL)
    OR (status = 'failed' AND message_id IS NULL AND committed_at IS NULL)
  )
) WITHOUT ROWID;

CREATE TABLE artifact_representation_preparations (
  representation_key TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  status TEXT NOT NULL CHECK (status IN ('pending', 'ready', 'failed')),
  lease_token TEXT NOT NULL,
  lease_until INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE artifact_revision_images (
  revision_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  asset_name TEXT NOT NULL CHECK (length(asset_name) BETWEEN 1 AND 48
    AND substr(asset_name, 1, 1) GLOB '[a-z]' AND asset_name NOT GLOB '*[^a-z0-9-]*'),
  file_id TEXT NOT NULL,
  PRIMARY KEY (revision_id, asset_name),
  FOREIGN KEY (revision_id, workspace_id) REFERENCES artifact_revisions(revision_id, workspace_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE "artifact_revisions" (
  revision_id TEXT PRIMARY KEY NOT NULL,
  artifact_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  revision_number INTEGER NOT NULL CHECK (revision_number >= 1),
  presentation_type TEXT NOT NULL CHECK (
    presentation_type IN ('document', 'spreadsheet', 'presentation', 'image', 'file')
  ),
  publication_source TEXT NOT NULL CHECK (
    publication_source IN ('agent-authored', 'existing-file', 'computer-export')
  ),
  primary_file_id TEXT NOT NULL,
  publisher_kind TEXT NOT NULL CHECK (publisher_kind IN ('owner', 'agent')),
  publisher_user_id TEXT,
  publisher_agent_id TEXT,
  publisher_profile_version INTEGER CHECK (publisher_profile_version >= 1),
  published_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  UNIQUE (artifact_id, revision_number),
  UNIQUE (revision_id, artifact_id),
  UNIQUE (revision_id, artifact_id, primary_file_id),
  UNIQUE (revision_id, workspace_id),
  FOREIGN KEY (artifact_id, workspace_id) REFERENCES artifacts(artifact_id, workspace_id),
  FOREIGN KEY (primary_file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  CHECK (
    (publisher_kind = 'owner' AND publisher_user_id IS NOT NULL
      AND publisher_agent_id IS NULL AND publisher_profile_version IS NULL)
    OR
    (publisher_kind = 'agent' AND publisher_user_id IS NULL
      AND publisher_agent_id IS NOT NULL AND publisher_profile_version IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE artifacts (
  artifact_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'inactive')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (artifact_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE billing_checkout_product_events (
  operation_id TEXT PRIMARY KEY,
  checkout_id TEXT NOT NULL UNIQUE,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  created_at INTEGER NOT NULL
);

CREATE TABLE bot_area_understandings (
  agent_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  memory_id TEXT NOT NULL,
  memory_version INTEGER NOT NULL CHECK (memory_version >= 1),
  understanding_json TEXT NOT NULL CHECK (json_valid(understanding_json)),
  input_fingerprint TEXT NOT NULL,
  learned_at INTEGER NOT NULL,
  suggestions_reviewed_at INTEGER
) WITHOUT ROWID;

CREATE TABLE "bot_chat_operations" (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  client_operation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT UNIQUE,
  status TEXT NOT NULL CHECK (
    status IN ('reserved', 'awaiting-focus', 'completing', 'completed', 'dismissed', 'failed')
  ),
  failure_reason TEXT CHECK (failure_reason IN ('turn-failed', 'question-unavailable')),
  answer_tag TEXT CHECK (answer_tag IN ('Preset', 'Custom')),
  answer_value TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  requested_name TEXT, onboarding_turn_id TEXT, answer_profile_version INTEGER, applied_profile_version INTEGER,
  PRIMARY KEY (owner_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE bot_connector_access_people (
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  scope TEXT NOT NULL,
  external_user_id TEXT NOT NULL,
  display_name TEXT NOT NULL,
  added_at INTEGER NOT NULL,
  PRIMARY KEY (connector_id, scope, external_user_id)
) WITHOUT ROWID;

CREATE TABLE bot_connector_chats (
  chat_id TEXT PRIMARY KEY NOT NULL,
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  external_chat_id TEXT NOT NULL,
  external_thread_id TEXT NOT NULL DEFAULT '',
  kind TEXT NOT NULL CHECK (kind IN ('dm', 'group', 'channel')),
  title TEXT NOT NULL,
  conversation_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('pending', 'bound', 'removed', 'unbound')),
  last_activity_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
, access TEXT NOT NULL DEFAULT 'owner'
  CHECK (access IN ('owner', 'picked', 'everyone')), guest_shared_memory INTEGER NOT NULL DEFAULT 1
  CHECK (guest_shared_memory IN (0, 1)), guest_external_user_id TEXT, instructions TEXT NOT NULL DEFAULT ''
  CHECK (length(instructions) <= 2000), instructions_version INTEGER NOT NULL DEFAULT 0
  CHECK (instructions_version >= 0), inherit_app INTEGER NOT NULL DEFAULT 1
  CHECK (inherit_app IN (0, 1))) WITHOUT ROWID;

CREATE TABLE bot_connector_guest_digests (
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  local_date TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('writing', 'posted', 'skipped', 'failed')),
  covered_from INTEGER NOT NULL,
  covered_until INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, agent_id, local_date)
) WITHOUT ROWID;

CREATE TABLE bot_connector_guest_sessions (
  session_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  connector_id TEXT NOT NULL,
  scope TEXT NOT NULL,
  external_user_id TEXT NOT NULL,
  guest_name TEXT NOT NULL,
  chat_title TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  machine_id TEXT NOT NULL,
  grant_key TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  handed_to_owner_at INTEGER
) WITHOUT ROWID;

CREATE TABLE bot_connector_guest_turns (
  turn_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  connector_id TEXT NOT NULL,
  platform TEXT NOT NULL CHECK (platform IN ('telegram', 'slack')),
  conversation_id TEXT NOT NULL,
  -- The Bridged chat's title ("#support"), or the Guest DM Group's.
  chat_title TEXT NOT NULL,
  guest_external_user_id TEXT NOT NULL,
  -- The Guest's message that started the turn, at most 500 characters.
  question TEXT NOT NULL,
  needs_owner TEXT CHECK (needs_owner IN ('defer', 'unanswered')),
  -- The Bot's reply that set `needs_owner`, at most 500 characters; NULL otherwise.
  reply TEXT,
  created_at INTEGER NOT NULL
);

CREATE TABLE bot_connector_inbound (
  dedup_key TEXT PRIMARY KEY NOT NULL,
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  payload_json TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN ('received', 'leased', 'dispatched', 'ignored', 'failed')),
  reason TEXT,
  attempts INTEGER NOT NULL DEFAULT 0,
  lease_until INTEGER,
  received_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE bot_connector_instruction_versions (
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  layer TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version >= 1),
  text TEXT NOT NULL CHECK (length(text) <= 2000),
  saved_by TEXT NOT NULL CHECK (saved_by IN ('owner', 'bot')),
  saved_at INTEGER NOT NULL,
  PRIMARY KEY (connector_id, layer, version)
) WITHOUT ROWID;

CREATE TABLE bot_connector_link_codes (
  code_digest TEXT PRIMARY KEY NOT NULL,
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  status TEXT NOT NULL CHECK (status IN ('issued', 'consumed', 'superseded')),
  expires_at INTEGER NOT NULL,
  consumed_by TEXT,
  consumed_at INTEGER,
  created_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE bot_connector_machine_approvals (
  approval_id TEXT PRIMARY KEY NOT NULL,
  -- The asking tool call, so a retried call never asks twice.
  request_key TEXT NOT NULL UNIQUE,
  workspace_id TEXT NOT NULL,
  owner_user_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  connector_id TEXT NOT NULL,
  platform TEXT NOT NULL CHECK (platform IN ('telegram', 'slack')),
  scope TEXT NOT NULL,
  external_user_id TEXT NOT NULL,
  guest_name TEXT NOT NULL,
  chat_title TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  machine_id TEXT NOT NULL,
  machine_name TEXT NOT NULL,
  action TEXT NOT NULL CHECK (action IN ('start', 'prompt')),
  mode TEXT NOT NULL CHECK (mode IN ('read-only', 'full-access')),
  project_name TEXT,
  session_id TEXT,
  request_text TEXT NOT NULL,
  request_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'declined', 'stale', 'expired')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  decided_at INTEGER,
  result_session_id TEXT
) WITHOUT ROWID;

CREATE TABLE bot_connector_machine_cards (
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  scope TEXT NOT NULL,
  machine_id TEXT NOT NULL,
  added_at INTEGER NOT NULL,
  PRIMARY KEY (connector_id, scope, machine_id)
) WITHOUT ROWID;

CREATE TABLE bot_connector_machine_grants (
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  scope TEXT NOT NULL,
  person TEXT NOT NULL,
  -- The person's name as the chat app showed it when the Owner gave them a row ('' for everyone).
  display_name TEXT NOT NULL DEFAULT '',
  machine_key TEXT NOT NULL,
  level TEXT NOT NULL CHECK (level IN ('off', 'ask', 'read-only', 'full')),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (connector_id, scope, person, machine_key)
) WITHOUT ROWID;

CREATE TABLE bot_connector_machine_reviewed (
  agent_id TEXT NOT NULL,
  machine_id TEXT NOT NULL,
  reviewed_at INTEGER NOT NULL,
  PRIMARY KEY (agent_id, machine_id)
) WITHOUT ROWID;

CREATE TABLE bot_connector_notices (
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  external_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  period TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (connector_id, external_id, kind, period)
) WITHOUT ROWID;

CREATE TABLE bot_connector_routes (
  conversation_id TEXT PRIMARY KEY NOT NULL,
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE bot_connector_seen (
  connector_id TEXT NOT NULL REFERENCES bot_connectors(connector_id),
  -- The chat's chat_id, or 'dm' for the Connector's DMs.
  scope TEXT NOT NULL,
  external_user_id TEXT NOT NULL,
  display_name TEXT NOT NULL,
  last_seen_at INTEGER NOT NULL,
  PRIMARY KEY (connector_id, scope, external_user_id)
) WITHOUT ROWID;

CREATE TABLE bot_connectors (
  connector_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES "user"("id"),
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  platform TEXT NOT NULL CHECK (platform IN ('telegram', 'slack')),
  external_bot_id TEXT NOT NULL,
  external_bot_username TEXT NOT NULL,
  external_bot_name TEXT NOT NULL,
  credential_json TEXT,
  webhook_secret_digest TEXT,
  status TEXT NOT NULL CHECK (status IN ('linking', 'active', 'paused', 'attention', 'disconnected')),
  attention_reason TEXT CHECK (attention_reason IS NULL OR attention_reason IN ('token-revoked', 'moved')),
  owner_platform_user_id TEXT,
  owner_platform_username TEXT,
  peer_bots INTEGER NOT NULL DEFAULT 0 CHECK (peer_bots IN (0, 1)),
  private_memory INTEGER NOT NULL DEFAULT 1 CHECK (private_memory IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
, signing_secret_json TEXT, external_team_id TEXT, external_app_id TEXT, proactive INTEGER NOT NULL DEFAULT 1, dm_access TEXT NOT NULL DEFAULT 'owner'
  CHECK (dm_access IN ('owner', 'picked', 'everyone')), dm_guest_shared_memory INTEGER NOT NULL DEFAULT 1
  CHECK (dm_guest_shared_memory IN (0, 1)), dm_instructions TEXT NOT NULL DEFAULT ''
  CHECK (length(dm_instructions) <= 2000), dm_instructions_version INTEGER NOT NULL DEFAULT 0
  CHECK (dm_instructions_version >= 0), app_instructions TEXT NOT NULL DEFAULT ''
  CHECK (length(app_instructions) <= 2000), app_instructions_version INTEGER NOT NULL DEFAULT 0
  CHECK (app_instructions_version >= 0), telegram_updates_version INTEGER NOT NULL DEFAULT 1) WITHOUT ROWID;

CREATE TABLE bot_template_drafts (
  draft_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_id TEXT NOT NULL,
  client_operation_id TEXT NOT NULL,
  source_kind TEXT NOT NULL CHECK (source_kind IN ('bot', 'scratch')),
  source_agent_id TEXT,
  creator_kind TEXT NOT NULL CHECK (creator_kind IN ('owner', 'agent')),
  creator_agent_id TEXT,
  creator_conversation_id TEXT,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  status TEXT NOT NULL
    CHECK (status IN ('editing', 'confirmed', 'saved', 'superseded', 'discarded')),
  state_json TEXT NOT NULL CHECK (json_valid(state_json)),
  confirmed_revision INTEGER,
  template_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK ((source_kind = 'bot') = (source_agent_id IS NOT NULL)),
  CHECK ((creator_kind = 'agent') = (creator_agent_id IS NOT NULL AND creator_conversation_id IS NOT NULL)),
  CHECK ((status = 'confirmed') <= (confirmed_revision IS NOT NULL)),
  CHECK ((status = 'saved') = (template_id IS NOT NULL)),
  UNIQUE (workspace_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE browser_routine_runs (
  run_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  routine_id TEXT NOT NULL REFERENCES browser_routines(routine_id),
  version INTEGER NOT NULL,
  agent_id TEXT NOT NULL,
  trigger_kind TEXT NOT NULL CHECK (trigger_kind IN ('owner', 'agent', 'schedule', 'service')),
  trigger_json TEXT NOT NULL,
  dry_run INTEGER NOT NULL CHECK (dry_run IN (0, 1)),
  -- Groups the runs of one list run; NULL for a single run.
  batch_id TEXT,
  batch_index INTEGER,
  status TEXT NOT NULL CHECK (status IN ('queued', 'running', 'paused', 'succeeded', 'failed', 'stopped')),
  stop_reason TEXT,
  current_step INTEGER NOT NULL DEFAULT 0 CHECK (current_step >= 0),
  step_count INTEGER NOT NULL CHECK (step_count >= 1),
  output_json TEXT,
  error_json TEXT,
  started_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  finished_at INTEGER
) WITHOUT ROWID;

CREATE TABLE browser_routine_schedules (
  schedule_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  routine_id TEXT NOT NULL REFERENCES browser_routines(routine_id),
  -- A canary schedule always runs as a dry run, so a site change shows up before a real run fails.
  kind TEXT NOT NULL CHECK (kind IN ('run', 'canary')),
  every_minutes INTEGER NOT NULL CHECK (every_minutes BETWEEN 15 AND 43200),
  input_json TEXT NOT NULL,
  next_run_at INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'paused', 'archived')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE browser_routine_versions (
  routine_id TEXT NOT NULL REFERENCES browser_routines(routine_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  definition_json TEXT NOT NULL CHECK (length(definition_json) <= 200000),
  -- What made this version: an edit, or a repair a run proposed.
  source TEXT NOT NULL CHECK (source IN ('owner', 'agent', 'repair')),
  source_agent_id TEXT,
  source_run_id TEXT,
  note TEXT CHECK (note IS NULL OR length(note) <= 500),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (routine_id, version)
) WITHOUT ROWID;

CREATE TABLE browser_routines (
  routine_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 120),
  description TEXT NOT NULL CHECK (length(description) <= 500),
  domain_match TEXT CHECK (domain_match IS NULL OR length(domain_match) <= 300),
  current_version INTEGER NOT NULL CHECK (current_version >= 1),
  -- The version the Owner allowed to run unattended (schedules, Services, lists); NULL means none.
  unattended_version INTEGER,
  created_by_kind TEXT NOT NULL CHECK (created_by_kind IN ('owner', 'agent')),
  created_by_agent_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK ((created_by_kind = 'agent') = (created_by_agent_id IS NOT NULL))
) WITHOUT ROWID;

CREATE TABLE "browser_secret_inputs" (
  input_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  created_by_user_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  question_id TEXT NOT NULL,
  environment_name TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('username', 'password', 'otp', 'api-key', 'text')),
  browser_origin TEXT,
  reusable INTEGER NOT NULL DEFAULT 0 CHECK (reusable IN (0, 1)),
  encrypted_value_json TEXT CHECK (encrypted_value_json IS NULL OR json_valid(encrypted_value_json)),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL CHECK (expires_at > created_at),
  consumed_at INTEGER,
  last_used_at INTEGER,
  CHECK (reusable = 1 OR browser_origin IS NOT NULL),
  CHECK (reusable = 0 OR kind <> 'otp'),
  CHECK (reusable = 0 OR consumed_at IS NULL),
  UNIQUE (question_id, environment_name),
  FOREIGN KEY (workspace_id, created_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE calendar_authorization_attempts (
  state_digest TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  provider TEXT NOT NULL CHECK (provider IN ('google')),
  workspace_id TEXT NOT NULL,
  code_verifier_envelope TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL
, actor_user_id TEXT) WITHOUT ROWID;

CREATE TABLE calendar_event_links (
  integration_id TEXT NOT NULL REFERENCES calendar_integrations("integration_id"),
  event_id TEXT NOT NULL REFERENCES calendar_events("event_id"),
  external_event_id TEXT NOT NULL,
  origin TEXT NOT NULL CHECK (origin IN ('supernala', 'provider')),
  mirrored_version INTEGER NOT NULL CHECK (mirrored_version >= 1),
  external_revision TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, mirrored_attendees TEXT,
  PRIMARY KEY (integration_id, event_id)
) WITHOUT ROWID;

CREATE TABLE calendar_event_user_event_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL
);

CREATE TABLE "calendar_events" (
  event_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  client_operation_id TEXT NOT NULL,
  last_operation_id TEXT NOT NULL,
  conversation_id TEXT,
  creator_kind TEXT NOT NULL CHECK (creator_kind IN ('owner', 'agent', 'service')),
  creator_agent_id TEXT,
  creator_profile_version INTEGER,
  creator_service_id TEXT,
  title TEXT NOT NULL,
  details TEXT,
  location TEXT,
  starts_at INTEGER NOT NULL,
  ends_at INTEGER NOT NULL CHECK (ends_at >= starts_at),
  all_day INTEGER NOT NULL CHECK (all_day IN (0, 1)),
  time_zone TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version >= 1),
  status TEXT NOT NULL CHECK (status IN ('confirmed', 'cancelled')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  alert_minutes_before INTEGER,
  recurrence_rule TEXT,
  series_event_id TEXT REFERENCES "calendar_events"(event_id),
  original_starts_at INTEGER
, attendees TEXT, conference_kind TEXT
  CHECK (conference_kind IS NULL OR conference_kind = 'google-meet'), conference_join_url TEXT, organizer TEXT) WITHOUT ROWID;

CREATE TABLE calendar_integrations (
  integration_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  provider TEXT NOT NULL CHECK (provider IN ('google')),
  status TEXT NOT NULL CHECK (status IN ('connected', 'paused', 'expired')),
  account_label TEXT,
  external_calendar_id TEXT NOT NULL,
  -- Version-one AES-GCM envelope holding the provider refresh token, or NULL once the
  -- authorization has been forgotten.
  credential_envelope TEXT,
  -- Incremented whenever a new authorization replaces an earlier one, so an envelope
  -- encrypted for a superseded authorization can never be decrypted as the current one.
  credential_lineage INTEGER NOT NULL DEFAULT 1 CHECK (credential_lineage >= 1),
  -- Opaque provider position of the last completed read; NULL asks for a full read.
  sync_token TEXT,
  synced_at INTEGER,
  sync_failure_reason TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
, external_account_id TEXT, default_for_new_events INTEGER NOT NULL DEFAULT 0
  CHECK (default_for_new_events IN (0, 1)), connected_by_user_id TEXT) WITHOUT ROWID;

CREATE TABLE carousel_export_files (
  file_id TEXT PRIMARY KEY NOT NULL,
  carousel_id TEXT NOT NULL REFERENCES carousels (carousel_id),
  revision INTEGER NOT NULL CHECK (revision >= 1)
);

CREATE TABLE "carousel_exports" (
  carousel_id TEXT NOT NULL REFERENCES carousels (carousel_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  format TEXT NOT NULL CHECK (format IN ('pdf', 'png', 'pptx', 'gif')),
  -- 0 is every slide; otherwise the 1-based slide number.
  slide INTEGER NOT NULL CHECK (slide >= 0),
  renderer_version TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN ('rendering', 'completed', 'failed')),
  file_ids_json TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (carousel_id, revision, format, slide, renderer_version)
);

CREATE TABLE carousel_revisions (
  carousel_id TEXT NOT NULL REFERENCES carousels(carousel_id),
  revision INTEGER NOT NULL,
  deck_json TEXT NOT NULL,
  author_agent_id TEXT,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (carousel_id, revision)
);

CREATE TABLE carousels (
  carousel_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  title TEXT NOT NULL,
  creator_agent_id TEXT,
  conversation_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
, kind TEXT NOT NULL DEFAULT 'carousel'
  CHECK (kind IN ('carousel', 'slides', 'poster')), workspace_id TEXT REFERENCES workspaces (workspace_id), open_edit_session TEXT);

CREATE TABLE ceramic_search_attempts (
  operation_id TEXT PRIMARY KEY,
  request_fingerprint TEXT NOT NULL,
  admission_json TEXT NOT NULL,
  budget_key TEXT NOT NULL REFERENCES ceramic_search_risk_budgets(budget_key),
  maximum_usd INTEGER NOT NULL CHECK (maximum_usd > 0),
  state TEXT NOT NULL CHECK (state IN ('reserved','dispatched','completed','released')),
  completion_json TEXT,
  updated_at INTEGER NOT NULL
);

CREATE TABLE ceramic_search_risk_budgets (
  budget_key TEXT PRIMARY KEY,
  maximum_usd INTEGER NOT NULL CHECK (maximum_usd > 0),
  booked_usd INTEGER NOT NULL DEFAULT 0 CHECK (booked_usd >= 0 AND booked_usd <= maximum_usd)
);

CREATE TABLE conversation_agent_projections (
  conversation_id TEXT NOT NULL REFERENCES conversation_projections(conversation_id),
  agent_id TEXT NOT NULL,
  membership_epoch INTEGER NOT NULL CHECK (membership_epoch >= 1),
  joined_at INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'removed')),
  PRIMARY KEY (conversation_id, agent_id, membership_epoch)
) WITHOUT ROWID;

CREATE TABLE conversation_list_message_projections (
  conversation_id TEXT PRIMARY KEY NOT NULL,
  sequence INTEGER NOT NULL CHECK (sequence >= 1),
  message_json TEXT NOT NULL,
  is_canonical INTEGER NOT NULL CHECK (is_canonical IN (0, 1)),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE conversation_message_access_exclusions (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  message_id TEXT NOT NULL,
  invalidated_at INTEGER NOT NULL,
  reason TEXT NOT NULL CHECK (reason IN ('memory-corrected', 'memory-retracted')),
  PRIMARY KEY (owner_id, message_id)
) WITHOUT ROWID;

CREATE VIRTUAL TABLE conversation_message_search_fts USING fts5(
  message_id UNINDEXED,
  conversation_id UNINDEXED,
  owner_id UNINDEXED,
  sequence UNINDEXED,
  content,
  tokenize = 'unicode61 remove_diacritics 2'
);

CREATE TABLE conversation_message_search_records (
  message_id TEXT PRIMARY KEY NOT NULL,
  conversation_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  sequence INTEGER NOT NULL CHECK (sequence >= 1),
  author_kind TEXT NOT NULL CHECK (author_kind IN ('owner', 'agent', 'system')),
  author_id TEXT,
  author_profile_version INTEGER,
  content TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  UNIQUE (conversation_id, sequence)
) WITHOUT ROWID;

CREATE TABLE conversation_message_search_state (
  conversation_id TEXT PRIMARY KEY NOT NULL,
  indexed_through_sequence INTEGER NOT NULL CHECK (indexed_through_sequence >= 0),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE conversation_projections (
  conversation_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  client_operation_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('direct', 'group')),
  title TEXT NOT NULL,
  purpose TEXT,
  status TEXT NOT NULL CHECK (status IN ('provisioning', 'active', 'soft-deleted')),
  version INTEGER NOT NULL CHECK (version >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, label TEXT CHECK (label IS NULL OR length(label) BETWEEN 1 AND 40),
  UNIQUE (owner_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE conversation_read_states (
  owner_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  read_through_sequence INTEGER NOT NULL CHECK (read_through_sequence >= 0),
  read_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, conversation_id),
  FOREIGN KEY (conversation_id) REFERENCES conversation_projections(conversation_id)
) WITHOUT ROWID;

CREATE TABLE currency_rate_cache (
  currency_pair TEXT PRIMARY KEY CHECK (currency_pair = 'USD/IDR'),
  quote_json TEXT,
  next_attempt_at INTEGER NOT NULL DEFAULT 0,
  failure_attempts INTEGER NOT NULL DEFAULT 0 CHECK (failure_attempts BETWEEN 0 AND 8),
  lease_until INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE dashboard_app_snapshots (
  dashboard_id TEXT NOT NULL,
  connection_id TEXT NOT NULL,
  tool_id TEXT NOT NULL,
  arguments_digest TEXT NOT NULL,
  value_json TEXT NOT NULL,
  refreshed_at INTEGER NOT NULL,
  PRIMARY KEY (dashboard_id, connection_id, tool_id, arguments_digest)
);

CREATE TABLE dashboard_request_windows (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  scope TEXT NOT NULL,
  window_started_at INTEGER NOT NULL,
  request_count INTEGER NOT NULL CHECK (request_count >= 1),
  PRIMARY KEY (workspace_id, scope)
) WITHOUT ROWID;

CREATE TABLE dashboards (
  dashboard_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  slug TEXT NOT NULL,
  spec_json TEXT NOT NULL,
  creator_agent_id TEXT,
  conversation_id TEXT,
  version INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE database_indexed_properties (
  database_id TEXT NOT NULL REFERENCES workspace_databases(database_id),
  property TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('building', 'ready')),
  -- The last record ID the build pass filled; NULL before the first step.
  filled_through TEXT,
  requested_at INTEGER NOT NULL,
  ready_at INTEGER,
  PRIMARY KEY (database_id, property)
) WITHOUT ROWID;

CREATE TABLE database_operation_receipts (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL,
  database_id TEXT NOT NULL REFERENCES workspace_databases(database_id),
  fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL, portal_authority_fingerprint TEXT,
  PRIMARY KEY(workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE database_record_values (
  database_id TEXT NOT NULL,
  property TEXT NOT NULL,
  record_id TEXT NOT NULL,
  value,
  PRIMARY KEY (database_id, property, record_id)
) WITHOUT ROWID;

CREATE TABLE database_records (
  record_id TEXT PRIMARY KEY NOT NULL,
  database_id TEXT NOT NULL REFERENCES workspace_databases(database_id),
  record_json TEXT NOT NULL,
  archived_at INTEGER
);

CREATE TABLE database_schema_revisions (
  database_id TEXT NOT NULL REFERENCES workspace_databases(database_id),
  revision INTEGER NOT NULL,
  definition_json TEXT NOT NULL,
  PRIMARY KEY(database_id, revision)
) WITHOUT ROWID;

CREATE TABLE database_tracker_operation_receipts (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL,
  fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL, portal_authority_fingerprint TEXT,
  PRIMARY KEY(workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE database_tracker_ui_revisions (
  tracker_id TEXT NOT NULL REFERENCES database_trackers(tracker_id),
  revision INTEGER NOT NULL,
  ui_json TEXT NOT NULL,
  PRIMARY KEY (tracker_id, revision)
) WITHOUT ROWID;

CREATE TABLE database_trackers (
  tracker_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  database_id TEXT NOT NULL REFERENCES workspace_databases(database_id),
  slug TEXT NOT NULL,
  collection_alias TEXT NOT NULL,
  revision INTEGER NOT NULL,
  last_operation_id TEXT NOT NULL,
  creator_agent_id TEXT,
  conversation_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  archived_at INTEGER,
  UNIQUE (workspace_id, slug),
  UNIQUE (database_id)
);

CREATE TABLE dataset_rows (
  row_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  dataset TEXT NOT NULL,
  recorded_at INTEGER NOT NULL,
  values_json TEXT NOT NULL,
  client_operation_id TEXT NOT NULL,
  creator_agent_id TEXT,
  conversation_id TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'deleted')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE document_file_references (
  document_id TEXT NOT NULL REFERENCES workspace_documents(document_id),
  file_id TEXT NOT NULL,
  PRIMARY KEY (document_id, file_id)
) WITHOUT ROWID;

CREATE TABLE document_operation_receipts (
  workspace_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  document_id TEXT NOT NULL REFERENCES workspace_documents(document_id),
  fingerprint TEXT NOT NULL,
  version INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE dream_reports (
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  run_id TEXT NOT NULL,
  -- 'owner' or 'user:<userId>'.
  audience_key TEXT NOT NULL,
  audience_user_id TEXT,
  headline TEXT NOT NULL,
  lines_json TEXT NOT NULL,
  suggestion_count INTEGER NOT NULL CHECK (suggestion_count >= 0),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, agent_id, run_id, audience_key)
) WITHOUT ROWID;

CREATE TABLE dream_skill_changes (
  change_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  run_id TEXT NOT NULL,
  action TEXT NOT NULL CHECK (action IN ('create', 'update', 'refused', 'conflict')),
  skill_id TEXT,
  from_version INTEGER,
  to_version INTEGER,
  refusal_reason TEXT,
  signals_json TEXT NOT NULL CHECK (json_valid(signals_json) AND json_type(signals_json) = 'array'),
  other_agent_ids_json TEXT NOT NULL CHECK (
    json_valid(other_agent_ids_json) AND json_type(other_agent_ids_json) = 'array'
  ),
  created_at INTEGER NOT NULL,
  CHECK (action NOT IN ('create', 'update') OR (skill_id IS NOT NULL AND to_version IS NOT NULL)),
  CHECK (action <> 'refused' OR refusal_reason IS NOT NULL)
);

CREATE TABLE "dream_suggestions" (
  suggestion_id TEXT PRIMARY KEY,
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  fingerprint TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN (
    'move-reminder-time', 'add-reminder', 'cancel-reminder', 'add-interest', 'change-monitor',
    'teach-as-skill', 'create-watch', 'create-routine-watch'
  )),
  title TEXT NOT NULL,
  detail TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  audience_user_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'dismissed')),
  run_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  answered_at INTEGER,
  answered_by TEXT
);

CREATE TABLE form_operation_receipts (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL,
  form_id TEXT NOT NULL REFERENCES workspace_forms(form_id),
  fingerprint TEXT NOT NULL,
  form_json TEXT NOT NULL,
  portal_authority_fingerprint TEXT,
  PRIMARY KEY (workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE form_publication_revisions (
  form_id TEXT NOT NULL REFERENCES workspace_forms(form_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  definition_json TEXT NOT NULL,
  PRIMARY KEY (form_id, revision)
) WITHOUT ROWID;

CREATE TABLE form_submissions (
  form_id TEXT NOT NULL REFERENCES workspace_forms(form_id),
  operation_id TEXT NOT NULL,
  revision INTEGER NOT NULL,
  record_id TEXT NOT NULL UNIQUE REFERENCES database_records(record_id),
  fingerprint TEXT NOT NULL,
  receipt_json TEXT NOT NULL,
  submitted_at INTEGER NOT NULL,
  portal_authority_fingerprint TEXT, original_json TEXT
  CHECK (original_json IS NULL OR json_valid(original_json)),
  PRIMARY KEY (form_id, operation_id),
  FOREIGN KEY (form_id, revision) REFERENCES form_publication_revisions(form_id, revision)
) WITHOUT ROWID;

CREATE TABLE gateway_light_models (
  coding_agent TEXT NOT NULL CHECK (coding_agent IN ('claude-code', 'codex', 'opencode', 'pi')),
  rank INTEGER NOT NULL CHECK (rank BETWEEN 0 AND 1000),
  match TEXT NOT NULL CHECK (length(match) BETWEEN 1 AND 200),
  PRIMARY KEY (coding_agent, rank)
) WITHOUT ROWID;

CREATE TABLE gateway_usage_operations (
  operation_id TEXT PRIMARY KEY NOT NULL CHECK (length(operation_id) BETWEEN 1 AND 300),
  workspace_id TEXT NOT NULL,
  recorded_at INTEGER NOT NULL,
  purpose TEXT NOT NULL CHECK (purpose IN ('reply', 'light')),
  machine_id TEXT NOT NULL,
  provider_id TEXT NOT NULL,
  model TEXT,
  activity_kind TEXT,
  activity_id TEXT,
  agent_id TEXT,
  conversation_id TEXT,
  service_id TEXT,
  run_id TEXT,
  input_tokens INTEGER NOT NULL DEFAULT 0 CHECK (input_tokens >= 0),
  output_tokens INTEGER NOT NULL DEFAULT 0 CHECK (output_tokens >= 0),
  cache_read_tokens INTEGER NOT NULL DEFAULT 0 CHECK (cache_read_tokens >= 0),
  cache_write_tokens INTEGER NOT NULL DEFAULT 0 CHECK (cache_write_tokens >= 0)
) WITHOUT ROWID;

CREATE TABLE human_agent_direct_conversations (
  conversation_id TEXT PRIMARY KEY NOT NULL REFERENCES conversation_projections(conversation_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'retired'))
) WITHOUT ROWID;

CREATE TABLE image_generation_operations (
  operation_id TEXT PRIMARY KEY NOT NULL,
  -- The operation id digests these identifiers; they are kept readable for audit and support.
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  turn_id TEXT NOT NULL,
  tool_call_id TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN
    ('reserved', 'dispatching', 'settlement-pending', 'completed', 'failed', 'absorbed')),
  failure_reason TEXT,
  -- The generated original lives only as a Workspace File; the row keeps its receipt.
  result_json TEXT,
  provider_cost_usd TEXT,
  image_tokens TEXT,
  actual_charge TEXT,
  -- The FX quote the charge was rated with, retained so recovery settles the same valuation.
  fx_revision TEXT,
  execution_lease_expires_at INTEGER,
  admitted_at INTEGER NOT NULL,
  completed_at INTEGER,
  updated_at INTEGER NOT NULL, model TEXT, reuse_key TEXT,
  CHECK (state <> 'settlement-pending' OR (result_json IS NOT NULL AND actual_charge IS NOT NULL)),
  CHECK (state <> 'completed' OR result_json IS NOT NULL)
) WITHOUT ROWID;

CREATE TABLE inference_absorption_release_audit (
  operation_id TEXT PRIMARY KEY NOT NULL REFERENCES paid_work_operations(operation_id),
  reservation_id TEXT NOT NULL UNIQUE,
  generation_id TEXT NOT NULL UNIQUE,
  release_id TEXT NOT NULL UNIQUE,
  work_id TEXT NOT NULL,
  evidence_json TEXT NOT NULL CHECK (json_valid(evidence_json)),
  merchant_absorbed_microrupiah TEXT NOT NULL,
  intent_at INTEGER NOT NULL,
  receipt_json TEXT CHECK (receipt_json IS NULL OR json_valid(receipt_json)),
  receipt_at INTEGER,
  CHECK ((receipt_json IS NULL) = (receipt_at IS NULL))
) WITHOUT ROWID;

CREATE TABLE inference_policy_wait_scan (
  singleton INTEGER PRIMARY KEY CHECK (singleton = 1),
  created_at INTEGER NOT NULL,
  conversation_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  operation_key TEXT NOT NULL
);

CREATE TABLE inference_policy_waits (
  conversation_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  operation_key TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  provider TEXT NOT NULL,
  model_id TEXT NOT NULL,
  attempt_timeout_ms INTEGER NOT NULL CHECK (attempt_timeout_ms > 0),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (conversation_id, invocation_id, operation_key)
) WITHOUT ROWID;

CREATE TABLE inference_runtime_evidence (
  evidence_sha256 TEXT PRIMARY KEY NOT NULL CHECK (
    length(evidence_sha256) = 64 AND evidence_sha256 NOT GLOB '*[^0-9a-f]*'
  ),
  evidence_kind TEXT NOT NULL CHECK (evidence_kind IN ('provider-rate', 'fx-quote')),
  source_url TEXT NOT NULL,
  source_observed_at INTEGER NOT NULL,
  source_business_date TEXT,
  exact_payload TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE inference_runtime_policy_publications (
  policy_revision TEXT PRIMARY KEY NOT NULL,
  policy_json TEXT NOT NULL,
  provider_rate_evidence_sha256 TEXT NOT NULL
    REFERENCES inference_runtime_evidence(evidence_sha256),
  fx_quote_evidence_sha256 TEXT NOT NULL
    REFERENCES inference_runtime_evidence(evidence_sha256),
  published_at INTEGER NOT NULL
);

CREATE TABLE inference_runtime_policy_refresh_status (
  singleton INTEGER PRIMARY KEY NOT NULL CHECK (singleton = 1),
  last_attempted_at INTEGER NOT NULL,
  last_succeeded_at INTEGER,
  last_failure_reason TEXT CHECK (last_failure_reason IS NULL OR last_failure_reason IN (
    'authority-unavailable', 'source-unavailable', 'invalid-provider-rate',
    'invalid-fx-quote', 'publication-failed'
  ))
);

CREATE TABLE machine_pairings (
  pairing_id TEXT PRIMARY KEY NOT NULL,
  user_code TEXT NOT NULL CHECK (length(user_code) = 9),
  public_key TEXT NOT NULL CHECK (length(public_key) = 43),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 64),
  operating_system TEXT NOT NULL CHECK (operating_system IN ('macos', 'linux', 'windows')),
  -- SHA-256 of the requesting address, used only to bound pending pairings per address.
  client_address_digest TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'approved', 'denied', 'expired')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  decided_at INTEGER,
  decided_by_user_id TEXT,
  workspace_id TEXT,
  machine_id TEXT REFERENCES machines(machine_id)
, purpose TEXT NOT NULL DEFAULT 'any'
  CHECK (purpose IN ('any', 'team')), excluded_workspace_ids TEXT NOT NULL DEFAULT '[]') WITHOUT ROWID;

CREATE TABLE machine_people (
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  user_id TEXT NOT NULL,
  session_mode_cap TEXT NOT NULL CHECK (session_mode_cap IN ('read-only', 'full-access')),
  granted_by_user_id TEXT NOT NULL,
  granted_at INTEGER NOT NULL,
  PRIMARY KEY (machine_id, user_id)
) WITHOUT ROWID;

CREATE TABLE machine_projects (
  project_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  path TEXT NOT NULL CHECK (length(path) BETWEEN 1 AND 4096),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80),
  default_coding_agent TEXT CHECK (default_coding_agent IN ('claude-code', 'codex', 'opencode', 'pi')),
  default_model TEXT CHECK (length(default_model) BETWEEN 1 AND 200),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  archived_at INTEGER
) WITHOUT ROWID;

CREATE TABLE machine_selected_agents (
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  agent_id TEXT NOT NULL,
  PRIMARY KEY (machine_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE machine_session_participants (
  session_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT NOT NULL,
  invited_by_user_id TEXT NOT NULL,
  joined_at INTEGER NOT NULL,
  PRIMARY KEY (session_id, user_id)
) WITHOUT ROWID;

CREATE TABLE machine_session_settings (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  auto_delete_days INTEGER CHECK (auto_delete_days BETWEEN 1 AND 3650),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE "machine_session_tombstones" (
  session_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  machine_id TEXT NOT NULL,
  deleted_at INTEGER NOT NULL,
  freed_bytes INTEGER NOT NULL CHECK (freed_bytes >= 0),
  reason TEXT NOT NULL CHECK (reason IN ('owner', 'agent', 'auto-delete', 'machine')),
  deleted_by_agent_id TEXT,
  conversation_id TEXT,
  deleted_by_machine_id TEXT,
  deleted_by_machine_session_id TEXT,
  purged_at INTEGER
, deleted_by_user_id TEXT, worktree_path TEXT
  CHECK (worktree_path IS NULL OR length(worktree_path) BETWEEN 1 AND 4096)) WITHOUT ROWID;

CREATE TABLE machine_sessions (
  session_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  coding_agent TEXT NOT NULL CHECK (coding_agent IN ('claude-code', 'codex', 'opencode', 'pi')),
  model TEXT,
  cwd TEXT NOT NULL CHECK (length(cwd) BETWEEN 1 AND 4096),
  mode TEXT NOT NULL CHECK (mode IN ('read-only', 'full-access')),
  title TEXT NOT NULL CHECK (length(title) <= 200),
  created_by_kind TEXT NOT NULL CHECK (created_by_kind IN ('owner', 'agent', 'import')),
  created_by_agent_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('idle', 'running', 'failed', 'ended')),
  imported INTEGER NOT NULL DEFAULT 0 CHECK (imported IN (0, 1)),
  native_session_id TEXT,
  last_sequence INTEGER NOT NULL DEFAULT 0 CHECK (last_sequence >= 0),
  -- Stored transcript bytes; they count toward the Workspace File Storage Quota.
  counted_bytes INTEGER NOT NULL DEFAULT 0 CHECK (counted_bytes >= 0),
  queued_prompts INTEGER NOT NULL DEFAULT 0 CHECK (queued_prompts >= 0),
  -- The coding agent's latest unanswered question, as JSON; cleared by the next prompt.
  open_question_json TEXT,
  created_at INTEGER NOT NULL,
  last_activity_at INTEGER NOT NULL, project_id TEXT REFERENCES machine_projects(project_id), last_turn_id TEXT, last_turn_outcome TEXT
  CHECK (last_turn_outcome IN ('completed', 'failed', 'interrupted')), last_turn_ended_at INTEGER, owner_seen_at INTEGER, settled_override TEXT
  CHECK (settled_override IN ('settled', 'active')), settled_at INTEGER, created_by_machine_id TEXT, created_by_machine_session_id TEXT, origin_json TEXT CHECK (origin_json IS NULL OR json_valid(origin_json)), provider_id TEXT
  CHECK (provider_id IS NULL OR length(provider_id) BETWEEN 1 AND 64), worktree_path TEXT
  CHECK (worktree_path IS NULL OR length(worktree_path) BETWEEN 1 AND 4096), worktree_branch TEXT
  CHECK (worktree_branch IS NULL OR length(worktree_branch) BETWEEN 1 AND 200), current_turn_started_at INTEGER, pinned_at INTEGER, owner_user_id TEXT, subagent_cleared_at INTEGER, git_snapshot TEXT,
  CHECK ((created_by_kind = 'agent') = (created_by_agent_id IS NOT NULL))
) WITHOUT ROWID;

CREATE TABLE machine_terminal_sessions (
  terminal_session_id TEXT PRIMARY KEY NOT NULL,
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT NOT NULL,
  -- SHA-256 of the requesting address, so the audit list can tell clients apart without keeping IPs.
  client_address_digest TEXT NOT NULL,
  user_agent TEXT CHECK (user_agent IS NULL OR length(user_agent) <= 300),
  issued_at INTEGER NOT NULL,
  certificate_expires_at INTEGER NOT NULL,
  -- When the Machine answered the offer.
  answered_at INTEGER,
  closed_at INTEGER,
  close_reason TEXT CHECK (
    close_reason IS NULL
    OR close_reason IN ('closed', 'idle', 'connection-limit', 'ended-on-machine', 'failed', 'refused')
  ),
  path TEXT CHECK (path IS NULL OR path IN ('direct', 'relayed')),
  relayed_bytes_in INTEGER NOT NULL DEFAULT 0 CHECK (relayed_bytes_in >= 0),
  relayed_bytes_out INTEGER NOT NULL DEFAULT 0 CHECK (relayed_bytes_out >= 0),
  FOREIGN KEY (workspace_id, user_id) REFERENCES workspace_memberships(workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE machine_tool_calls (
  call_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  session_id TEXT,
  tool TEXT NOT NULL CHECK (length(tool) BETWEEN 1 AND 64),
  access TEXT NOT NULL CHECK (access IN ('read', 'write')),
  outcome TEXT NOT NULL
    CHECK (outcome IN ('ok', 'refused', 'failed', 'rate-limited', 'disabled')),
  -- The conversation or resource the call affected, when there is one.
  target_id TEXT,
  created_at INTEGER NOT NULL
, target_machine_id TEXT, origin_json TEXT CHECK (origin_json IS NULL OR json_valid(origin_json))) WITHOUT ROWID;

CREATE TABLE machines (
  machine_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  created_by_user_id TEXT NOT NULL,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 64),
  operating_system TEXT NOT NULL CHECK (operating_system IN ('macos', 'linux', 'windows')),
  public_key TEXT NOT NULL UNIQUE CHECK (length(public_key) = 43),
  credential_generation INTEGER NOT NULL DEFAULT 1 CHECK (credential_generation >= 1),
  access_mode TEXT NOT NULL DEFAULT 'read-only'
    CHECK (access_mode IN ('read-only', 'full-access')),
  agent_access TEXT NOT NULL DEFAULT 'all' CHECK (agent_access IN ('all', 'selected')),
  version INTEGER NOT NULL DEFAULT 1 CHECK (version BETWEEN 1 AND 999999999),
  daemon_version TEXT,
  coding_agents_json TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(coding_agents_json)),
  -- Set by the Machine's Durable Object while a socket is open; a close clears it only when it
  -- still names the closing connection, so a late close cannot hide a newer connection.
  active_connection_id TEXT,
  last_seen_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  removed_at INTEGER,
  removed_by_user_id TEXT, coding_agent_tools_enabled INTEGER NOT NULL DEFAULT 1
  CHECK (coding_agent_tools_enabled IN (0, 1)), accepts_other_machines INTEGER NOT NULL DEFAULT 1
  CHECK (accepts_other_machines IN (0, 1)), providers_json TEXT, providers_reported_at INTEGER, connected_by_user_id TEXT, sharing TEXT NOT NULL DEFAULT 'private'
  CHECK (sharing IN ('private', 'workspace')), gateway_capacity_json TEXT
  CHECK (gateway_capacity_json IS NULL OR length(gateway_capacity_json) <= 1048576), browser_agents_enabled INTEGER NOT NULL DEFAULT 0
  CHECK (browser_agents_enabled IN (0, 1)), browser_json TEXT
  CHECK (browser_json IS NULL OR length(browser_json) <= 16384), browser_agents_decided INTEGER NOT NULL DEFAULT 0
  CHECK (browser_agents_decided IN (0, 1)),
  FOREIGN KEY (workspace_id, created_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE "marketplace_authors" (
  handle TEXT PRIMARY KEY NOT NULL CHECK (
    length(handle) BETWEEN 2 AND 40
    AND handle NOT GLOB '*[^a-z0-9-]*'
    AND handle NOT GLOB '-*'
    AND handle NOT GLOB '*-'
    AND handle NOT GLOB '*--*'
  ),
  display_name TEXT NOT NULL CHECK (length(trim(display_name)) BETWEEN 1 AND 80),
  -- A namespace belongs to one User forever; a User owns one per Username they published under.
  owner_user_id TEXT NOT NULL REFERENCES "user"(id),
  status TEXT NOT NULL CHECK (status IN ('active', 'suspended')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE marketplace_invitations (
  invitation_id TEXT PRIMARY KEY NOT NULL,
  marketplace_id TEXT NOT NULL REFERENCES plugin_marketplaces(marketplace_id),
  -- Invitations are addressed by email, lowercased; accepting binds them to that User.
  invitee_email TEXT NOT NULL CHECK (
    length(invitee_email) BETWEEN 3 AND 320 AND invitee_email = lower(invitee_email)
  ),
  invitee_user_id TEXT REFERENCES "user"(id),
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'declined', 'revoked')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, email_status TEXT NOT NULL DEFAULT 'not-sent'
  CHECK (email_status IN (
    'not-sent', 'pending', 'sending', 'retry', 'uncertain', 'sent', 'failed', 'cancelled'
  )), email_attempts INTEGER NOT NULL DEFAULT 0
  CHECK (email_attempts >= 0), email_next_attempt_at INTEGER, email_first_attempt_at INTEGER, email_provider_message_id TEXT
  CHECK (email_provider_message_id IS NULL OR length(email_provider_message_id) <= 160),
  CHECK (status <> 'accepted' OR invitee_user_id IS NOT NULL)
) WITHOUT ROWID;

CREATE TABLE marketplace_moderation_actions (
  action_id TEXT PRIMARY KEY NOT NULL,
  target_kind TEXT NOT NULL CHECK (target_kind IN ('skill', 'template', 'author', 'report')),
  target_id TEXT NOT NULL,
  action TEXT NOT NULL CHECK (
    action IN ('take-down', 'restore', 'suspend', 'reinstate', 'dismiss')
  ),
  reason TEXT NOT NULL CHECK (length(trim(reason)) BETWEEN 1 AND 1000),
  created_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE marketplace_skill_definitions (
  skill_definition_id TEXT PRIMARY KEY NOT NULL
    CHECK (skill_definition_id = publisher_namespace || '/' || skill_slug),
  marketplace_id TEXT NOT NULL REFERENCES plugin_marketplaces(marketplace_id),
  publisher_namespace TEXT NOT NULL CHECK (length(publisher_namespace) BETWEEN 1 AND 80),
  publisher_name TEXT NOT NULL CHECK (length(publisher_name) BETWEEN 1 AND 120),
  skill_slug TEXT NOT NULL CHECK (length(skill_slug) BETWEEN 1 AND 80),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 120),
  short_description TEXT NOT NULL CHECK (length(short_description) BETWEEN 1 AND 600),
  long_description TEXT NOT NULL CHECK (length(long_description) <= 8000),
  categories_json TEXT NOT NULL CHECK (json_valid(categories_json) AND json_type(categories_json) = 'array'),
  -- Lower ranks are featured first; NULL is not featured.
  featured_rank INTEGER CHECK (featured_rank IS NULL OR featured_rank >= 0),
  status TEXT NOT NULL CHECK (status IN ('active', 'disabled')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, trust_class TEXT NOT NULL
  DEFAULT 'supernala-curated' CHECK (trust_class IN ('supernala-curated', 'community')),
  UNIQUE (marketplace_id, publisher_namespace, skill_slug)
) WITHOUT ROWID;

CREATE TABLE marketplace_skill_reports (
  report_id TEXT PRIMARY KEY NOT NULL,
  skill_definition_id TEXT NOT NULL REFERENCES marketplace_skill_definitions(skill_definition_id),
  -- The version the reporter was looking at.
  skill_version_id TEXT NOT NULL REFERENCES marketplace_skill_versions(skill_version_id),
  reporter_user_id TEXT NOT NULL REFERENCES "user"(id),
  reason TEXT NOT NULL CHECK (
    reason IN ('harmful', 'impersonation', 'copyright', 'spam', 'other')
  ),
  note TEXT NOT NULL CHECK (length(note) <= 1000),
  status TEXT NOT NULL CHECK (status IN ('open', 'actioned', 'dismissed')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE marketplace_skill_versions (
  skill_version_id TEXT PRIMARY KEY NOT NULL
    CHECK (skill_version_id = skill_definition_id || '@' || semantic_version),
  skill_definition_id TEXT NOT NULL REFERENCES marketplace_skill_definitions(skill_definition_id),
  semantic_version TEXT NOT NULL CHECK (semantic_version GLOB '[0-9]*.[0-9]*.[0-9]*'),
  version_ordinal INTEGER NOT NULL CHECK (version_ordinal > 0),
  -- The Skill as installed: its own name, description, SKILL.md body and folder files.
  skill_name TEXT NOT NULL CHECK (length(trim(skill_name)) BETWEEN 1 AND 120),
  skill_description TEXT NOT NULL CHECK (length(trim(skill_description)) BETWEEN 1 AND 600),
  instructions_markdown TEXT NOT NULL CHECK (length(trim(instructions_markdown)) BETWEEN 1 AND 32000),
  files_json TEXT NOT NULL CHECK (json_valid(files_json) AND json_type(files_json) = 'array'),
  file_count INTEGER NOT NULL CHECK (file_count BETWEEN 0 AND 200),
  byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 0 AND 50000000),
  license_spdx TEXT NOT NULL,
  attribution TEXT NOT NULL CHECK (length(attribution) <= 4000),
  source_json TEXT NOT NULL CHECK (json_valid(source_json)),
  release_digest TEXT NOT NULL CHECK (length(release_digest) = 64),
  status TEXT NOT NULL CHECK (status IN ('published', 'withdrawn')),
  published_at INTEGER NOT NULL, published_by_user_id TEXT REFERENCES "user"(id), publish_operation_id TEXT
  CHECK (publish_operation_id IS NULL OR length(publish_operation_id) BETWEEN 1 AND 200), source_workspace_id TEXT, source_workspace_skill_id TEXT, source_workspace_version INTEGER
  CHECK (source_workspace_version IS NULL OR source_workspace_version > 0),
  UNIQUE (skill_definition_id, version_ordinal),
  UNIQUE (skill_definition_id, semantic_version)
) WITHOUT ROWID;

CREATE TABLE "marketplace_template_definitions" (
  template_definition_id TEXT PRIMARY KEY NOT NULL
    CHECK (template_definition_id = publisher_namespace || '/' || template_slug),
  marketplace_id TEXT NOT NULL REFERENCES plugin_marketplaces(marketplace_id),
  publisher_namespace TEXT NOT NULL,
  publisher_name TEXT NOT NULL CHECK (length(publisher_name) BETWEEN 1 AND 80),
  template_slug TEXT NOT NULL CHECK (length(template_slug) BETWEEN 1 AND 80),
  kind TEXT NOT NULL CHECK (kind IN ('design', 'database', 'tracker', 'form', 'site', 'workflow', 'document', 'bot', 'routine')),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80),
  description TEXT NOT NULL CHECK (length(description) <= 500),
  -- `disabled` is a Supernala takedown: no new installs or updates; installed copies stay.
  status TEXT NOT NULL CHECK (status IN ('active', 'disabled')),
  trust_class TEXT NOT NULL CHECK (trust_class IN ('supernala-curated', 'community')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE marketplace_template_reports (
  report_id TEXT PRIMARY KEY NOT NULL,
  template_definition_id TEXT NOT NULL
    REFERENCES marketplace_template_definitions(template_definition_id),
  template_version_id TEXT NOT NULL REFERENCES marketplace_template_versions(template_version_id),
  reporter_user_id TEXT NOT NULL REFERENCES "user"(id),
  reason TEXT NOT NULL CHECK (
    reason IN ('harmful', 'impersonation', 'copyright', 'spam', 'other')
  ),
  note TEXT NOT NULL CHECK (length(note) <= 1000),
  status TEXT NOT NULL CHECK (status IN ('open', 'actioned', 'dismissed')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE marketplace_template_versions (
  template_version_id TEXT PRIMARY KEY NOT NULL
    CHECK (template_version_id = template_definition_id || '@' || semantic_version),
  template_definition_id TEXT NOT NULL
    REFERENCES marketplace_template_definitions(template_definition_id),
  semantic_version TEXT NOT NULL,
  version_ordinal INTEGER NOT NULL CHECK (version_ordinal >= 1),
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  -- The TemplateBundle exactly as published: Workspace-independent, local keys only.
  bundle_json TEXT NOT NULL CHECK (length(bundle_json) <= 4000000),
  includes_data INTEGER NOT NULL CHECK (includes_data IN (0, 1)),
  byte_size INTEGER NOT NULL CHECK (byte_size >= 0),
  status TEXT NOT NULL CHECK (status IN ('published', 'withdrawn')),
  published_at INTEGER NOT NULL,
  published_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  publish_operation_id TEXT NOT NULL CHECK (length(publish_operation_id) BETWEEN 1 AND 200),
  -- Where it came from, for the Author's own list; never shown to installers.
  source_workspace_id TEXT NOT NULL,
  source_template_id TEXT NOT NULL,
  source_template_version INTEGER NOT NULL CHECK (source_template_version >= 1),
  UNIQUE (template_definition_id, version_ordinal)
) WITHOUT ROWID;

CREATE TABLE member_pin_seeds (
  owner_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  seeded_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, user_id)
) WITHOUT ROWID;

CREATE TABLE member_pinned_agents (
  owner_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  position INTEGER NOT NULL CHECK (position >= 0),
  pinned_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, user_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE "memory_edges" (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  agent_id TEXT NOT NULL,
  from_node_id TEXT NOT NULL,
  to_kind TEXT NOT NULL CHECK (to_kind IN ('node', 'work-experience', 'alias', 'account-scope')),
  to_id TEXT NOT NULL,
  relation TEXT NOT NULL CHECK (relation IN (
    'supports', 'contradicts', 'supersedes', 'corrects', 'about', 'participatedIn', 'derivedFrom',
    'sameAs'
  )),
  created_at INTEGER NOT NULL,
  -- Who made the edge; NULL for edges written before this release (all automatic or explicit
  -- graph bookkeeping, never an alias).
  origin TEXT CHECK (origin IS NULL OR origin IN (
    'owner', 'owner-correction', 'agent', 'bot-setup', 'chat-observer', 'dream', 'plugin', 'import'
  )),
  confidence REAL CHECK (confidence IS NULL OR (confidence >= 0 AND confidence <= 1)),
  evidence_json TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(evidence_json)),
  -- Aliases and app scopes are `sameAs` or `contradicts` only.
  CHECK (to_kind IN ('node', 'work-experience') OR relation IN ('sameAs', 'contradicts')),
  PRIMARY KEY (owner_id, agent_id, from_node_id, to_kind, to_id, relation)
) WITHOUT ROWID;

CREATE TABLE memory_graph_revisions (
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  PRIMARY KEY (owner_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE memory_mutation_proposals (
  proposal_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  conversation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  client_operation_id TEXT NOT NULL,
  mutation_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'rejected')),
  result_memory_id TEXT,
  result_json TEXT,
  created_at INTEGER NOT NULL,
  resolved_at INTEGER, approval_claimed_at INTEGER,
  UNIQUE (owner_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE "memory_nodes" (
  memory_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  scope_kind TEXT NOT NULL CHECK (scope_kind = 'agent-private'),
  scope_id TEXT NOT NULL,
  content TEXT NOT NULL,
  source_message_id TEXT,
  version INTEGER NOT NULL CHECK (version >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'retracted')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  creator_kind TEXT NOT NULL DEFAULT 'owner',
  creator_agent_id TEXT,
  creator_profile_version INTEGER,
  source_conversation_id TEXT,
  last_operation_id TEXT,
  provenance_json TEXT NOT NULL DEFAULT '[]',
  metadata_json TEXT NOT NULL DEFAULT '{"kind":"note"}' CHECK (json_valid(metadata_json)),
  visibility TEXT NOT NULL DEFAULT 'shared' CHECK (visibility IN ('shared', 'private')),
  private_user_id TEXT REFERENCES "user"(id),
  kind TEXT NOT NULL CHECK (kind IN (
    'person', 'preference', 'project', 'organization', 'commitment', 'routine', 'playbook', 'fact',
    'legacy-note'
  )),
  subject TEXT,
  valid_from INTEGER NOT NULL,
  valid_to INTEGER,
  due_at INTEGER,
  recurrence TEXT,
  origin TEXT NOT NULL CHECK (origin IN (
    'owner', 'owner-correction', 'agent', 'bot-setup', 'chat-observer', 'dream', 'plugin', 'import'
  )),
  evidence_json TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(evidence_json)),
  -- Set once dreaming has broken a legacy note down (or decided it stays a note).
  dream_processed_at INTEGER,
  source_key TEXT,
  CHECK (visibility = 'shared' OR private_user_id IS NOT NULL)
) WITHOUT ROWID;

CREATE VIRTUAL TABLE memory_nodes_fts USING fts5(
  memory_id UNINDEXED,
  owner_id UNINDEXED,
  scope_kind UNINDEXED,
  scope_id UNINDEXED,
  status UNINDEXED,
  version UNINDEXED,
  kind UNINDEXED,
  content,
  subject,
  tokenize = 'unicode61 remove_diacritics 2'
);

CREATE TABLE memory_operations (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  client_operation_id TEXT NOT NULL,
  memory_id TEXT NOT NULL, operation_kind TEXT, result_version INTEGER, intent_json TEXT, result_json TEXT,
  PRIMARY KEY (owner_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE memory_owner_headers (
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  reader_scope TEXT NOT NULL,
  graph_revision INTEGER NOT NULL,
  header TEXT NOT NULL,
  built_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, agent_id, reader_scope)
) WITHOUT ROWID;

CREATE TABLE memory_records (
  memory_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  scope_kind TEXT NOT NULL CHECK (scope_kind IN ('agent-private', 'conversation-shared')),
  scope_id TEXT NOT NULL,
  content TEXT NOT NULL,
  source_message_id TEXT,
  version INTEGER NOT NULL CHECK (version >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'retracted')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
, creator_kind TEXT NOT NULL DEFAULT 'owner', creator_agent_id TEXT, creator_profile_version INTEGER, source_conversation_id TEXT, last_operation_id TEXT, provenance_json TEXT NOT NULL DEFAULT '[]', metadata_json TEXT NOT NULL
  DEFAULT '{"kind":"note"}' CHECK (json_valid(metadata_json)), visibility TEXT NOT NULL DEFAULT 'shared'
  CHECK (visibility IN ('shared', 'private')), private_user_id TEXT REFERENCES "user"(id)) WITHOUT ROWID;

CREATE VIRTUAL TABLE memory_records_fts USING fts5(
  memory_id UNINDEXED,
  owner_id UNINDEXED,
  scope_kind UNINDEXED,
  scope_id UNINDEXED,
  status UNINDEXED,
  version UNINDEXED,
  content,
  tokenize = 'unicode61 remove_diacritics 2'
);

CREATE TABLE memory_scope_revisions (
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  scope_kind TEXT NOT NULL CHECK (scope_kind IN ('agent-private', 'conversation-shared')),
  scope_id TEXT NOT NULL,
  content_revision INTEGER NOT NULL CHECK (content_revision >= 1),
  privacy_revision INTEGER NOT NULL CHECK (privacy_revision >= 0),
  exclude_before_created_at INTEGER,
  PRIMARY KEY (owner_id, scope_kind, scope_id)
) WITHOUT ROWID;

CREATE TABLE meta_attribution (
  user_id TEXT PRIMARY KEY REFERENCES "user"("id") ON DELETE CASCADE,
  fbp TEXT,
  fbc TEXT,
  updated_at INTEGER NOT NULL
);

CREATE TABLE meta_conversion_events (
  event_id TEXT PRIMARY KEY,
  created_at INTEGER NOT NULL
);

CREATE TABLE monetization_allowance_waits (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  conversation_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  invocation_id TEXT NOT NULL,
  operation_key TEXT NOT NULL,
  created_at INTEGER NOT NULL, usage_unit TEXT NOT NULL DEFAULT 'execution.credit'
CHECK (
  length(usage_unit) BETWEEN 1 AND 128
    AND usage_unit GLOB '[a-z]*'
    AND usage_unit NOT GLOB '*[^a-z0-9._-]*'
), feature_key TEXT, required_entitlement_key TEXT,
  PRIMARY KEY (conversation_id, invocation_id, operation_key)
) WITHOUT ROWID;

CREATE TABLE monetization_funding_wakes (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  credit_identity_kind TEXT NOT NULL CHECK (
    credit_identity_kind IN ('configured-feature', 'retained-legacy')
  ),
  feature_key TEXT,
  required_entitlement_key TEXT,
  usage_unit TEXT NOT NULL CHECK (
    length(usage_unit) BETWEEN 1 AND 128
      AND usage_unit GLOB '[a-z]*'
      AND usage_unit NOT GLOB '*[^a-z0-9._-]*'
  ),
  source_position TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  CHECK (
    (credit_identity_kind = 'configured-feature' AND feature_key IS NOT NULL
      AND required_entitlement_key IS NOT NULL)
      OR (credit_identity_kind = 'retained-legacy' AND feature_key IS NULL
        AND required_entitlement_key IS NULL)
  )
);

CREATE TABLE monetization_rate_limit_windows (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  action TEXT NOT NULL,
  window_started_at INTEGER NOT NULL,
  request_count INTEGER NOT NULL CHECK (request_count >= 1),
  rejected_count INTEGER NOT NULL DEFAULT 0 CHECK (rejected_count >= 0),
  PRIMARY KEY (workspace_id, action)
) WITHOUT ROWID;

CREATE TABLE monetization_repair_commands (
  repair_id TEXT PRIMARY KEY NOT NULL,
  operation_id TEXT NOT NULL REFERENCES paid_work_operations(operation_id),
  action TEXT NOT NULL CHECK (action = 'retry-settlement'),
  state TEXT NOT NULL CHECK (state IN ('pending', 'completed', 'failed')),
  failure_code TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE monetization_usage_facts (
  usage_fact_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL REFERENCES paid_work_operations(operation_id),
  fact_kind TEXT NOT NULL CHECK (fact_kind IN ('inference', 'computer-runtime')),
  physical_identity TEXT NOT NULL,
  fact_fingerprint TEXT NOT NULL,
  measured_json TEXT NOT NULL,
  evidence_quality TEXT NOT NULL CHECK (
    evidence_quality IN ('provider-measured', 'application-observed', 'missing')
  ),
  observed_at INTEGER NOT NULL,
  UNIQUE (operation_id, physical_identity)
) WITHOUT ROWID;

CREATE TABLE notification_channel_link_tokens (
  token_hash TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  kind TEXT NOT NULL CHECK (kind IN ('telegram')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  consumed_at INTEGER
, claim_id TEXT) WITHOUT ROWID;

CREATE TABLE notification_channels (
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  kind TEXT NOT NULL CHECK (kind IN ('telegram')),
  address TEXT NOT NULL,
  display_name TEXT,
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  last_notified_at INTEGER,
  PRIMARY KEY (user_id, kind)
) WITHOUT ROWID;

CREATE TABLE notification_preferences (
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  notification_type TEXT NOT NULL CHECK (length(notification_type) BETWEEN 1 AND 64),
  enabled INTEGER NOT NULL CHECK (enabled IN (0, 1)),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, notification_type)
) WITHOUT ROWID;

CREATE TABLE option_a_release_lock (
  singleton INTEGER PRIMARY KEY NOT NULL CHECK (singleton = 1),
  release_id TEXT NOT NULL,
  lease_token TEXT NOT NULL,
  lease_expires_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE option_a_release_observations (
  release_id TEXT NOT NULL REFERENCES option_a_releases(release_id),
  stage_percentage INTEGER NOT NULL CHECK (stage_percentage IN (0, 5, 25, 50, 100)),
  observation_index INTEGER NOT NULL CHECK (observation_index >= 0),
  observed_deployment_id TEXT,
  candidate_version_id TEXT NOT NULL,
  stable_version_id TEXT NOT NULL,
  sample_count INTEGER NOT NULL CHECK (sample_count >= 0),
  request_count INTEGER NOT NULL CHECK (request_count >= 0),
  error_rate REAL,
  p95_latency_millis INTEGER,
  oldest_pending_age_millis INTEGER,
  uncertain_operation_count INTEGER,
  outcome TEXT NOT NULL CHECK (outcome IN ('healthy', 'unhealthy', 'missing-evidence')),
  observed_at INTEGER NOT NULL,
  PRIMARY KEY (release_id, stage_percentage, observation_index)
) WITHOUT ROWID;

CREATE TABLE option_a_release_request_samples (
  sample_id TEXT PRIMARY KEY NOT NULL,
  release_id TEXT NOT NULL REFERENCES option_a_releases(release_id),
  worker_version_id TEXT NOT NULL,
  observed_at INTEGER NOT NULL,
  duration_millis INTEGER NOT NULL CHECK (duration_millis >= 0),
  status_code INTEGER CHECK (status_code BETWEEN 100 AND 599),
  outcome TEXT NOT NULL CHECK (outcome IN ('attempted', 'completed', 'failed'))
) WITHOUT ROWID;

CREATE TABLE option_a_releases (
  release_id TEXT PRIMARY KEY NOT NULL,
  source_commit TEXT NOT NULL,
  baseline_source_commit TEXT NOT NULL,
  worker_script_name TEXT NOT NULL,
  classification TEXT NOT NULL CHECK (classification IN (
    'ApplicationCompatible', 'SchemaCompatibilityChange'
  )),
  candidate_version_id TEXT UNIQUE,
  stable_version_id TEXT,
  current_stage_percentage INTEGER NOT NULL DEFAULT 0 CHECK (
    current_stage_percentage IN (0, 5, 25, 50, 100)
  ),
  status TEXT NOT NULL CHECK (status IN (
    'uploading', 'observing', 'completed', 'rolled-back', 'failed'
  )),
  policy_json TEXT NOT NULL CHECK (json_valid(policy_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE owner_default_agents (
  owner_id TEXT PRIMARY KEY NOT NULL,
  agent_id TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL CHECK (status IN ('pending', 'created')),
  reserved_at INTEGER NOT NULL,
  created_at INTEGER
) WITHOUT ROWID;

CREATE TABLE owner_pinned_agents (
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  position INTEGER NOT NULL CHECK (position >= 0),
  pinned_at INTEGER NOT NULL,
  PRIMARY KEY (owner_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE owner_preferences (
  owner_id TEXT PRIMARY KEY NOT NULL REFERENCES "user"("id"),
  timezone TEXT NOT NULL DEFAULT 'UTC',
  language TEXT NOT NULL DEFAULT 'en',
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'soft-deleted')),
  deactivated_at INTEGER
, automatic_time_zone INTEGER NOT NULL DEFAULT 1, calendar_alert_minutes INTEGER DEFAULT 15, reply_language TEXT NOT NULL DEFAULT 'auto'
  CHECK (reply_language IN ('auto', 'en', 'id'))) WITHOUT ROWID;

CREATE TABLE "owner_welcome_tours" (
  owner_id TEXT PRIMARY KEY NOT NULL REFERENCES "user"("id"),
  completed_at INTEGER,
  heard_from TEXT CHECK (heard_from IS NULL OR heard_from IN (
    'instagram', 'tiktok', 'threads', 'facebook', 'x', 'youtube', 'linkedin', 'google', 'friend', 'other'
  )),
  heard_from_other TEXT CHECK (heard_from_other IS NULL OR length(heard_from_other) BETWEEN 1 AND 100),
  occupation TEXT CHECK (occupation IS NULL OR occupation IN (
    'business-owner', 'employee', 'freelancer', 'developer', 'creator', 'student', 'other'
  )),
  occupation_other TEXT CHECK (occupation_other IS NULL OR length(occupation_other) BETWEEN 1 AND 100)
) WITHOUT ROWID;

CREATE TABLE owner_workspace_file_message_attachments (
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  client_operation_id TEXT NOT NULL,
  position INTEGER NOT NULL CHECK (position BETWEEN 0 AND 9),
  attachment_id TEXT NOT NULL UNIQUE,
  file_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'grant-active')),
  grant_id TEXT,
  display_name TEXT,
  media_type TEXT,
  byte_size INTEGER CHECK (byte_size IS NULL OR byte_size BETWEEN 1 AND 100000000),
  updated_at INTEGER NOT NULL, grant_version INTEGER CHECK (grant_version IS NULL OR grant_version >= 1), grant_activated_by_intent INTEGER CHECK (
    grant_activated_by_intent IS NULL OR grant_activated_by_intent IN (0, 1)
  ),
  PRIMARY KEY (workspace_id, user_id, client_operation_id, position),
  FOREIGN KEY (workspace_id, user_id, client_operation_id)
    REFERENCES owner_workspace_file_message_intents(workspace_id, user_id, client_operation_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (grant_id) REFERENCES workspace_file_grants(grant_id),
  CHECK (
    (status = 'pending' AND grant_id IS NULL AND display_name IS NULL
      AND media_type IS NULL AND byte_size IS NULL)
    OR (status = 'grant-active' AND grant_id IS NOT NULL AND display_name IS NOT NULL
      AND media_type IS NOT NULL AND byte_size IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE owner_workspace_file_message_intents (
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  client_operation_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  content TEXT NOT NULL CHECK (length(content) BETWEEN 1 AND 20000),
  mentions_json TEXT NOT NULL,
  temporal_client_now INTEGER NOT NULL,
  temporal_time_zone TEXT NOT NULL,
  temporal_utc_offset_minutes INTEGER NOT NULL CHECK (
    temporal_utc_offset_minutes BETWEEN -840 AND 840
  ),
  reply_to_message_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('pending', 'committed', 'failed')),
  failure_code TEXT CHECK (failure_code IN ('access-lost', 'destination-unavailable')),
  message_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  committed_at INTEGER, actor_user_id TEXT REFERENCES "user"(id),
  PRIMARY KEY (workspace_id, user_id, client_operation_id),
  FOREIGN KEY (workspace_id, user_id)
    REFERENCES workspace_memberships(workspace_id, user_id),
  FOREIGN KEY (workspace_id, conversation_id)
    REFERENCES workspace_conversations(workspace_id, conversation_id),
  CHECK (
    (status = 'pending' AND failure_code IS NULL AND message_id IS NULL AND committed_at IS NULL)
    OR (status = 'committed' AND failure_code IS NULL AND message_id IS NOT NULL
      AND committed_at IS NOT NULL)
    OR (status = 'failed' AND failure_code IS NOT NULL AND message_id IS NULL
      AND committed_at IS NULL)
  )
) WITHOUT ROWID;

CREATE TABLE "paid_work_operations" (
  operation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  work_kind TEXT NOT NULL CHECK (work_kind IN ('inference', 'computer-runtime', 'web-search')),
  request_fingerprint TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN (
    'reservation-pending', 'allowance-blocked', 'reserved', 'executing',
    'settlement-pending', 'settled', 'released', 'reconciliation-required'
  )),
  reserved_quantity TEXT CHECK (
    reserved_quantity IS NULL OR (
      length(reserved_quantity) > 0 AND reserved_quantity NOT GLOB '*[^0-9]*'
    )
  ),
  reservation_mode TEXT NOT NULL DEFAULT 'exact'
    CHECK (reservation_mode IN ('exact', 'up-to-available')),
  reservation_maximum_quantity TEXT NOT NULL DEFAULT '0' CHECK (
    length(reservation_maximum_quantity) > 0
      AND reservation_maximum_quantity NOT GLOB '*[^0-9]*'
  ),
  reservation_minimum_quantity TEXT CHECK (
    reservation_minimum_quantity IS NULL OR reservation_minimum_quantity = '1'
  ),
  actual_quantity TEXT CHECK (
    actual_quantity IS NULL OR (length(actual_quantity) > 0 AND actual_quantity NOT GLOB '*[^0-9]*')
  ),
  rate_revision TEXT NOT NULL,
  required_entitlement_key TEXT,
  expected_source_position TEXT CHECK (
    expected_source_position IS NULL OR (
      length(expected_source_position) BETWEEN 1 AND 78
        AND expected_source_position NOT GLOB '*[^0-9]*'
        AND (expected_source_position = '0' OR substr(expected_source_position, 1, 1) <> '0')
    )
  ),
  reservation_id TEXT UNIQUE,
  reservation_expires_at INTEGER,
  settlement_id TEXT UNIQUE,
  settlement_kind TEXT CHECK (settlement_kind IS NULL OR settlement_kind IN ('usage', 'release')),
  release_evidence TEXT CHECK (
    release_evidence IS NULL OR release_evidence = 'provider-dispatch-not-attempted'
  ),
  failure_code TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  usage_unit TEXT CHECK (
    usage_unit IS NULL OR (
      length(usage_unit) BETWEEN 1 AND 128
        AND usage_unit GLOB '[a-z]*'
        AND usage_unit NOT GLOB '*[^a-z0-9._-]*'
    )
  ),
  feature_key TEXT,
  feature_revision TEXT,
  rating_metadata_json TEXT CHECK (
    rating_metadata_json IS NULL OR json_valid(rating_metadata_json)
  ),
  rating_evidence_json TEXT CHECK (
    rating_evidence_json IS NULL OR json_valid(rating_evidence_json)
  ),
  credit_protocol TEXT NOT NULL DEFAULT 'checkpoint-v2'
    CHECK (credit_protocol IN ('checkpoint-v2', 'native-v2')),
  admission_command_json TEXT CHECK (
    admission_command_json IS NULL OR json_valid(admission_command_json)
  ),
  admission_receipt_json TEXT CHECK (
    admission_receipt_json IS NULL OR json_valid(admission_receipt_json)
  ),
  CHECK (
    (credit_protocol = 'checkpoint-v2'
      AND reserved_quantity IS NOT NULL
      AND usage_unit IS NOT NULL
      AND required_entitlement_key IS NOT NULL
      AND expected_source_position IS NOT NULL
      AND admission_command_json IS NULL)
    OR (credit_protocol = 'native-v2'
      AND feature_key IS NOT NULL
      AND admission_command_json IS NOT NULL)
  ),
  CHECK (
    admission_receipt_json IS NULL OR (
      reserved_quantity IS NOT NULL
      AND reservation_id IS NOT NULL
      AND reservation_expires_at IS NOT NULL
      AND feature_revision IS NOT NULL
      AND usage_unit IS NOT NULL
      AND required_entitlement_key IS NOT NULL
      AND expected_source_position IS NOT NULL
    )
  ),
  CHECK (
    credit_protocol <> 'native-v2'
      OR state IN ('reservation-pending', 'allowance-blocked')
      OR admission_receipt_json IS NOT NULL
  )
) WITHOUT ROWID;

CREATE TABLE platform_plugin_config_bindings (
  binding_id TEXT PRIMARY KEY NOT NULL,
  logical_group_key TEXT NOT NULL,
  field_key TEXT NOT NULL,
  source_kind TEXT NOT NULL CHECK (source_kind IN ('environment', 'secret', 'vault')),
  source_name TEXT NOT NULL,
  sensitivity TEXT NOT NULL CHECK (sensitivity IN ('non-secret', 'secret')),
  delivery TEXT NOT NULL CHECK (delivery IN (
    'oauth-broker-only',
    'token-minting-adapter-only',
    'plugin-host-environment',
    'remote-mcp-header',
    'control-plane-only'
  )),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  UNIQUE (logical_group_key, field_key)
) WITHOUT ROWID;

CREATE TABLE plugin_app_operations (
  user_id TEXT NOT NULL REFERENCES "user"(id),
  client_operation_id TEXT NOT NULL,
  operation TEXT NOT NULL CHECK (operation IN ('install', 'update', 'uninstall')),
  request_json TEXT NOT NULL,
  installation_id TEXT NOT NULL REFERENCES plugin_installations(installation_id),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE plugin_approvals (
  approval_id TEXT PRIMARY KEY NOT NULL,
  invocation_id TEXT NOT NULL REFERENCES plugin_invocations(invocation_id),
  tool_call_id TEXT NOT NULL UNIQUE REFERENCES plugin_tool_calls(tool_call_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  conversation_id TEXT NOT NULL REFERENCES conversation_projections(conversation_id),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  runtime_descriptor_json TEXT NOT NULL,
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  connection_revision INTEGER NOT NULL CHECK (connection_revision >= 1),
  grant_id TEXT NOT NULL REFERENCES agent_plugin_grants(grant_id),
  grant_revision INTEGER NOT NULL CHECK (grant_revision >= 1),
  policy_revision INTEGER NOT NULL CHECK (policy_revision >= 1),
  tool_id TEXT NOT NULL,
  arguments_json TEXT NOT NULL,
  arguments_digest TEXT NOT NULL CHECK (length(arguments_digest) = 64),
  summary TEXT NOT NULL CHECK (length(summary) BETWEEN 1 AND 1000),
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'rejected', 'expired', 'cancelled', 'settled')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  decided_at INTEGER,
  deciding_owner_id TEXT REFERENCES "user"("id"),
  decision_client_operation_id TEXT,
  resumed_at INTEGER
, approval_scope TEXT NOT NULL DEFAULT 'call'
  CHECK (approval_scope IN ('call', 'turn')), closed_reason TEXT CHECK (
  closed_reason IS NULL OR closed_reason IN (
    'work-ended', 'conversation-deleted', 'bot-removed', 'withdrawn', 'unwakeable'
  )
), wake_attempts INTEGER NOT NULL DEFAULT 0
  CHECK (wake_attempts >= 0), deciding_user_id TEXT) WITHOUT ROWID;

CREATE TABLE plugin_artifacts (
  artifact_digest TEXT PRIMARY KEY NOT NULL CHECK (length(artifact_digest) = 64),
  object_key TEXT NOT NULL UNIQUE,
  byte_size INTEGER NOT NULL CHECK (byte_size > 0),
  status TEXT NOT NULL CHECK (status IN ('pending', 'available', 'blocked')),
  verified_at INTEGER,
  created_at INTEGER NOT NULL,
  CHECK (
    (status = 'pending' AND verified_at IS NULL)
    OR (status IN ('available', 'blocked') AND verified_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_auth_setup_attempts (
  setup_attempt_id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES user(id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  activation_id TEXT NOT NULL REFERENCES workspace_plugin_activations(activation_id),
  connection_id TEXT REFERENCES plugin_connections(connection_id),
  client_operation_id TEXT NOT NULL,
  auth_definition_digest TEXT NOT NULL
    REFERENCES plugin_auth_strategy_definitions(auth_definition_digest),
  auth_definition_revision INTEGER NOT NULL CHECK (auth_definition_revision >= 1),
  profile TEXT NOT NULL CHECK (
    profile IN ('workspace-oauth', 'mcp-oauth', 'api-key', 'device-oauth')
  ),
  state TEXT NOT NULL CHECK (state IN (
    'needs-credentials', 'needs-oauth-app', 'redirecting', 'device-pending',
    'resolving-identity', 'needs-resource-selection', 'connected', 'denied',
    'expired', 'cancelled', 'failed'
  )),
  public_action_json TEXT NOT NULL,
  credential_reference TEXT,
  selected_resource_id TEXT,
  discovered_resources_json TEXT,
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  completed_at INTEGER, actor_user_id TEXT REFERENCES "user"(id),
  UNIQUE (user_id, client_operation_id),
  CHECK (
    (state IN ('connected', 'denied', 'expired', 'cancelled', 'failed')
      AND completed_at IS NOT NULL)
    OR
    (state NOT IN ('connected', 'denied', 'expired', 'cancelled', 'failed')
      AND completed_at IS NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_auth_strategy_definitions (
  auth_definition_digest TEXT PRIMARY KEY NOT NULL CHECK (length(auth_definition_digest) = 64),
  schema_version INTEGER NOT NULL CHECK (schema_version = 1),
  canonical_definition_json TEXT NOT NULL,
  profile TEXT NOT NULL CHECK (
    profile IN ('workspace-oauth', 'mcp-oauth', 'api-key', 'device-oauth')
  ),
  status TEXT NOT NULL CHECK (status IN ('active', 'retired')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  source_kind TEXT NOT NULL CHECK (source_kind IN ('marketplace-release', 'legacy-derived')),
  source_digest TEXT NOT NULL CHECK (length(source_digest) = 64),
  reviewed_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_behavior_declarations (
  plugin_definition_id TEXT NOT NULL REFERENCES plugin_definitions(plugin_definition_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  declaration_json TEXT NOT NULL CHECK (length(declaration_json) BETWEEN 2 AND 65536),
  content_sha256 TEXT NOT NULL CHECK (length(content_sha256) = 64),
  published_at INTEGER NOT NULL,
  PRIMARY KEY (plugin_definition_id, revision)
) WITHOUT ROWID;

CREATE TABLE plugin_behavior_source_items (
  item_id TEXT PRIMARY KEY,
  registration_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  connection_id TEXT NOT NULL,
  event_key TEXT NOT NULL,
  -- The event's identifiers only (for example a Gmail message id and thread id).
  event_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'fetched', 'failed', 'skipped')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  next_attempt_at INTEGER NOT NULL,
  received_at INTEGER NOT NULL,
  settled_at INTEGER,
  problem TEXT,
  UNIQUE (registration_id, event_key)
);

CREATE TABLE plugin_behavior_source_reconciliations (
  connection_id TEXT PRIMARY KEY,
  plugin_version_id TEXT NOT NULL,
  declaration_revision INTEGER NOT NULL,
  watching INTEGER NOT NULL CHECK (watching IN (0, 1)),
  reconciled_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_behavior_source_registrations (
  registration_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL,
  connection_id TEXT NOT NULL,
  plugin_definition_id TEXT NOT NULL,
  plugin_version_id TEXT NOT NULL,
  source_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('provider-watch', 'webhook', 'poll')),
  adapter TEXT,
  declaration_revision INTEGER NOT NULL CHECK (declaration_revision >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'removed')),
  -- The host switched provider monitoring on for this source (so it may switch it off again).
  enabled_monitoring INTEGER NOT NULL DEFAULT 0 CHECK (enabled_monitoring IN (0, 1)),
  -- The provider accounts this source listens for (GitHub App installation ids, comma-separated).
  external_account TEXT,
  cursor_json TEXT,
  interval_minutes INTEGER,
  next_poll_at INTEGER,
  last_polled_at INTEGER,
  last_item_at INTEGER,
  items_received INTEGER NOT NULL DEFAULT 0 CHECK (items_received >= 0),
  last_problem TEXT,
  registered_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  removed_at INTEGER,
  removed_reason TEXT,
  UNIQUE (connection_id, source_id)
);

CREATE TABLE plugin_bulk_grant_operations (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  client_operation_id TEXT NOT NULL,
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  request_json TEXT NOT NULL,
  agent_ids_json TEXT NOT NULL,
  expected_revisions_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE plugin_call_failures (
  tool_call_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  connection_id TEXT NOT NULL,
  plugin_version_id TEXT NOT NULL,
  tool_id TEXT NOT NULL,
  agent_id TEXT,
  kind TEXT NOT NULL CHECK (kind IN (
    'auth_expired', 'auth_revoked', 'rate_limited', 'transient', 'watch_expired',
    'not_found', 'permission_denied', 'schema_changed', 'quota_exceeded'
  )),
  fix TEXT NOT NULL CHECK (fix IN ('auto', 'owner', 'publisher', 'none')),
  action TEXT NOT NULL CHECK (action IN (
    'retry', 'backoff', 'rewatch', 'refresh_token', 'reconnect', 'report', 'none'
  )),
  source TEXT NOT NULL CHECK (source IN ('declared', 'host')),
  behavior_revision INTEGER,
  http_status INTEGER,
  provider_code TEXT CHECK (provider_code IS NULL OR length(provider_code) <= 100),
  write_call INTEGER NOT NULL CHECK (write_call IN (0, 1)),
  status TEXT NOT NULL CHECK (status IN ('open', 'fixed', 'owner-notified', 'reported', 'fact')),
  recorded_at INTEGER NOT NULL,
  fixed_at INTEGER
) WITHOUT ROWID;

CREATE TABLE plugin_catalog_snapshots (
  catalog_snapshot_id TEXT PRIMARY KEY NOT NULL,
  catalog_digest TEXT NOT NULL UNIQUE CHECK (length(catalog_digest) = 64),
  schema_version INTEGER NOT NULL CHECK (schema_version = 1),
  created_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_catalog_tools (
  catalog_snapshot_id TEXT NOT NULL REFERENCES plugin_catalog_snapshots(catalog_snapshot_id),
  tool_id TEXT NOT NULL,
  ordinal INTEGER NOT NULL CHECK (ordinal >= 0),
  mcp_name TEXT NOT NULL CHECK (length(mcp_name) BETWEEN 1 AND 160),
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 160),
  description TEXT NOT NULL CHECK (length(description) BETWEEN 1 AND 1000),
  classification TEXT NOT NULL CHECK (
    classification IN ('read', 'write', 'destructive', 'unknown')
  ),
  default_policy TEXT NOT NULL CHECK (
    default_policy IN ('allow', 'require-approval', 'block')
  ),
  input_schema_json TEXT NOT NULL,
  maximum_output_bytes INTEGER NOT NULL CHECK (maximum_output_bytes BETWEEN 1 AND 1048576),
  PRIMARY KEY (catalog_snapshot_id, tool_id),
  UNIQUE (catalog_snapshot_id, ordinal)
) WITHOUT ROWID;

CREATE TABLE plugin_config_schemas (
  config_schema_id TEXT PRIMARY KEY NOT NULL,
  schema_digest TEXT NOT NULL UNIQUE CHECK (length(schema_digest) = 64),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  fields_json TEXT NOT NULL,
  created_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_connection_auth_credentials (
  connection_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_connections(connection_id),
  auth_definition_digest TEXT NOT NULL
    REFERENCES plugin_auth_strategy_definitions(auth_definition_digest),
  profile TEXT NOT NULL CHECK (
    profile IN ('workspace-oauth', 'mcp-oauth', 'api-key', 'device-oauth')
  ),
  credential_reference TEXT NOT NULL,
  lineage INTEGER NOT NULL CHECK (lineage >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'replaced', 'revoked')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  revoked_at INTEGER,
  CHECK (
    (status = 'active' AND revoked_at IS NULL)
    OR (status IN ('replaced', 'revoked') AND revoked_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_connection_monitoring (
  connection_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_connections(connection_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES user(id),
  plugin_version_id TEXT NOT NULL,
  catalog_digest TEXT NOT NULL,
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  provider_account_subject TEXT NOT NULL CHECK (length(provider_account_subject) BETWEEN 1 AND 300),
  connection_revision INTEGER NOT NULL CHECK (connection_revision BETWEEN 1 AND 2147483647),
  consent_version INTEGER NOT NULL CHECK (consent_version BETWEEN 1 AND 2147483647),
  desired_state TEXT NOT NULL CHECK (desired_state IN ('enabled', 'disabled')),
  last_operation_id TEXT NOT NULL CHECK (length(last_operation_id) BETWEEN 1 AND 160),
  created_at INTEGER NOT NULL CHECK (created_at >= 0),
  updated_at INTEGER NOT NULL CHECK (updated_at >= created_at),
  FOREIGN KEY (plugin_version_id, catalog_digest)
    REFERENCES plugin_version_event_catalogs(plugin_version_id, catalog_digest)
) WITHOUT ROWID;

CREATE TABLE plugin_connection_monitoring_operations (
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  operation_id TEXT NOT NULL CHECK (length(operation_id) BETWEEN 1 AND 160),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES user(id),
  request_digest TEXT NOT NULL CHECK (
    length(request_digest) = 64 AND request_digest NOT GLOB '*[^0-9a-f]*'
  ),
  applied_version INTEGER NOT NULL CHECK (applied_version BETWEEN 0 AND 2147483647),
  created_at INTEGER NOT NULL CHECK (created_at >= 0),
  PRIMARY KEY (connection_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE plugin_connection_monitoring_outbox (
  connection_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_connection_monitoring(connection_id),
  target_version INTEGER NOT NULL CHECK (target_version BETWEEN 1 AND 2147483647),
  status TEXT NOT NULL CHECK (status IN ('pending', 'acknowledged')),
  attempts INTEGER NOT NULL CHECK (attempts BETWEEN 0 AND 1000000),
  next_attempt_at INTEGER NOT NULL CHECK (next_attempt_at >= 0),
  last_reason TEXT CHECK (last_reason IS NULL OR last_reason IN (
    'platform-unavailable', 'source-unavailable', 'transport', 'authorization'
  )),
  updated_at INTEGER NOT NULL CHECK (updated_at >= 0)
) WITHOUT ROWID;

CREATE TABLE plugin_connection_monitoring_versions (
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  consent_version INTEGER NOT NULL CHECK (consent_version BETWEEN 1 AND 2147483647),
  operation_id TEXT NOT NULL CHECK (length(operation_id) BETWEEN 1 AND 160),
  snapshot_json TEXT NOT NULL CHECK (
    length(CAST(snapshot_json AS BLOB)) BETWEEN 1 AND 16384 AND json_valid(snapshot_json)
    AND COALESCE(json_extract(snapshot_json, '$.connectionId') = connection_id
      AND json_extract(snapshot_json, '$.version') = consent_version, 0)
  ),
  PRIMARY KEY (connection_id, consent_version)
) WITHOUT ROWID;

CREATE TABLE plugin_connection_starting_access (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT NOT NULL REFERENCES "user"(id),
  client_operation_id TEXT NOT NULL,
  activation_id TEXT NOT NULL REFERENCES workspace_plugin_activations(activation_id),
  kind TEXT NOT NULL CHECK (kind IN ('allow', 'require-approval', 'block', 'copy')),
  copy_from_connection_id TEXT REFERENCES plugin_connections(connection_id),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id, client_operation_id),
  CHECK ((kind = 'copy') = (copy_from_connection_id IS NOT NULL))
) WITHOUT ROWID;

CREATE TABLE plugin_connections (
  connection_id TEXT PRIMARY KEY NOT NULL,
  activation_id TEXT NOT NULL REFERENCES workspace_plugin_activations(activation_id),
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  display_label TEXT NOT NULL CHECK (length(display_label) BETWEEN 1 AND 160),
  provider_account_subject TEXT NOT NULL CHECK (length(provider_account_subject) BETWEEN 1 AND 300),
  credential_reference TEXT NOT NULL,
  granted_scopes_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN (
    'pending',
    'authorizing',
    'validating',
    'ready',
    'failed',
    'reauthorization-required',
    'disconnected'
  )),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  client_operation_id TEXT NOT NULL,
  last_validated_at INTEGER,
  created_at INTEGER NOT NULL,
  disconnected_at INTEGER,
  updated_at INTEGER NOT NULL, selected_resource_id TEXT CHECK (
  selected_resource_id IS NULL OR length(selected_resource_id) BETWEEN 1 AND 300
), selected_resource_label TEXT CHECK (
  selected_resource_label IS NULL OR length(selected_resource_label) BETWEEN 1 AND 160
), removed_at INTEGER, owner_user_id TEXT REFERENCES "user"(id), visibility TEXT NOT NULL DEFAULT 'workspace'
  CHECK (visibility IN ('personal', 'workspace')), shared_at INTEGER, owner_label TEXT
  CHECK (owner_label IS NULL OR length(owner_label) BETWEEN 1 AND 120), owner_label_updated_at INTEGER,
  UNIQUE (activation_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE plugin_definitions (
  plugin_definition_id TEXT PRIMARY KEY NOT NULL,
  marketplace_id TEXT NOT NULL REFERENCES plugin_marketplaces(marketplace_id),
  publisher_namespace TEXT NOT NULL CHECK (length(publisher_namespace) BETWEEN 1 AND 80),
  plugin_slug TEXT NOT NULL CHECK (length(plugin_slug) BETWEEN 1 AND 80),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 120),
  short_description TEXT NOT NULL CHECK (length(short_description) BETWEEN 1 AND 500),
  long_description TEXT NOT NULL CHECK (length(long_description) BETWEEN 1 AND 8000),
  categories_json TEXT NOT NULL,
  publisher_trust TEXT NOT NULL CHECK (publisher_trust = 'supernala-curated'),
  status TEXT NOT NULL CHECK (status IN ('active', 'disabled')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, logo_domain TEXT CHECK (
  logo_domain IS NULL OR (
    length(logo_domain) BETWEEN 4 AND 253
    AND logo_domain NOT GLOB '*[^a-z0-9.-]*'
    AND instr(logo_domain, '.') > 1
    AND logo_domain NOT LIKE '%.'
    AND logo_domain NOT LIKE '%..%'
  )
),
  UNIQUE (marketplace_id, publisher_namespace, plugin_slug)
) WITHOUT ROWID;

CREATE TABLE plugin_device_oauth_attempts (
  setup_attempt_id TEXT PRIMARY KEY NOT NULL
    REFERENCES plugin_auth_setup_attempts(setup_attempt_id),
  connection_id TEXT NOT NULL UNIQUE REFERENCES plugin_connections(connection_id),
  device_code_credential_reference TEXT NOT NULL,
  oauth_app_id TEXT REFERENCES plugin_oauth_apps(oauth_app_id),
  client_credential_reference TEXT,
  client_material_version TEXT NOT NULL CHECK (length(client_material_version) BETWEEN 1 AND 128),
  poll_interval_seconds INTEGER NOT NULL CHECK (poll_interval_seconds BETWEEN 1 AND 120),
  next_poll_at INTEGER NOT NULL,
  poll_claim TEXT,
  poll_claimed_at INTEGER,
  dispatch_count INTEGER NOT NULL DEFAULT 0 CHECK (dispatch_count >= 0),
  last_outcome TEXT CHECK (
    last_outcome IS NULL
    OR last_outcome IN (
      'authorization-pending', 'slow-down', 'denied', 'expired', 'succeeded', 'failed', 'cancelled'
    )
  ),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK (
    (poll_claim IS NULL AND poll_claimed_at IS NULL)
    OR (poll_claim IS NOT NULL AND poll_claimed_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_event_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  event_id TEXT NOT NULL UNIQUE,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT REFERENCES "user"("id"),
  event_kind TEXT NOT NULL CHECK (event_kind IN ('library', 'activation', 'connection', 'grant', 'approval', 'usage')),
  resource_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  delivered_at INTEGER
);

CREATE TABLE plugin_follow_up_checks (
  monitor_id TEXT NOT NULL REFERENCES plugin_follow_up_monitors(monitor_id),
  check_index INTEGER NOT NULL CHECK (check_index >= 0),
  status TEXT NOT NULL CHECK (status IN ('running', 'quiet', 'woke', 'failed', 'ended')),
  failure_kind TEXT,
  attempts INTEGER NOT NULL DEFAULT 0,
  answers_json TEXT,
  started_at INTEGER NOT NULL,
  finished_at INTEGER, result_digest TEXT,
  PRIMARY KEY (monitor_id, check_index)
) WITHOUT ROWID;

CREATE TABLE plugin_follow_up_monitors (
  monitor_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  connection_id TEXT NOT NULL,
  plugin_definition_id TEXT NOT NULL,
  plugin_version_id TEXT NOT NULL,
  plugin_name TEXT NOT NULL,
  behavior_revision INTEGER NOT NULL CHECK (behavior_revision >= 1),
  follow_up_id TEXT NOT NULL,
  write_invocation_id TEXT NOT NULL,
  write_tool_call_id TEXT NOT NULL,
  write_tool_id TEXT NOT NULL,
  watch_tool_id TEXT NOT NULL,
  watch_arguments_json TEXT NOT NULL,
  judge_json TEXT NOT NULL,
  wake_when TEXT NOT NULL,
  instruction TEXT NOT NULL,
  remember_json TEXT NOT NULL,
  check_offsets_json TEXT NOT NULL,
  next_check_index INTEGER NOT NULL CHECK (next_check_index >= 0),
  next_check_at INTEGER,
  written_at INTEGER NOT NULL,
  stop_at INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'paused', 'archived', 'ended')),
  end_reason TEXT CHECK (end_reason IS NULL OR end_reason IN (
    'completed', 'stopped-after', 'not-found', 'schema-changed', 'owner-stopped', 'setting-off'
  )),
  notice TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, failure_json TEXT,
  UNIQUE (write_tool_call_id, follow_up_id)
) WITHOUT ROWID;

CREATE TABLE plugin_gmail_mailboxes (
  connection_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_connections(connection_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES user(id),
  consent_version INTEGER NOT NULL CHECK(consent_version BETWEEN 1 AND 2147483647),
  connection_revision INTEGER NOT NULL CHECK(connection_revision BETWEEN 1 AND 2147483647),
  plugin_version_id TEXT NOT NULL,
  catalog_digest TEXT NOT NULL CHECK(length(catalog_digest)=64),
  binding_id TEXT NOT NULL CHECK(length(binding_id) BETWEEN 1 AND 64),
  watch_project_digest TEXT NOT NULL CHECK(length(watch_project_digest)=64),
  client_authority_digest TEXT NOT NULL CHECK(length(client_authority_digest)=64),
  mailbox_address TEXT NOT NULL CHECK(length(mailbox_address) BETWEEN 3 AND 320 AND mailbox_address=lower(mailbox_address)),
  watch_generation INTEGER NOT NULL CHECK(watch_generation BETWEEN 1 AND 2147483647),
  confirmed_at INTEGER NOT NULL CHECK(confirmed_at>=0),
  expires_at INTEGER NOT NULL CHECK(expires_at>confirmed_at),
  updated_at INTEGER NOT NULL CHECK(updated_at>=confirmed_at),
  FOREIGN KEY(plugin_version_id,catalog_digest) REFERENCES plugin_version_event_catalogs(plugin_version_id,catalog_digest)
) WITHOUT ROWID;

CREATE TABLE plugin_grant_revision_history (
  grant_id TEXT NOT NULL REFERENCES agent_plugin_grants(grant_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  tools_json TEXT NOT NULL,
  recorded_at INTEGER NOT NULL,
  PRIMARY KEY (grant_id, revision)
) WITHOUT ROWID;

CREATE TABLE plugin_installations (
  installation_id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  plugin_definition_id TEXT NOT NULL REFERENCES plugin_definitions(plugin_definition_id),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  artifact_digest TEXT REFERENCES plugin_artifacts(artifact_digest),
  catalog_snapshot_id TEXT NOT NULL REFERENCES plugin_catalog_snapshots(catalog_snapshot_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'deactivated', 'version-revoked')),
  revision INTEGER NOT NULL DEFAULT 1 CHECK (revision >= 1),
  installed_at INTEGER NOT NULL,
  deactivated_at INTEGER,
  client_operation_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (user_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE "plugin_invocation_attempts" (
  attempt_id TEXT PRIMARY KEY NOT NULL,
  invocation_id TEXT NOT NULL REFERENCES plugin_invocations(invocation_id),
  attempt_number INTEGER NOT NULL CHECK (attempt_number >= 1),
  code_sandbox_id TEXT NOT NULL,
  code_sandbox_generation INTEGER NOT NULL CHECK (code_sandbox_generation >= 1),
  status TEXT NOT NULL CHECK (status IN ('starting', 'running', 'completed', 'failed', 'cancelled', 'timed-out', 'orphaned')),
  started_at INTEGER,
  deadline_at INTEGER NOT NULL,
  finished_at INTEGER,
  UNIQUE (invocation_id, attempt_number)
) WITHOUT ROWID;

CREATE TABLE plugin_invocation_audit (
  audit_id TEXT PRIMARY KEY NOT NULL,
  invocation_id TEXT NOT NULL REFERENCES plugin_invocations(invocation_id),
  tool_call_id TEXT REFERENCES plugin_tool_calls(tool_call_id),
  event_kind TEXT NOT NULL,
  safe_details_json TEXT NOT NULL,
  recorded_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_invocations (
  invocation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  conversation_id TEXT NOT NULL REFERENCES conversation_projections(conversation_id),
  turn_id TEXT NOT NULL,
  native_tool_call_id TEXT NOT NULL,
  admitted_revisions_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN (
    'admitted', 'running', 'awaiting-approval', 'completed', 'failed', 'cancelled'
  )),
  result_json TEXT,
  failure_reason TEXT,
  admitted_at INTEGER NOT NULL,
  completed_at INTEGER, agent_work_id TEXT, logical_operation_id TEXT, logical_request_fingerprint TEXT,
  UNIQUE (agent_id, conversation_id, turn_id, native_tool_call_id)
) WITHOUT ROWID;

CREATE TABLE plugin_machine_approvals (
  approval_id TEXT PRIMARY KEY NOT NULL,
  tool_call_id TEXT NOT NULL UNIQUE REFERENCES plugin_machine_tool_calls(tool_call_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  session_id TEXT NOT NULL,
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  tool_id TEXT NOT NULL,
  app_name TEXT NOT NULL,
  account_label TEXT NOT NULL,
  tool_title TEXT NOT NULL,
  classification TEXT NOT NULL,
  arguments_json TEXT NOT NULL CHECK (json_valid(arguments_json) AND length(arguments_json) <= 65536),
  arguments_digest TEXT NOT NULL CHECK (length(arguments_digest) = 64),
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'denied')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  decided_at INTEGER,
  deciding_user_id TEXT REFERENCES "user"(id),
  decision_client_operation_id TEXT,
  -- Until when a coding agent's apps_call is waiting on this approval; a decision after it is
  -- delivered to the Session as a note, since nobody is waiting for it any more.
  waiting_until INTEGER
, turn_id TEXT, withdrawn_at INTEGER, withdrawn_reason TEXT
  CHECK (withdrawn_reason IS NULL OR withdrawn_reason = 'turn-ended')) WITHOUT ROWID;

CREATE TABLE plugin_machine_connection_access (
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  -- The change that wrote this revision, so a retried change is recognised.
  client_operation_id TEXT NOT NULL,
  updated_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (machine_id, connection_id)
) WITHOUT ROWID;

CREATE TABLE plugin_machine_remote_invocation_facts (
  tool_call_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_machine_tool_calls(tool_call_id),
  latency_millis INTEGER NOT NULL CHECK (latency_millis >= 0),
  outcome TEXT NOT NULL CHECK (outcome IN ('completed', 'failed', 'cancelled')),
  observed_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_machine_tool_audit (
  audit_id TEXT PRIMARY KEY NOT NULL,
  tool_call_id TEXT NOT NULL REFERENCES plugin_machine_tool_calls(tool_call_id),
  event_kind TEXT NOT NULL,
  safe_details_json TEXT NOT NULL CHECK (json_valid(safe_details_json)),
  recorded_at INTEGER NOT NULL
);

CREATE TABLE plugin_machine_tool_calls (
  tool_call_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  machine_id TEXT NOT NULL REFERENCES machines(machine_id),
  session_id TEXT,
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  connection_revision INTEGER NOT NULL CHECK (connection_revision >= 1),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  catalog_snapshot_id TEXT NOT NULL,
  tool_id TEXT NOT NULL,
  arguments_digest TEXT NOT NULL CHECK (length(arguments_digest) = 64),
  state TEXT NOT NULL CHECK (state IN ('prepared', 'dispatching', 'completed', 'uncertain', 'failed')),
  outcome_json TEXT CHECK (outcome_json IS NULL OR json_valid(outcome_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  FOREIGN KEY (catalog_snapshot_id, tool_id) REFERENCES plugin_catalog_tools (catalog_snapshot_id, tool_id)
);

CREATE TABLE plugin_machine_tool_policies (
  machine_id TEXT NOT NULL,
  connection_id TEXT NOT NULL,
  tool_id TEXT NOT NULL CHECK (length(tool_id) BETWEEN 1 AND 200),
  policy TEXT NOT NULL CHECK (policy IN ('allow', 'require-approval', 'block')),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (machine_id, connection_id, tool_id),
  FOREIGN KEY (machine_id, connection_id)
    REFERENCES plugin_machine_connection_access (machine_id, connection_id)
) WITHOUT ROWID;

CREATE TABLE "plugin_marketplaces" (
  marketplace_id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 120),
  visibility TEXT NOT NULL CHECK (visibility IN ('public', 'private')),
  trust_class TEXT NOT NULL CHECK (trust_class IN ('supernala-curated', 'community')),
  status TEXT NOT NULL CHECK (status IN ('active', 'disabled')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  -- Private Marketplaces belong to one User; the public Marketplace belongs to nobody.
  owner_user_id TEXT REFERENCES "user"(id),
  description TEXT NOT NULL DEFAULT '' CHECK (length(description) <= 600),
  CHECK (
    (visibility = 'public' AND owner_user_id IS NULL)
    OR (visibility = 'private' AND owner_user_id IS NOT NULL AND trust_class = 'community')
  )
) WITHOUT ROWID;

CREATE TABLE plugin_normalized_events (
  event_id TEXT PRIMARY KEY NOT NULL CHECK(length(event_id)=64),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES user(id),
  connection_revision INTEGER NOT NULL CHECK(connection_revision BETWEEN 1 AND 2147483647),
  consent_version INTEGER NOT NULL CHECK(consent_version BETWEEN 1 AND 2147483647),
  plugin_version_id TEXT NOT NULL,
  catalog_digest TEXT NOT NULL,
  source_generation INTEGER NOT NULL CHECK(source_generation BETWEEN 1 AND 2147483647),
  payload_digest TEXT NOT NULL CHECK(length(payload_digest)=64),
  payload_json TEXT CHECK(payload_json IS NULL OR (json_valid(payload_json) AND length(CAST(payload_json AS BLOB))<=65536)),
  observed_at INTEGER NOT NULL CHECK(observed_at>=0),
  published_at INTEGER NOT NULL CHECK(published_at>=0),
  expires_at INTEGER NOT NULL CHECK(expires_at>published_at),
  fanout_at INTEGER,
  purged_at INTEGER,
  CHECK((payload_json IS NULL AND purged_at IS NOT NULL) OR (payload_json IS NOT NULL AND purged_at IS NULL)),
  FOREIGN KEY(plugin_version_id,catalog_digest) REFERENCES plugin_version_event_catalogs(plugin_version_id,catalog_digest)
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_apps (
  oauth_app_id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES user(id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  provider_definition_digest TEXT NOT NULL
    REFERENCES plugin_oauth_provider_definitions(provider_definition_digest),
  provider_definition_revision INTEGER NOT NULL CHECK (provider_definition_revision >= 1),
  credential_reference TEXT NOT NULL CHECK (
    length(credential_reference) = 49
    AND substr(credential_reference, 1, 13) = 'plugin-vault:'
    AND substr(credential_reference, 14) NOT GLOB '*[^0-9a-f-]*'
  ),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80),
  token_endpoint_auth_method TEXT NOT NULL CHECK (
    token_endpoint_auth_method IN ('client_secret_post', 'client_secret_basic')
  ),
  status TEXT NOT NULL CHECK (status IN ('active', 'deactivated')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  client_operation_id TEXT NOT NULL CHECK (length(client_operation_id) BETWEEN 1 AND 160),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deactivated_at INTEGER,
  UNIQUE (user_id, client_operation_id),
  UNIQUE (workspace_id, provider_registration_id, name),
  CHECK (
    (status = 'active' AND deactivated_at IS NULL)
    OR (status = 'deactivated' AND deactivated_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_attempts (
  oauth_attempt_id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  activation_id TEXT NOT NULL REFERENCES workspace_plugin_activations(activation_id),
  client_operation_id TEXT NOT NULL,
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  requested_scopes_json TEXT NOT NULL,
  state_hash TEXT NOT NULL UNIQUE CHECK (length(state_hash) = 64),
  pkce_verifier_credential_reference TEXT,
  github_installation_id INTEGER CHECK (github_installation_id >= 1),
  return_path_id TEXT NOT NULL CHECK (length(return_path_id) BETWEEN 1 AND 160),
  status TEXT NOT NULL CHECK (status IN ('pending', 'consumed', 'expired')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  consumed_at INTEGER, actor_user_id TEXT REFERENCES "user"(id),
  UNIQUE (user_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_connection_credentials (
  connection_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_connections(connection_id),
  oauth_attempt_id TEXT NOT NULL UNIQUE REFERENCES plugin_oauth_runtime_attempts(oauth_attempt_id),
  credential_reference TEXT NOT NULL CHECK (
    length(credential_reference) = 49
    AND substr(credential_reference, 1, 13) = 'plugin-vault:'
    AND substr(credential_reference, 14) NOT GLOB '*[^0-9a-f-]*'
  ),
  status TEXT NOT NULL CHECK (status IN ('staged', 'active', 'revoked')),
  lineage INTEGER NOT NULL CHECK (lineage BETWEEN 0 AND 1000000000),
  adoption_operation_id TEXT UNIQUE
    CHECK (adoption_operation_id IS NULL OR length(adoption_operation_id) BETWEEN 1 AND 160),
  adoption_receipt TEXT UNIQUE
    CHECK (adoption_receipt IS NULL OR length(adoption_receipt) BETWEEN 1 AND 240),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  revoked_at INTEGER,
  cleanup_receipt TEXT UNIQUE
    CHECK (cleanup_receipt IS NULL OR length(cleanup_receipt) BETWEEN 1 AND 240),
  CHECK (
    (status = 'staged' AND lineage = 0 AND adoption_operation_id IS NULL
      AND adoption_receipt IS NULL AND revoked_at IS NULL AND cleanup_receipt IS NULL)
    OR
    (status = 'active' AND lineage >= 1 AND adoption_operation_id IS NOT NULL
      AND adoption_receipt IS NOT NULL AND revoked_at IS NULL AND cleanup_receipt IS NULL)
    OR
    (status = 'revoked' AND lineage >= 1 AND adoption_operation_id IS NOT NULL
      AND adoption_receipt IS NOT NULL AND revoked_at IS NOT NULL AND cleanup_receipt IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_provider_definitions (
  provider_definition_digest TEXT PRIMARY KEY NOT NULL
    CHECK (
      length(provider_definition_digest) = 64
      AND provider_definition_digest NOT GLOB '*[^0-9a-f]*'
    ),
  schema_version INTEGER NOT NULL CHECK (schema_version = 1),
  canonical_definition_json TEXT NOT NULL
    CHECK (
      length(CAST(canonical_definition_json AS BLOB)) BETWEEN 1 AND 65536
      AND json_valid(canonical_definition_json)
    ),
  scopes_json TEXT NOT NULL CHECK (json_valid(scopes_json)),
  provider TEXT NOT NULL CHECK (length(provider) BETWEEN 1 AND 200),
  resource_identity TEXT NOT NULL CHECK (length(resource_identity) BETWEEN 1 AND 200),
  display_label_path_present INTEGER NOT NULL CHECK (display_label_path_present = 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  admission_operation_id TEXT NOT NULL UNIQUE
    CHECK (length(admission_operation_id) BETWEEN 1 AND 160),
  admitted_by TEXT NOT NULL CHECK (length(admitted_by) BETWEEN 1 AND 200),
  source_kind TEXT NOT NULL CHECK (source_kind = 'marketplace-release'),
  source_repository TEXT NOT NULL CHECK (length(source_repository) BETWEEN 1 AND 240),
  source_revision TEXT NOT NULL CHECK (length(source_revision) BETWEEN 1 AND 200),
  source_path TEXT NOT NULL CHECK (length(source_path) BETWEEN 1 AND 1000),
  source_content_digest TEXT NOT NULL
    CHECK (
      length(source_content_digest) = 64
      AND source_content_digest NOT GLOB '*[^0-9a-f]*'
    ),
  reviewed_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  revoked_at INTEGER,
  revocation_operation_id TEXT UNIQUE
    CHECK (
      revocation_operation_id IS NULL
      OR length(revocation_operation_id) BETWEEN 1 AND 160
    ),
  revoked_by TEXT CHECK (revoked_by IS NULL OR length(revoked_by) BETWEEN 1 AND 200),
  revocation_reason TEXT
    CHECK (revocation_reason IS NULL OR length(revocation_reason) BETWEEN 1 AND 160),
  CHECK (
    (status = 'active'
      AND revision = 1
      AND revoked_at IS NULL
      AND revocation_operation_id IS NULL
      AND revoked_by IS NULL
      AND revocation_reason IS NULL)
    OR
    (status = 'revoked'
      AND revision = 2
      AND revoked_at IS NOT NULL
      AND revocation_operation_id IS NOT NULL
      AND revoked_by IS NOT NULL
      AND revocation_reason IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_refresh_operations (
  refresh_operation_id TEXT PRIMARY KEY NOT NULL CHECK (length(refresh_operation_id) BETWEEN 1 AND 160),
  connection_id TEXT NOT NULL REFERENCES plugin_oauth_connection_credentials(connection_id),
  expected_lineage INTEGER NOT NULL CHECK (expected_lineage >= 1),
  resulting_lineage INTEGER NOT NULL CHECK (resulting_lineage = expected_lineage + 1),
  phase TEXT NOT NULL CHECK (phase IN (
    'dispatching', 'possibly-dispatched', 'response-received', 'credential-staged',
    'credential-adopted', 'committed', 'invalid-grant', 'failed'
  )),
  staged_credential_reference TEXT,
  adoption_operation_id TEXT UNIQUE
    CHECK (adoption_operation_id IS NULL OR length(adoption_operation_id) BETWEEN 1 AND 160),
  adoption_receipt TEXT UNIQUE
    CHECK (adoption_receipt IS NULL OR length(adoption_receipt) BETWEEN 1 AND 240),
  failure_reason TEXT CHECK (failure_reason IS NULL OR length(failure_reason) BETWEEN 1 AND 160),
  claimed_at INTEGER NOT NULL,
  dispatch_completed_at INTEGER,
  completed_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (connection_id, expected_lineage),
  CHECK (
    (phase IN ('credential-staged', 'credential-adopted', 'committed')
      AND staged_credential_reference IS NOT NULL)
    OR phase NOT IN ('credential-staged', 'credential-adopted', 'committed')
  ),
  CHECK (
    (phase IN ('credential-adopted', 'committed')
      AND adoption_operation_id IS NOT NULL AND adoption_receipt IS NOT NULL)
    OR phase NOT IN ('credential-adopted', 'committed')
  ),
  CHECK (
    (phase IN ('possibly-dispatched', 'invalid-grant', 'failed') AND failure_reason IS NOT NULL)
    OR (phase NOT IN ('possibly-dispatched', 'invalid-grant', 'failed') AND failure_reason IS NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_registration_material_sources (
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  source_revision INTEGER NOT NULL CHECK (source_revision >= 1),
  oauth_authority_revision INTEGER NOT NULL CHECK (oauth_authority_revision >= 1),
  provider_definition_digest TEXT NOT NULL
    REFERENCES plugin_oauth_provider_definitions(provider_definition_digest),
  provider_definition_revision INTEGER NOT NULL CHECK (provider_definition_revision >= 1),
  source_kind TEXT NOT NULL CHECK (source_kind = 'deployment-environment'),
  material_version TEXT NOT NULL CHECK (
    length(material_version) BETWEEN 1 AND 128
    AND material_version GLOB '[A-Za-z0-9]*'
    AND material_version NOT GLOB '*[^A-Za-z0-9._-]*'
  ),
  declaration_id TEXT NOT NULL CHECK (
    length(declaration_id) BETWEEN 1 AND 160
    AND declaration_id GLOB '[A-Za-z0-9]*'
    AND declaration_id NOT GLOB '*[^A-Za-z0-9._:-]*'
  ),
  token_endpoint_auth_method TEXT NOT NULL CHECK (
    token_endpoint_auth_method IN ('client_secret_post', 'client_secret_basic', 'none')
  ),
  deployment_revision TEXT NOT NULL CHECK (length(deployment_revision) BETWEEN 1 AND 200),
  status TEXT NOT NULL CHECK (status IN ('active', 'retired')),
  attestation_operation_id TEXT NOT NULL UNIQUE CHECK (length(attestation_operation_id) BETWEEN 1 AND 160),
  attested_by TEXT NOT NULL CHECK (length(attested_by) BETWEEN 1 AND 200),
  attested_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  retired_at INTEGER,
  retirement_reason TEXT CHECK (retirement_reason IS NULL OR length(retirement_reason) BETWEEN 1 AND 160), material_origin TEXT NOT NULL DEFAULT 'deployment-environment'
    CHECK (material_origin IN (
      'deployment-environment', 'dynamic-registration', 'client-id-metadata-document'
    )),
  PRIMARY KEY (provider_registration_id, source_revision),
  UNIQUE (provider_registration_id, material_version),
  UNIQUE (provider_registration_id, declaration_id),
  CHECK (
    (status = 'active' AND retired_at IS NULL AND retirement_reason IS NULL)
    OR (status = 'retired' AND retired_at IS NOT NULL AND retirement_reason IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_oauth_revocation_operations (
  revocation_operation_id TEXT PRIMARY KEY NOT NULL
    CHECK (length(revocation_operation_id) BETWEEN 1 AND 160),
  connection_id TEXT NOT NULL UNIQUE REFERENCES plugin_oauth_connection_credentials(connection_id),
  expected_connection_revision INTEGER NOT NULL CHECK (expected_connection_revision >= 1),
  credential_lineage INTEGER NOT NULL CHECK (credential_lineage >= 1),
  selected_token TEXT NOT NULL CHECK (selected_token IN ('refresh-token', 'access-token', 'none')),
  phase TEXT NOT NULL CHECK (phase IN (
    'local-disconnected', 'dispatching', 'possibly-dispatched', 'accepted', 'failed', 'cleaned'
  )),
  observed_outcome TEXT CHECK (observed_outcome IS NULL OR observed_outcome IN (
    'not-configured', 'accepted', 'failed', 'possibly-dispatched'
  )),
  failure_reason TEXT CHECK (failure_reason IS NULL OR length(failure_reason) BETWEEN 1 AND 160),
  cleanup_receipt TEXT UNIQUE
    CHECK (cleanup_receipt IS NULL OR length(cleanup_receipt) BETWEEN 1 AND 240),
  locally_disconnected_at INTEGER NOT NULL,
  dispatch_claimed_at INTEGER,
  dispatch_completed_at INTEGER,
  cleaned_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK (
    (phase = 'cleaned' AND observed_outcome IS NOT NULL
      AND cleanup_receipt IS NOT NULL AND cleaned_at IS NOT NULL)
    OR phase <> 'cleaned'
  )
) WITHOUT ROWID;

CREATE TABLE "plugin_oauth_runtime_attempts" (
  oauth_attempt_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_oauth_attempts(oauth_attempt_id),
  session_binding_digest TEXT NOT NULL CHECK (
    length(session_binding_digest) = 64 AND session_binding_digest NOT GLOB '*[^0-9a-f]*'
  ),
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  provider_definition_digest TEXT NOT NULL
    REFERENCES plugin_oauth_provider_definitions(provider_definition_digest),
  provider_definition_revision INTEGER NOT NULL CHECK (provider_definition_revision >= 1),
  provider_registration_authority_revision INTEGER NOT NULL CHECK (
    provider_registration_authority_revision >= 1
  ),
  material_source_revision INTEGER NOT NULL CHECK (material_source_revision >= 1),
  material_version TEXT NOT NULL CHECK (length(material_version) BETWEEN 1 AND 128),
  declaration_id TEXT NOT NULL CHECK (length(declaration_id) BETWEEN 1 AND 160),
  deployment_revision TEXT NOT NULL CHECK (length(deployment_revision) BETWEEN 1 AND 200),
  token_endpoint_auth_method TEXT NOT NULL CHECK (
    token_endpoint_auth_method IN ('client_secret_post', 'client_secret_basic', 'none')
  ),
  requested_scopes_json TEXT NOT NULL CHECK (json_valid(requested_scopes_json)),
  callback_url TEXT NOT NULL CHECK (length(callback_url) BETWEEN 1 AND 2048),
  phase TEXT NOT NULL CHECK (phase IN (
    'pending', 'exchange-dispatching', 'exchange-possibly-dispatched', 'exchange-succeeded',
    'credential-staged', 'projection-dispatching', 'projection-possibly-dispatched',
    'projection-succeeded', 'validating', 'credential-adopted', 'ready', 'failed', 'expired'
  )),
  exchange_claimed_at INTEGER,
  exchange_completed_at INTEGER,
  projection_claimed_at INTEGER,
  projection_completed_at INTEGER,
  staged_credential_reference TEXT CHECK (
    staged_credential_reference IS NULL OR (
      length(staged_credential_reference) = 49
      AND substr(staged_credential_reference, 1, 13) = 'plugin-vault:'
      AND substr(staged_credential_reference, 14) NOT GLOB '*[^0-9a-f-]*'
    )
  ),
  connection_id TEXT REFERENCES plugin_connections(connection_id) DEFERRABLE INITIALLY DEFERRED,
  provider_account_subject TEXT CHECK (
    provider_account_subject IS NULL OR length(provider_account_subject) BETWEEN 1 AND 300
  ),
  display_label TEXT CHECK (display_label IS NULL OR length(display_label) BETWEEN 1 AND 160),
  subject_stability TEXT CHECK (
    subject_stability IS NULL OR subject_stability IN ('stable', 'mutable')
  ),
  adoption_operation_id TEXT CHECK (
    adoption_operation_id IS NULL OR length(adoption_operation_id) BETWEEN 1 AND 160
  ),
  adoption_receipt TEXT CHECK (
    adoption_receipt IS NULL OR length(adoption_receipt) BETWEEN 1 AND 240
  ),
  credential_lineage INTEGER CHECK (credential_lineage IS NULL OR credential_lineage >= 1),
  failure_reason TEXT CHECK (failure_reason IS NULL OR length(failure_reason) BETWEEN 1 AND 160),
  oauth_app_id TEXT REFERENCES plugin_oauth_apps(oauth_app_id),
  oauth_app_revision INTEGER CHECK (oauth_app_revision IS NULL OR oauth_app_revision >= 1),
  oauth_app_credential_reference TEXT CHECK (
    oauth_app_credential_reference IS NULL OR (
      length(oauth_app_credential_reference) = 49
      AND substr(oauth_app_credential_reference, 1, 13) = 'plugin-vault:'
      AND substr(oauth_app_credential_reference, 14) NOT GLOB '*[^0-9a-f-]*'
    )
  ),
  dynamic_client_credential_reference TEXT CHECK (
    dynamic_client_credential_reference IS NULL OR (
      length(dynamic_client_credential_reference) = 49
      AND substr(dynamic_client_credential_reference, 1, 13) = 'plugin-vault:'
      AND substr(dynamic_client_credential_reference, 14) NOT GLOB '*[^0-9a-f-]*'
    )
  ),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK ((oauth_app_id IS NULL AND oauth_app_revision IS NULL
      AND oauth_app_credential_reference IS NULL)
    OR (oauth_app_id IS NOT NULL AND oauth_app_revision IS NOT NULL
      AND oauth_app_credential_reference IS NOT NULL)),
  CHECK ((phase = 'failed' AND failure_reason IS NOT NULL)
    OR (phase <> 'failed' AND failure_reason IS NULL)),
  CHECK ((phase IN ('credential-staged', 'projection-dispatching',
      'projection-possibly-dispatched', 'projection-succeeded', 'validating',
      'credential-adopted', 'ready') AND staged_credential_reference IS NOT NULL)
    OR phase NOT IN ('credential-staged', 'projection-dispatching',
      'projection-possibly-dispatched', 'projection-succeeded', 'validating',
      'credential-adopted', 'ready')),
  CHECK ((phase IN ('projection-succeeded', 'validating', 'credential-adopted', 'ready')
      AND provider_account_subject IS NOT NULL AND display_label IS NOT NULL
      AND subject_stability IS NOT NULL)
    OR phase NOT IN ('projection-succeeded', 'validating', 'credential-adopted', 'ready')),
  CHECK ((phase IN ('credential-adopted', 'ready') AND connection_id IS NOT NULL
      AND adoption_operation_id IS NOT NULL AND adoption_receipt IS NOT NULL
      AND credential_lineage = 1)
    OR phase NOT IN ('credential-adopted', 'ready'))
) WITHOUT ROWID;

CREATE TABLE plugin_owner_fix_wakes (
  connection_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  lease_until INTEGER NOT NULL,
  woke_at INTEGER NOT NULL,
  PRIMARY KEY (connection_id, kind)
) WITHOUT ROWID;

CREATE TABLE plugin_proactive_settings (
  workspace_id TEXT NOT NULL,
  plugin_definition_id TEXT NOT NULL,
  follow_ups TEXT NOT NULL CHECK (follow_ups IN ('on', 'off', 'failures-only')),
  updated_by_user_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL, watch_sources INTEGER NOT NULL DEFAULT 1
  CHECK (watch_sources IN (0, 1)),
  PRIMARY KEY (workspace_id, plugin_definition_id)
) WITHOUT ROWID;

CREATE TABLE "plugin_publication_intents" (
  publication_intent_id TEXT PRIMARY KEY NOT NULL,
  plugin_version_id TEXT NOT NULL UNIQUE REFERENCES plugin_versions(plugin_version_id),
  artifact_digest TEXT REFERENCES plugin_artifacts(artifact_digest),
  status TEXT NOT NULL CHECK (status IN ('pending', 'artifact-verified', 'published', 'failed')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  available_at INTEGER NOT NULL,
  last_failure_reason TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
, provider_registration_material_source_revision INTEGER
    CHECK (provider_registration_material_source_revision IS NULL
      OR provider_registration_material_source_revision >= 1)) WITHOUT ROWID;

CREATE TABLE plugin_remote_invocation_facts (
  tool_call_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_tool_calls(tool_call_id),
  invocation_id TEXT NOT NULL REFERENCES plugin_invocations(invocation_id),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  latency_millis INTEGER NOT NULL CHECK (latency_millis >= 0),
  outcome TEXT NOT NULL CHECK (outcome IN ('completed', 'failed', 'cancelled', 'uncertain')),
  observed_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE plugin_result_actions (
  action_id TEXT PRIMARY KEY NOT NULL,
  completed_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  purged_at INTEGER
);

CREATE TABLE plugin_result_files (
  action_id TEXT NOT NULL,
  revision TEXT NOT NULL,
  source_kind TEXT NOT NULL CHECK (source_kind IN ('action', 'program')),
  approval_id TEXT,
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  plugin_name TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'published')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  result_bytes INTEGER NOT NULL,
  result_sha256 TEXT NOT NULL,
  content_bytes INTEGER NOT NULL,
  content_sha256 TEXT NOT NULL,
  metadata_bytes INTEGER,
  metadata_sha256 TEXT,
  PRIMARY KEY (action_id, revision)
);

CREATE TABLE plugin_service_event_deliveries (
  delivery_id TEXT PRIMARY KEY NOT NULL CHECK(length(delivery_id)=64),
  event_id TEXT NOT NULL REFERENCES plugin_normalized_events(event_id),
  subscription_id TEXT NOT NULL REFERENCES plugin_service_event_subscriptions(subscription_id),
  subscription_version INTEGER NOT NULL CHECK(subscription_version BETWEEN 1 AND 2147483647),
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  activation_epoch INTEGER CHECK(activation_epoch BETWEEN 0 AND 2147483647),
  state TEXT NOT NULL CHECK(state IN ('queued','delivering','admitted','skipped','cancelled','expired','reconciliation-required')),
  reason TEXT CHECK(reason IN ('paused','archived','budget','subscription-changed','source-unavailable','activation-changed','target-unavailable','admission-denied','expired','admission-unknown')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts BETWEEN 0 AND 20),
  lease_version INTEGER NOT NULL DEFAULT 0 CHECK(lease_version BETWEEN 0 AND 2147483647),
  lease_until INTEGER,
  next_attempt_at INTEGER NOT NULL CHECK(next_attempt_at>=0),
  invocation_id TEXT,
  created_at INTEGER NOT NULL CHECK(created_at>=0),
  updated_at INTEGER NOT NULL CHECK(updated_at>=created_at),
  UNIQUE(event_id,subscription_id),
  CHECK((state='admitted' AND invocation_id IS NOT NULL) OR (state<>'admitted' AND invocation_id IS NULL)),
  CHECK((state='delivering' AND lease_until IS NOT NULL) OR (state<>'delivering' AND lease_until IS NULL)),
  CHECK((state IN ('skipped','cancelled','expired','reconciliation-required') AND reason IS NOT NULL) OR (state NOT IN ('skipped','cancelled','expired','reconciliation-required') AND reason IS NULL))
) WITHOUT ROWID;

CREATE TABLE plugin_service_event_subscription_operations (
  subscription_id TEXT NOT NULL REFERENCES plugin_service_event_subscriptions(subscription_id),
  operation_id TEXT NOT NULL,
  request_digest TEXT NOT NULL CHECK (length(request_digest) = 64),
  applied_version INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (subscription_id, operation_id),
  FOREIGN KEY (subscription_id, applied_version)
    REFERENCES plugin_service_event_subscription_versions(subscription_id, subscription_version)
) WITHOUT ROWID;

CREATE TABLE plugin_service_event_subscription_versions (
  subscription_id TEXT NOT NULL REFERENCES plugin_service_event_subscriptions(subscription_id),
  subscription_version INTEGER NOT NULL CHECK (subscription_version BETWEEN 1 AND 2147483647),
  canonical_subscription_json TEXT NOT NULL CHECK (
    json_valid(canonical_subscription_json)
    AND length(CAST(canonical_subscription_json AS BLOB)) <= 16384
    AND COALESCE(json_extract(canonical_subscription_json, '$.id') = subscription_id, 0)
    AND COALESCE(json_extract(canonical_subscription_json, '$.version') = subscription_version, 0)
  ),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (subscription_id, subscription_version)
) WITHOUT ROWID;

CREATE TABLE plugin_service_event_subscriptions (
  subscription_id TEXT PRIMARY KEY NOT NULL CHECK (length(subscription_id) = 64),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES user(id),
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  trigger_index INTEGER NOT NULL CHECK (trigger_index BETWEEN 0 AND 7),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  connection_revision INTEGER NOT NULL CHECK (connection_revision BETWEEN 1 AND 2147483647),
  plugin_version_id TEXT NOT NULL,
  catalog_digest TEXT NOT NULL,
  event_name TEXT NOT NULL CHECK (event_name = 'gmail.message.added'),
  reviewed_service_revision_id TEXT NOT NULL,
  subscription_version INTEGER NOT NULL CHECK (subscription_version BETWEEN 1 AND 2147483647),
  desired_state TEXT NOT NULL CHECK (desired_state IN ('active', 'paused', 'revoked')),
  state_digest TEXT NOT NULL CHECK (length(state_digest) = 64),
  created_at INTEGER NOT NULL CHECK (created_at >= 0),
  updated_at INTEGER NOT NULL CHECK (updated_at >= created_at),
  UNIQUE (service_id, trigger_index),
  FOREIGN KEY (plugin_version_id, catalog_digest)
    REFERENCES plugin_version_event_catalogs(plugin_version_id, catalog_digest)
) WITHOUT ROWID;

CREATE TABLE plugin_service_remote_invocation_facts (
  tool_call_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_service_tool_calls(tool_call_id),
  latency_millis INTEGER NOT NULL CHECK(latency_millis>=0),
  outcome TEXT NOT NULL CHECK(outcome IN ('completed','failed','cancelled')),
  observed_at INTEGER NOT NULL
);

CREATE TABLE plugin_service_tool_audit (
  audit_id TEXT PRIMARY KEY NOT NULL,
  tool_call_id TEXT NOT NULL REFERENCES plugin_service_tool_calls(tool_call_id),
  event_kind TEXT NOT NULL,
  safe_details_json TEXT NOT NULL CHECK(json_valid(safe_details_json)),
  recorded_at INTEGER NOT NULL
);

CREATE TABLE plugin_service_tool_bindings (
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  revision_id TEXT NOT NULL,
  alias TEXT NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES "user"(id),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  connection_revision INTEGER NOT NULL CHECK(connection_revision >= 1),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  activation_id TEXT NOT NULL REFERENCES workspace_plugin_activations(activation_id),
  activation_revision INTEGER NOT NULL CHECK(activation_revision >= 1),
  installation_id TEXT NOT NULL REFERENCES plugin_installations(installation_id),
  installation_revision INTEGER NOT NULL CHECK(installation_revision >= 1),
  catalog_snapshot_id TEXT NOT NULL REFERENCES plugin_catalog_snapshots(catalog_snapshot_id),
  tool_id TEXT NOT NULL,
  mcp_name TEXT NOT NULL,
  input_schema_json TEXT NOT NULL CHECK(json_valid(input_schema_json)),
  maximum_output_bytes INTEGER NOT NULL CHECK(maximum_output_bytes BETWEEN 1 AND 1048576),
  source_fingerprint TEXT NOT NULL CHECK(length(source_fingerprint) = 64),
  reviewed_at INTEGER NOT NULL CHECK(reviewed_at >= 0),
  PRIMARY KEY(service_id, revision_id, alias),
  FOREIGN KEY(catalog_snapshot_id,tool_id) REFERENCES plugin_catalog_tools(catalog_snapshot_id,tool_id)
) WITHOUT ROWID;

CREATE TABLE plugin_service_tool_calls (
  tool_call_id TEXT PRIMARY KEY NOT NULL,
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  revision_id TEXT NOT NULL,
  alias TEXT NOT NULL,
  source_invocation_id TEXT NOT NULL,
  call_index INTEGER NOT NULL CHECK(call_index BETWEEN 0 AND 127),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  catalog_snapshot_id TEXT NOT NULL,
  tool_id TEXT NOT NULL,
  call_fingerprint TEXT NOT NULL CHECK(length(call_fingerprint)=64),
  source_fingerprint TEXT NOT NULL CHECK(length(source_fingerprint)=64),
  generation INTEGER NOT NULL CHECK(generation BETWEEN 1 AND 2147483647),
  deadline_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  state TEXT NOT NULL CHECK(state IN ('prepared','dispatching','completed','uncertain','failed')),
  UNIQUE(service_id,source_invocation_id,call_index),
  FOREIGN KEY(service_id,revision_id,alias) REFERENCES plugin_service_tool_bindings(service_id,revision_id,alias),
  FOREIGN KEY(catalog_snapshot_id,tool_id) REFERENCES plugin_catalog_tools(catalog_snapshot_id,tool_id)
);

CREATE TABLE plugin_setup_guides (
  plugin_definition_id TEXT NOT NULL REFERENCES plugin_definitions(plugin_definition_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  markdown TEXT NOT NULL CHECK (length(markdown) BETWEEN 1 AND 16000),
  content_sha256 TEXT NOT NULL CHECK (length(content_sha256) = 64),
  published_at INTEGER NOT NULL,
  PRIMARY KEY (plugin_definition_id, revision)
) WITHOUT ROWID;

CREATE TABLE plugin_terminal_turns (
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  turn_id TEXT NOT NULL,
  completed_at INTEGER NOT NULL,
  PRIMARY KEY (agent_id, conversation_id, turn_id)
) WITHOUT ROWID;

CREATE TABLE plugin_tool_calls (
  tool_call_id TEXT PRIMARY KEY NOT NULL,
  invocation_id TEXT NOT NULL REFERENCES plugin_invocations(invocation_id),
  ordinal INTEGER NOT NULL CHECK (ordinal >= 0),
  plugin_version_id TEXT NOT NULL REFERENCES plugin_versions(plugin_version_id),
  activation_id TEXT NOT NULL REFERENCES workspace_plugin_activations(activation_id),
  activation_revision INTEGER NOT NULL CHECK (activation_revision >= 1),
  installation_id TEXT NOT NULL REFERENCES plugin_installations(installation_id),
  installation_revision INTEGER NOT NULL CHECK (installation_revision >= 1),
  catalog_snapshot_id TEXT NOT NULL REFERENCES plugin_catalog_snapshots(catalog_snapshot_id),
  config_schema_id TEXT NOT NULL REFERENCES plugin_config_schemas(config_schema_id),
  config_schema_revision INTEGER NOT NULL CHECK (config_schema_revision >= 1),
  provider_registration_id TEXT REFERENCES provider_registrations(provider_registration_id),
  provider_registration_revision INTEGER CHECK (provider_registration_revision >= 1),
  endpoint_registration_id TEXT REFERENCES remote_mcp_endpoint_registrations(endpoint_registration_id),
  endpoint_registration_revision INTEGER CHECK (endpoint_registration_revision >= 1),
  connection_id TEXT NOT NULL REFERENCES plugin_connections(connection_id),
  connection_revision INTEGER NOT NULL CHECK (connection_revision >= 1),
  grant_id TEXT NOT NULL REFERENCES agent_plugin_grants(grant_id),
  grant_revision INTEGER NOT NULL CHECK (grant_revision >= 1),
  tool_id TEXT NOT NULL,
  policy TEXT NOT NULL CHECK (policy IN ('allow', 'require-approval', 'block')),
  policy_revision INTEGER NOT NULL CHECK (policy_revision >= 1),
  arguments_json TEXT NOT NULL,
  arguments_digest TEXT NOT NULL CHECK (length(arguments_digest) = 64),
  dispatch_status TEXT NOT NULL CHECK (dispatch_status IN (
    'reserved', 'approval-required', 'dispatching', 'completed', 'failed', 'cancelled', 'uncertain'
  )),
  outcome_json TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, runtime_tool_definition_json TEXT
  CHECK (runtime_tool_definition_json IS NULL OR
    (json_valid(runtime_tool_definition_json) AND length(runtime_tool_definition_json) <= 65536)), dispatch_heartbeat_at INTEGER,
  UNIQUE (invocation_id, ordinal)
) WITHOUT ROWID;

CREATE TABLE plugin_tool_policies (
  grant_id TEXT NOT NULL REFERENCES agent_plugin_grants(grant_id),
  tool_id TEXT NOT NULL,
  policy TEXT NOT NULL CHECK (policy IN ('allow', 'require-approval', 'block')),
  policy_revision INTEGER NOT NULL CHECK (policy_revision >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (grant_id, tool_id)
) WITHOUT ROWID;

CREATE TABLE plugin_usage_daily (
  usage_date TEXT NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL DEFAULT '',
  plugin_version_id TEXT NOT NULL DEFAULT '',
  sandbox_kind TEXT NOT NULL CHECK (sandbox_kind IN ('executor', 'plugin-host')),
  purpose TEXT NOT NULL,
  outcome TEXT NOT NULL,
  measurement_quality TEXT NOT NULL,
  sandbox_duration_millis INTEGER NOT NULL CHECK (sandbox_duration_millis >= 0),
  attempt_count INTEGER NOT NULL CHECK (attempt_count >= 0),
  PRIMARY KEY (
    usage_date,
    workspace_id,
    agent_id,
    plugin_version_id,
    sandbox_kind,
    purpose,
    outcome,
    measurement_quality
  )
) WITHOUT ROWID;

CREATE TABLE plugin_usage_events (
  usage_event_id TEXT PRIMARY KEY NOT NULL,
  event_kind TEXT NOT NULL CHECK (event_kind IN ('started', 'stopped', 'destroyed', 'start-failed', 'reconciled')),
  sandbox_kind TEXT NOT NULL CHECK (sandbox_kind IN ('executor', 'plugin-host')),
  purpose TEXT NOT NULL CHECK (purpose IN ('invocation', 'approved-write', 'connection-validation', 'catalog-validation')),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT REFERENCES agent_profiles(agent_id),
  invocation_id TEXT REFERENCES plugin_invocations(invocation_id),
  attempt_id TEXT NOT NULL,
  plugin_version_id TEXT REFERENCES plugin_versions(plugin_version_id),
  connection_id TEXT REFERENCES plugin_connections(connection_id),
  sandbox_generation INTEGER NOT NULL CHECK (sandbox_generation >= 1),
  observed_at INTEGER NOT NULL,
  termination_reason TEXT,
  measurement_quality TEXT NOT NULL CHECK (measurement_quality IN ('confirmed', 'reconciled', 'upper-bound', 'uncertain'))
, service_tool_call_id TEXT REFERENCES plugin_service_tool_calls(tool_call_id), machine_tool_call_id TEXT REFERENCES plugin_machine_tool_calls(tool_call_id)) WITHOUT ROWID;

CREATE TABLE plugin_usage_intervals (
  attempt_id TEXT NOT NULL,
  sandbox_kind TEXT NOT NULL CHECK (sandbox_kind IN ('executor', 'plugin-host')),
  sandbox_generation INTEGER NOT NULL CHECK (sandbox_generation >= 1),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT REFERENCES agent_profiles(agent_id),
  plugin_version_id TEXT REFERENCES plugin_versions(plugin_version_id),
  purpose TEXT NOT NULL,
  started_at INTEGER NOT NULL,
  ended_at INTEGER,
  sandbox_duration_millis INTEGER CHECK (sandbox_duration_millis >= 0),
  measurement_quality TEXT NOT NULL CHECK (measurement_quality IN ('confirmed', 'reconciled', 'upper-bound', 'uncertain')),
  outcome TEXT NOT NULL CHECK (outcome IN ('active', 'completed', 'failed', 'cancelled', 'uncertain')), service_tool_call_id TEXT REFERENCES plugin_service_tool_calls(tool_call_id), machine_tool_call_id TEXT REFERENCES plugin_machine_tool_calls(tool_call_id),
  PRIMARY KEY (attempt_id, sandbox_kind, sandbox_generation)
) WITHOUT ROWID;

CREATE TABLE plugin_usage_invalidation_publications (
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  published_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE plugin_usage_rollups (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  sandbox_duration_millis INTEGER NOT NULL DEFAULT 0,
  executor_duration_millis INTEGER NOT NULL DEFAULT 0,
  plugin_host_duration_millis INTEGER NOT NULL DEFAULT 0,
  attempt_count INTEGER NOT NULL DEFAULT 0,
  completed_count INTEGER NOT NULL DEFAULT 0,
  failed_count INTEGER NOT NULL DEFAULT 0,
  cancelled_count INTEGER NOT NULL DEFAULT 0,
  uncertain_interval_count INTEGER NOT NULL DEFAULT 0,
  remote_invocation_count INTEGER NOT NULL DEFAULT 0
) WITHOUT ROWID;

CREATE TABLE plugin_user_event_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL
, change_kind TEXT NOT NULL DEFAULT 'all'
CHECK (change_kind IN ('all', 'installation', 'activation', 'connection', 'grant', 'approval', 'usage')));

CREATE TABLE plugin_version_event_catalogs (
  plugin_version_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_versions(plugin_version_id),
  reviewed_manifest_digest TEXT NOT NULL CHECK (
    length(reviewed_manifest_digest) = 64 AND reviewed_manifest_digest NOT GLOB '*[^0-9a-f]*'
  ),
  catalog_digest TEXT NOT NULL CHECK (
    length(catalog_digest) = 64 AND catalog_digest NOT GLOB '*[^0-9a-f]*'
  ),
  canonical_catalog_json TEXT NOT NULL CHECK (
    length(CAST(canonical_catalog_json AS BLOB)) BETWEEN 1 AND 16384
    AND json_valid(canonical_catalog_json)
    AND COALESCE(
      json_type(canonical_catalog_json, '$.pluginVersionId') = 'text'
      AND json_extract(canonical_catalog_json, '$.pluginVersionId') = plugin_version_id
      AND json_type(canonical_catalog_json, '$.events') = 'array'
      AND json_array_length(canonical_catalog_json, '$.events') BETWEEN 1 AND 16,
      0
    )
  ),
  reviewed_at INTEGER NOT NULL CHECK (reviewed_at >= 0),
  UNIQUE (plugin_version_id, catalog_digest)
) WITHOUT ROWID;

CREATE TABLE "plugin_versions" (
  plugin_version_id TEXT PRIMARY KEY NOT NULL,
  plugin_definition_id TEXT NOT NULL REFERENCES plugin_definitions(plugin_definition_id),
  semantic_version TEXT NOT NULL,
  manifest_digest TEXT NOT NULL CHECK (length(manifest_digest) = 64),
  catalog_snapshot_id TEXT NOT NULL REFERENCES plugin_catalog_snapshots(catalog_snapshot_id),
  config_schema_id TEXT NOT NULL REFERENCES plugin_config_schemas(config_schema_id),
  runtime_kind TEXT NOT NULL CHECK (runtime_kind IN ('managed-package', 'managed-remote-mcp', 'managed-openapi')),
  artifact_digest TEXT REFERENCES plugin_artifacts(artifact_digest),
  package_entrypoint TEXT,
  package_node_version TEXT,
  endpoint_registration_id TEXT REFERENCES remote_mcp_endpoint_registrations(endpoint_registration_id),
  provider_registration_id TEXT REFERENCES provider_registrations(provider_registration_id),
  authentication_kind TEXT NOT NULL CHECK (authentication_kind IN ('none', 'oauth', 'github-app')),
  requested_scopes_json TEXT NOT NULL,
  allowed_hosts_json TEXT NOT NULL,
  license TEXT NOT NULL,
  provenance_json TEXT NOT NULL,
  privacy_policy_url TEXT,
  release_date INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('publishing', 'published', 'revoked')),
  review_status TEXT NOT NULL CHECK (review_status IN ('pending', 'approved', 'rejected')),
  published_at INTEGER,
  revoked_at INTEGER,
  created_at INTEGER NOT NULL,
  provider_registration_authority_revision INTEGER CHECK (
    provider_registration_authority_revision IS NULL OR provider_registration_authority_revision >= 1),
  provider_definition_digest TEXT REFERENCES plugin_oauth_provider_definitions(provider_definition_digest),
  provider_definition_revision INTEGER CHECK (provider_definition_revision IS NULL OR provider_definition_revision >= 1),
  auth_profile TEXT CHECK (auth_profile IS NULL OR auth_profile IN ('workspace-oauth', 'mcp-oauth', 'api-key', 'device-oauth')),
  auth_definition_digest TEXT REFERENCES plugin_auth_strategy_definitions(auth_definition_digest),
  auth_definition_revision INTEGER CHECK (auth_definition_revision IS NULL OR auth_definition_revision >= 1),
  UNIQUE (plugin_definition_id, semantic_version),
  CHECK (
    (runtime_kind = 'managed-package' AND artifact_digest IS NOT NULL
      AND package_entrypoint IS NOT NULL AND package_node_version = '22.x'
      AND endpoint_registration_id IS NULL)
    OR (runtime_kind = 'managed-remote-mcp' AND artifact_digest IS NULL
      AND package_entrypoint IS NULL AND package_node_version IS NULL
      AND endpoint_registration_id IS NOT NULL AND provider_registration_id IS NOT NULL)
    OR (runtime_kind = 'managed-openapi' AND artifact_digest IS NOT NULL
      AND manifest_digest = artifact_digest
      AND package_entrypoint IS NULL AND package_node_version IS NULL
      AND endpoint_registration_id IS NULL AND provider_registration_id IS NOT NULL
      AND authentication_kind = 'none' AND auth_profile IS NOT NULL AND auth_profile = 'api-key'
      AND auth_definition_digest IS NOT NULL AND auth_definition_revision IS NOT NULL)
  ),
  CHECK (
    (status = 'publishing' AND published_at IS NULL AND revoked_at IS NULL)
    OR (status = 'published' AND review_status = 'approved' AND published_at IS NOT NULL AND revoked_at IS NULL)
    OR (status = 'revoked' AND published_at IS NOT NULL AND revoked_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE plugin_work_approvals (
  approval_id TEXT PRIMARY KEY NOT NULL REFERENCES plugin_approvals(approval_id),
  work_id TEXT NOT NULL
, protocol TEXT NOT NULL DEFAULT 'legacy'
  CHECK (protocol IN ('legacy', 'agent-work-v1'))) WITHOUT ROWID;

CREATE TABLE portal_artifact_publications (
  revision_id TEXT PRIMARY KEY NOT NULL REFERENCES artifact_revisions(revision_id),
  home_workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_identity TEXT NOT NULL,
  descriptor_json TEXT NOT NULL CHECK(json_valid(descriptor_json)),
  status TEXT NOT NULL CHECK(status IN ('preparing', 'active'))
) WITHOUT ROWID;

CREATE TABLE portal_canonical_mutation_intents (
  home_workspace_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  portal_id TEXT NOT NULL,
  resource_id TEXT NOT NULL,
  fingerprint TEXT NOT NULL,
  status TEXT NOT NULL CHECK(status IN ('pending', 'committed', 'fenced')),
  PRIMARY KEY(home_workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE portal_collaboration_routes (
  portal_id TEXT PRIMARY KEY NOT NULL,
  home_workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  title TEXT NOT NULL,
  promotion_operation_id TEXT NOT NULL,
  promoting_user_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK(status IN ('promoting', 'shared', 'archived')),
  created_at INTEGER NOT NULL
);

CREATE TABLE "portal_item_manager_discovery" (
  user_id TEXT NOT NULL,
  home_workspace_id TEXT NOT NULL,
  item_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK(kind IN ('database', 'tracker', 'site', 'artifact-revision', 'form', 'design', 'document')),
  canonical_target TEXT NOT NULL,
  epoch INTEGER NOT NULL,
  active INTEGER NOT NULL,
  PRIMARY KEY(user_id, home_workspace_id, item_id)
) WITHOUT ROWID;

CREATE TABLE portal_member_discovery (
  user_id TEXT NOT NULL,
  portal_id TEXT NOT NULL,
  home_workspace_id TEXT NOT NULL,
  epoch INTEGER NOT NULL,
  active INTEGER NOT NULL,
  PRIMARY KEY(user_id, portal_id)
) WITHOUT ROWID;

CREATE TABLE portal_promotion_operations (
  user_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  source_identity TEXT NOT NULL,
  portal_id TEXT NOT NULL REFERENCES portal_collaboration_routes(portal_id),
  PRIMARY KEY(user_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE portal_request_windows (
  request_key TEXT PRIMARY KEY NOT NULL,
  minute INTEGER NOT NULL,
  request_count INTEGER NOT NULL CHECK (request_count >= 1)
) WITHOUT ROWID;

CREATE TABLE "portal_resource_bindings" (
  kind TEXT NOT NULL CHECK(kind IN ('database', 'tracker', 'site', 'artifact-revision', 'form', 'design', 'document')),
  canonical_target TEXT NOT NULL,
  home_workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  portal_id TEXT NOT NULL REFERENCES portal_collaboration_routes(portal_id),
  resource_id TEXT NOT NULL,
  title TEXT NOT NULL,
  database_resource_id TEXT,
  status TEXT NOT NULL CHECK(status IN ('promoting', 'shared', 'archived')),
  PRIMARY KEY(kind, canonical_target),
  UNIQUE(portal_id, resource_id),
  CHECK(kind NOT IN ('form', 'design', 'document') OR database_resource_id IS NULL)
) WITHOUT ROWID;

CREATE TABLE portals (
  portal_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES "user"(id),
  revision_id TEXT NOT NULL,
  visibility TEXT NOT NULL DEFAULT 'private' CHECK (visibility IN ('private', 'public')),
  policy_version INTEGER NOT NULL DEFAULT 1 CHECK (policy_version >= 1),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (portal_id, revision_id, workspace_id),
  FOREIGN KEY (revision_id, workspace_id) REFERENCES artifact_revisions(revision_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE "proactive_action_receipts" (
  receipt_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  turn_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (
    kind IN ('memory-created', 'commitment-saved', 'reminder-created', 'reminder-moved',
      'event-created', 'watch-created')
  ),
  record_id TEXT NOT NULL,
  undo_json TEXT NOT NULL,
  receipt_json TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'cancelled')),
  created_at INTEGER NOT NULL,
  cancelled_at INTEGER,
  cancelled_by_user_id TEXT
) WITHOUT ROWID;

CREATE TABLE proactive_budget_suspensions (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  suspended_at INTEGER NOT NULL,
  last_checked_at INTEGER,
  lifted_at INTEGER
) WITHOUT ROWID;

CREATE TABLE proactive_pauses (
  pause_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  scope_kind TEXT NOT NULL CHECK (scope_kind IN ('everything', 'agent', 'connection', 'watch')),
  -- Empty for `everything`; the Bot, connection or Watch id otherwise.
  scope_id TEXT NOT NULL CHECK (length(scope_id) <= 200),
  coverage TEXT NOT NULL DEFAULT 'workspace' CHECK (coverage IN ('workspace', 'member')),
  paused_by_user_id TEXT NOT NULL,
  -- How the pause was asked for: an Agent tool or Settings.
  origin TEXT NOT NULL CHECK (origin IN ('agent', 'settings')),
  origin_agent_id TEXT,
  created_at INTEGER NOT NULL,
  -- NULL for `forever` (until resumed).
  until_at INTEGER,
  resumed_at INTEGER,
  resumed_by_user_id TEXT, weekends_time_zone TEXT,
  CHECK ((scope_kind = 'everything') = (scope_id = ''))
) WITHOUT ROWID;

CREATE TABLE prompt_image_resolution_failures (
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  resolution_owner TEXT NOT NULL,
  file_id TEXT NOT NULL REFERENCES workspace_files(file_id),
  storage_key TEXT NOT NULL,
  accepted_byte_size INTEGER NOT NULL CHECK (accepted_byte_size > 0),
  media_type TEXT NOT NULL,
  resolver_version INTEGER NOT NULL,
  reason TEXT CHECK (reason IN ('too-large', 'storage', 'size-mismatch', 'timeout')),
  attempts INTEGER NOT NULL CHECK (attempts BETWEEN 1 AND 3),
  retry_after INTEGER,
  claim_token TEXT NOT NULL,
  PRIMARY KEY (agent_id, conversation_id, resolution_owner, file_id,
    storage_key, accepted_byte_size, media_type, resolver_version)
) WITHOUT ROWID;

CREATE TABLE "provider_registrations" (
  provider_registration_id TEXT PRIMARY KEY NOT NULL,
  provider TEXT NOT NULL CHECK (length(provider) BETWEEN 1 AND 100),
  resource_identity TEXT NOT NULL CHECK (length(resource_identity) BETWEEN 1 AND 2048),
  registration_mode TEXT NOT NULL CHECK (
    registration_mode IN ('dynamic', 'platform-pre-registered', 'workspace-oauth-app')
  ),
  authorization_metadata_url TEXT,
  authorization_endpoint TEXT,
  token_endpoint TEXT,
  registration_endpoint TEXT,
  userinfo_endpoint TEXT,
  revocation_endpoint TEXT,
  metadata_digest TEXT CHECK (metadata_digest IS NULL OR length(metadata_digest) = 64),
  callback_url TEXT NOT NULL CHECK (length(callback_url) BETWEEN 1 AND 2048),
  approved_scopes_json TEXT NOT NULL,
  client_credential_reference TEXT,
  dynamic_registration_claim TEXT,
  dynamic_registration_claimed_at INTEGER,
  source TEXT NOT NULL CHECK (source = 'platform'),
  status TEXT NOT NULL CHECK (status IN ('active', 'reauthorization-required', 'revoked')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  oauth_provider_definition_digest TEXT
    REFERENCES plugin_oauth_provider_definitions(provider_definition_digest),
  oauth_provider_definition_revision INTEGER
    CHECK (oauth_provider_definition_revision IS NULL OR oauth_provider_definition_revision >= 1),
  oauth_authority_revision INTEGER
    CHECK (oauth_authority_revision IS NULL OR oauth_authority_revision >= 1),
  CHECK (
    (registration_mode = 'dynamic' AND authorization_metadata_url IS NOT NULL)
    OR (registration_mode = 'platform-pre-registered' AND (
      client_credential_reference IS NOT NULL OR oauth_provider_definition_digest IS NOT NULL
    ))
    OR (registration_mode = 'workspace-oauth-app'
      AND client_credential_reference IS NULL
      AND oauth_provider_definition_digest IS NOT NULL)
  ),
  CHECK (
    (dynamic_registration_claim IS NULL AND dynamic_registration_claimed_at IS NULL)
    OR (dynamic_registration_claim IS NOT NULL AND dynamic_registration_claimed_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE push_device_presence (
  user_id TEXT PRIMARY KEY NOT NULL REFERENCES "user"("id"),
  endpoint TEXT,
  conversation_id TEXT,
  focused INTEGER NOT NULL CHECK (focused IN (0, 1)),
  reported_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE push_subscriptions (
  subscription_id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  endpoint TEXT NOT NULL,
  subscriber_key TEXT NOT NULL,
  auth_secret TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  last_notified_at INTEGER,
  UNIQUE (user_id, endpoint)
) WITHOUT ROWID;

CREATE TABLE "rateLimit" (
  "id" TEXT PRIMARY KEY NOT NULL,
  "key" TEXT NOT NULL UNIQUE,
  "count" INTEGER NOT NULL,
  "lastRequest" INTEGER NOT NULL
);

CREATE TABLE "remote_mcp_endpoint_registrations" (
  endpoint_registration_id TEXT PRIMARY KEY NOT NULL,
  endpoint_url TEXT NOT NULL CHECK (endpoint_url LIKE 'https://%'),
  expected_origin TEXT NOT NULL CHECK (expected_origin LIKE 'https://%'),
  transport TEXT NOT NULL CHECK (transport = 'streamable-http'),
  provider_registration_id TEXT NOT NULL REFERENCES provider_registrations(provider_registration_id),
  resource_audience TEXT NOT NULL,
  protocol_policy_json TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (endpoint_url, provider_registration_id)
) WITHOUT ROWID;

CREATE TABLE resource_access (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  kind TEXT NOT NULL CHECK (
    kind IN ('file', 'design', 'document', 'site', 'form', 'database', 'dashboard')
  ),
  resource_id TEXT NOT NULL,
  level TEXT NOT NULL CHECK (level IN ('workspace', 'shared', 'private')),
  -- The human it belongs to; null for resources a Service, Workflow or Group made.
  owner_user_id TEXT REFERENCES "user"(id),
  version INTEGER NOT NULL CHECK (version >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK (level <> 'private' OR owner_user_id IS NOT NULL),
  PRIMARY KEY (workspace_id, kind, resource_id)
) WITHOUT ROWID;

CREATE TABLE resource_access_grants (
  workspace_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  resource_id TEXT NOT NULL,
  -- A member ('user', a user id) or a Group ('conversation', meaning its current humans).
  grantee_kind TEXT NOT NULL CHECK (grantee_kind IN ('user', 'conversation')),
  grantee_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, kind, resource_id, grantee_kind, grantee_id),
  FOREIGN KEY (workspace_id, kind, resource_id)
    REFERENCES resource_access(workspace_id, kind, resource_id) ON DELETE CASCADE
) WITHOUT ROWID;

CREATE TABLE resource_ancestors (
  workspace_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  id TEXT NOT NULL,
  ancestor_kind TEXT NOT NULL,
  ancestor_id TEXT NOT NULL,
  PRIMARY KEY (workspace_id, kind, id, ancestor_kind, ancestor_id)
) WITHOUT ROWID;

CREATE TABLE resource_edges (
  workspace_id TEXT NOT NULL,
  parent_kind TEXT NOT NULL,
  parent_id TEXT NOT NULL,
  via TEXT NOT NULL DEFAULT '',
  child_kind TEXT NOT NULL,
  child_id TEXT NOT NULL,
  PRIMARY KEY (workspace_id, child_kind, child_id, parent_kind, parent_id, via)
) WITHOUT ROWID;

CREATE TABLE "resource_operation_receipts" (
  workspace_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK(kind IN ('design', 'document')),
  resource_id TEXT NOT NULL,
  portal_authority_fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY(workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE result_only_finalization_calls (
  operation_id TEXT PRIMARY KEY NOT NULL,
  turn_id TEXT NOT NULL,
  owner_turn TEXT NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  result_id TEXT NOT NULL,
  thread_name TEXT NOT NULL,
  logical_attempt TEXT NOT NULL,
  model_mark_seq INTEGER NOT NULL DEFAULT 0,
  observed_tokens INTEGER,
  provider_cost_json TEXT,
  admitted_at INTEGER NOT NULL,
  last_checked_at INTEGER,
  completed_at INTEGER,
  funding_purpose TEXT NOT NULL DEFAULT 'result-finalization'
    CHECK (funding_purpose IN ('result-finalization', 'work-preservation')),
  preservation_progress INTEGER NOT NULL DEFAULT 0
) WITHOUT ROWID;

CREATE TABLE retrieval_embedding_jobs (
  entity_kind TEXT NOT NULL CHECK (entity_kind IN ('memory', 'message')),
  entity_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  conversation_id TEXT,
  scope_kind TEXT,
  scope_id TEXT,
  version INTEGER NOT NULL CHECK (version >= 1),
  operation TEXT NOT NULL CHECK (operation IN ('upsert', 'delete')),
  status TEXT NOT NULL CHECK (status IN ('pending', 'processing', 'completed')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  next_attempt_at INTEGER NOT NULL,
  completed_at INTEGER,
  PRIMARY KEY (entity_kind, entity_id, version, operation)
) WITHOUT ROWID;

CREATE TABLE router_ledger_operations (
  operation_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL,
  external_customer_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  -- Rated charge in microrupiah of the Usage Allowance, as a canonical decimal string.
  amount TEXT NOT NULL,
  mode TEXT NOT NULL CHECK (mode IN ('shadow', 'enforce')),
  status TEXT NOT NULL CHECK (status IN ('recorded', 'pushed', 'absorbed')),
  charged TEXT,
  shortfall TEXT,
  recorded_at INTEGER NOT NULL,
  settled_at INTEGER
, activity_kind TEXT, activity_id TEXT, agent_id TEXT, conversation_id TEXT, service_id TEXT, run_id TEXT, used_by TEXT);

CREATE TABLE secret_input_submissions (
  question_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  conversation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  submitted_by_user_id TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN ('storing', 'stored', 'abandoned')),
  attempts INTEGER NOT NULL DEFAULT 1 CHECK (attempts >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE "session" (
  "id" TEXT PRIMARY KEY NOT NULL,
  "expiresAt" INTEGER NOT NULL,
  "token" TEXT NOT NULL UNIQUE,
  "createdAt" INTEGER NOT NULL,
  "updatedAt" INTEGER NOT NULL,
  "ipAddress" TEXT,
  "userAgent" TEXT,
  "userId" TEXT NOT NULL REFERENCES "user"("id") ON DELETE CASCADE
);

CREATE TABLE site_admin_deletions (
  site_id TEXT PRIMARY KEY REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  deleted_at INTEGER NOT NULL,
  deleted_by TEXT NOT NULL
);

CREATE TABLE site_authoring_sessions (
  session_id TEXT PRIMARY KEY,
  editor_workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  editor_agent_id TEXT NOT NULL,
  editor_work_id TEXT NOT NULL,
  session_json TEXT NOT NULL CHECK(json_valid(session_json)),
  file_count INTEGER NOT NULL CHECK(file_count BETWEEN 1 AND 512),
  next_file INTEGER NOT NULL DEFAULT 0 CHECK(next_file BETWEEN 0 AND file_count),
  state TEXT NOT NULL DEFAULT 'preparing' CHECK(state IN ('preparing','ready')),
  CHECK((state='ready' AND next_file=file_count) OR (state='preparing' AND next_file<file_count))
);

CREATE TABLE site_capture_abandonments (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  site_id TEXT NOT NULL,
  capture_id TEXT NOT NULL CHECK(length(capture_id) = 64),
  client_operation_id TEXT NOT NULL,
  capture_prefix TEXT NOT NULL,
  completion_key TEXT NOT NULL,
  initiated_by_user_id TEXT NOT NULL,
  state TEXT NOT NULL CHECK(state IN ('fenced', 'planned', 'complete')),
  targets_json TEXT CHECK(targets_json IS NULL OR json_valid(targets_json)),
  target_cursor INTEGER NOT NULL DEFAULT 0 CHECK(target_cursor >= 0 AND target_cursor <= 515),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY(workspace_id, site_id, capture_id),
  CHECK((state = 'fenced' AND targets_json IS NULL AND target_cursor = 0) OR (state IN ('planned', 'complete') AND targets_json IS NOT NULL AND target_cursor <= json_array_length(targets_json))),
  CHECK(state <> 'complete' OR target_cursor = json_array_length(targets_json))
);

CREATE TABLE site_capture_canonical_claims (
  home_workspace_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  site_id TEXT NOT NULL,
  capture_id TEXT NOT NULL CHECK(length(capture_id) = 64),
  PRIMARY KEY(home_workspace_id, operation_id)
);

CREATE TABLE site_data_refreshes (
  site_id TEXT PRIMARY KEY NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  first_change_at INTEGER NOT NULL,
  last_change_at INTEGER NOT NULL,
  due_at INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  failure TEXT
);

CREATE TABLE site_data_sources (
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  source_kind TEXT NOT NULL CHECK (source_kind IN ('database', 'document')),
  source_id TEXT NOT NULL,
  PRIMARY KEY (site_id, source_kind, source_id)
) WITHOUT ROWID;

CREATE TABLE site_delivery_tickets (
  ticket_digest TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  site_id TEXT NOT NULL,
  scope_json TEXT NOT NULL CHECK(json_valid(scope_json)), 
  expires_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  FOREIGN KEY (workspace_id, site_id) REFERENCES workspace_sites(workspace_id, site_id)
);

CREATE TABLE site_design_revisions (
  site_id TEXT NOT NULL REFERENCES site_designs(site_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  design_json TEXT NOT NULL,
  write_id TEXT NOT NULL,
  author_key TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (site_id, revision)
);

CREATE TABLE site_designs (
  site_id TEXT PRIMARY KEY NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  template_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
, open_edit_session TEXT);

CREATE TABLE site_exposures (
  exposure_id TEXT PRIMARY KEY,
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  name TEXT NOT NULL,
  kind TEXT NOT NULL CHECK(kind IN ('database', 'form')),
  resource_id TEXT NOT NULL,
  created_by TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  revoked_at INTEGER
);

CREATE TABLE site_hosting (
  site_id TEXT PRIMARY KEY REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  hostname TEXT NOT NULL UNIQUE,
  deployed INTEGER NOT NULL CHECK(deployed IN (0, 1)),
  live_revision_id TEXT REFERENCES site_revisions(revision_id),
  version INTEGER NOT NULL CHECK(version >= 1),
  updated_at INTEGER NOT NULL
);

CREATE TABLE site_hostname_releases (
  release_id TEXT PRIMARY KEY,
  hostname TEXT NOT NULL,
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  claimed_at INTEGER NOT NULL,
  released_at INTEGER NOT NULL,
  released_by TEXT NOT NULL,
  reason TEXT NOT NULL CHECK(reason IN ('site-deleted', 'workspace-inactive', 'earlier-name'))
);

CREATE TABLE site_hostnames (
  hostname TEXT PRIMARY KEY,
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  claimed_at INTEGER NOT NULL
);

CREATE TABLE site_operation_receipts (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL,
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  actor_key TEXT NOT NULL,
  fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL CHECK(json_valid(result_json)),
  portal_authority_fingerprint TEXT,
  PRIMARY KEY(workspace_id, operation_id)
);

CREATE TABLE site_revisions (
  revision_id TEXT PRIMARY KEY,
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  revision_json TEXT NOT NULL CHECK(json_valid(revision_json)),
  total_bytes INTEGER NOT NULL CHECK(total_bytes >= 0 AND total_bytes <= 100000000),
  created_at INTEGER NOT NULL
);

CREATE TABLE site_storage_objects (
  bucket_kind TEXT NOT NULL CHECK (bucket_kind IN ('delivery', 'capture')),
  object_key TEXT NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  site_id TEXT NOT NULL,
  byte_size INTEGER NOT NULL CHECK (byte_size >= 0),
  content_sha256 TEXT NOT NULL CHECK (length(content_sha256) = 64),
  status TEXT NOT NULL CHECK (status IN ('reserved', 'retained')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, abandoned_at INTEGER CHECK(abandoned_at IS NULL OR abandoned_at >= 0), released_at INTEGER,
  PRIMARY KEY (bucket_kind, object_key)
);

CREATE TABLE site_view_tokens (
  token_hash TEXT PRIMARY KEY,
  site_id TEXT NOT NULL REFERENCES workspace_sites(site_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  reader_key TEXT NOT NULL,
  expires_at INTEGER NOT NULL
);

CREATE TABLE "social_accounts" (
  account_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  platform TEXT NOT NULL
    CHECK (
      platform IN ('facebook-page', 'instagram', 'threads', 'tiktok', 'discord-channel', 'linkedin-page',
        'x')
    ),
  provider_account_id TEXT NOT NULL,
  metadata_json TEXT NOT NULL CHECK (json_valid(metadata_json)),
  credential_json TEXT NOT NULL CHECK (json_valid(credential_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (workspace_id, platform, provider_account_id)
);

CREATE TABLE "social_activity" (
  action_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  account_id TEXT NOT NULL REFERENCES social_accounts(account_id),
  comment_id TEXT REFERENCES social_comments(comment_id),
  actor_json TEXT NOT NULL CHECK (json_valid(actor_json)),
  action_json TEXT NOT NULL CHECK (json_valid(action_json)),
  outcome_json TEXT NOT NULL CHECK (json_valid(outcome_json)),
  requested_at INTEGER NOT NULL,
  settled_at INTEGER
);

CREATE TABLE "social_analytics_cache" (
  account_id TEXT NOT NULL REFERENCES social_accounts(account_id),
  days INTEGER NOT NULL CHECK (days IN (7, 30)),
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  generation INTEGER NOT NULL,
  analytics_json TEXT NOT NULL CHECK (json_valid(analytics_json)),
  fetched_at INTEGER NOT NULL,
  PRIMARY KEY (account_id, days)
);

CREATE TABLE "social_comment_syncs" (
  account_id TEXT PRIMARY KEY REFERENCES social_accounts(account_id),
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  synced_at INTEGER NOT NULL,
  outcome TEXT NOT NULL,
  comments INTEGER NOT NULL
);

CREATE TABLE "social_comments" (
  comment_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  account_id TEXT NOT NULL REFERENCES social_accounts(account_id),
  platform TEXT NOT NULL CHECK (platform IN ('facebook-page', 'instagram', 'threads')),
  provider_comment_id TEXT NOT NULL,
  provider_post_id TEXT NOT NULL,
  provider_parent_id TEXT,
  author_provider_id TEXT,
  author_name TEXT,
  text TEXT NOT NULL,
  from_account INTEGER NOT NULL CHECK (from_account IN (0, 1)),
  published_at INTEGER NOT NULL,
  received_at INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'resolved', 'ignored')),
  visibility TEXT NOT NULL CHECK (visibility IN ('visible', 'hidden', 'deleted')),
  UNIQUE (account_id, provider_comment_id)
);

CREATE TABLE social_follower_snapshots (
  account_id TEXT NOT NULL REFERENCES social_accounts(account_id),
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  day TEXT NOT NULL CHECK (day GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  followers INTEGER CHECK (followers IS NULL OR followers >= 0),
  observed_at INTEGER NOT NULL,
  PRIMARY KEY (account_id, day)
);

CREATE TABLE "social_media" (
  file_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  content_type TEXT NOT NULL,
  byte_length INTEGER NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE "social_oauth_attempts" (
  state TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  user_id TEXT NOT NULL,
  session_digest TEXT NOT NULL,
  provider TEXT NOT NULL
    CHECK (provider IN ('facebook', 'instagram', 'threads', 'tiktok', 'discord', 'linkedin', 'x')),
  expires_at INTEGER NOT NULL
);

CREATE TABLE social_oauth_clients (
  client_id TEXT PRIMARY KEY,
  client_name TEXT NOT NULL,
  client_uri TEXT,
  redirect_uris_json TEXT NOT NULL CHECK (json_valid(redirect_uris_json)),
  created_at INTEGER NOT NULL
);

CREATE TABLE social_oauth_codes (
  code_hash TEXT PRIMARY KEY,
  grant_id TEXT NOT NULL REFERENCES social_oauth_grants(grant_id),
  redirect_uri TEXT NOT NULL,
  code_challenge TEXT NOT NULL,
  expires_at INTEGER NOT NULL,
  used_at INTEGER
);

CREATE TABLE social_oauth_grants (
  grant_id TEXT PRIMARY KEY,
  client_id TEXT NOT NULL REFERENCES social_oauth_clients(client_id),
  user_id TEXT NOT NULL,
  -- The person's Supernala workspace, which is also their personal Social workspace.
  workspace_id TEXT NOT NULL,
  scope TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  last_used_at INTEGER,
  revoked_at INTEGER
);

CREATE TABLE social_oauth_requests (
  request_id TEXT PRIMARY KEY,
  client_id TEXT NOT NULL REFERENCES social_oauth_clients(client_id),
  redirect_uri TEXT NOT NULL,
  code_challenge TEXT NOT NULL,
  state TEXT,
  scope TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'approved', 'denied')),
  expires_at INTEGER NOT NULL
);

CREATE TABLE social_oauth_tokens (
  token_hash TEXT PRIMARY KEY,
  grant_id TEXT NOT NULL REFERENCES social_oauth_grants(grant_id),
  kind TEXT NOT NULL CHECK (kind IN ('access', 'refresh')),
  expires_at INTEGER NOT NULL,
  -- A used refresh token is rotated out; presenting it again revokes the whole grant.
  used_at INTEGER,
  created_at INTEGER NOT NULL
);

CREATE TABLE "social_post_schedules" (
  post_id TEXT PRIMARY KEY REFERENCES social_posts(post_id),
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  publish_at INTEGER NOT NULL,
  state TEXT NOT NULL CHECK (state IN ('scheduled', 'claimed', 'cancelled')),
  updated_at INTEGER NOT NULL
);

CREATE TABLE "social_posts" (
  post_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  record_json TEXT NOT NULL CHECK (json_valid(record_json)),
  created_at INTEGER NOT NULL
);

CREATE TABLE "social_publish_checks" (
  post_id TEXT NOT NULL REFERENCES social_posts(post_id),
  account_id TEXT NOT NULL REFERENCES social_accounts(account_id),
  workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  user_id TEXT NOT NULL,
  provider_publish_id TEXT NOT NULL,
  attempts INTEGER NOT NULL,
  next_check_at INTEGER NOT NULL,
  PRIMARY KEY (post_id, account_id)
);

CREATE TABLE "social_workspace_invitations" (
  invitation_id TEXT PRIMARY KEY,
  social_workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  email TEXT NOT NULL CHECK (email = lower(email)),
  role TEXT NOT NULL CHECK (role IN ('admin', 'member', 'viewer')),
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'declined', 'revoked')),
  invited_by TEXT NOT NULL,
  -- Whether Resend accepted the invitation email; acceptance is not inbox delivery.
  email_status TEXT NOT NULL CHECK (email_status IN ('not-sent', 'accepted', 'failed')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE "social_workspace_members" (
  social_workspace_id TEXT NOT NULL REFERENCES social_workspaces(social_workspace_id),
  user_id TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('admin', 'member', 'viewer')),
  status TEXT NOT NULL CHECK (status IN ('active', 'removed')),
  joined_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (social_workspace_id, user_id)
);

CREATE TABLE social_workspaces (
  social_workspace_id TEXT PRIMARY KEY,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80),
  -- The personal workspace shares its creator's Supernala workspace ID and can't be archived.
  personal INTEGER NOT NULL CHECK (personal IN (0, 1)),
  status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
  created_by TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE success_billing_operations (
  operation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  work_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('inference', 'web-search', 'computer-runtime')),
  request_fingerprint TEXT NOT NULL,
  external_customer_id TEXT NOT NULL,
  feature_key TEXT NOT NULL,
  feature_revision TEXT NOT NULL,
  usage_unit TEXT NOT NULL,
  required_entitlement_key TEXT NOT NULL,
  admission_source_position TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN ('admitted', 'debit-pending', 'charged', 'absorbed')),
  outcome_json TEXT,
  actual_units TEXT,
  actual_charge TEXT,
  provider_cost_json TEXT,
  cost_resolution TEXT NOT NULL DEFAULT 'unresolved' CHECK (cost_resolution IN ('unresolved','known')),
  customer_charge TEXT,
  merchant_absorbed TEXT,
  absorption_reason TEXT,
  sapa_usage_id TEXT,
  admitted_at INTEGER NOT NULL,
  completed_at INTEGER,
  updated_at INTEGER NOT NULL, spend_allocation_id TEXT, spend_origin_json TEXT, spend_finalization_json TEXT, collection_mode TEXT NOT NULL
  DEFAULT 'exact' CHECK (collection_mode IN ('exact', 'up-to-available')), pending_charge TEXT,
  CHECK ((state = 'admitted' AND outcome_json IS NULL AND completed_at IS NULL)
    OR (state = 'debit-pending' AND outcome_json IS NOT NULL AND actual_charge IS NOT NULL AND completed_at IS NULL)
    OR (state IN ('charged', 'absorbed') AND outcome_json IS NOT NULL AND customer_charge IS NOT NULL AND merchant_absorbed IS NOT NULL AND completed_at IS NOT NULL))
) WITHOUT ROWID;

CREATE TABLE success_billing_router_handoffs (
  operation_id TEXT PRIMARY KEY NOT NULL REFERENCES success_billing_operations(operation_id),
  workspace_id TEXT NOT NULL,
  charge TEXT NOT NULL,
  handed_off_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE success_inference_rating (
  operation_id TEXT PRIMARY KEY REFERENCES success_billing_operations(operation_id),
  rating_metadata_json TEXT,
  admitted_at INTEGER NOT NULL,
  outcome_json TEXT CHECK (outcome_json IS NULL OR json_valid(outcome_json)),
  outcome_observed_at INTEGER,
  billing_recorded_at INTEGER,
  thread_name TEXT,
  model_turn TEXT,
  logical_attempt TEXT,
  model_mark_seq INTEGER,
  input_token_upper_bound INTEGER,
  max_output_tokens INTEGER,
  completion_evidence_json TEXT CHECK (completion_evidence_json IS NULL OR json_valid(completion_evidence_json)),
  last_checked_at INTEGER
);

CREATE TABLE team_conversation_humans (
  conversation_id TEXT NOT NULL REFERENCES conversation_projections(conversation_id),
  workspace_id TEXT NOT NULL REFERENCES team_workspaces(workspace_id),
  user_id TEXT NOT NULL REFERENCES "user"(id),
  status TEXT NOT NULL CHECK (status IN ('active', 'removed')),
  joined_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (conversation_id, user_id)
) WITHOUT ROWID;

CREATE TABLE team_group_settings (
  conversation_id TEXT PRIMARY KEY NOT NULL REFERENCES conversation_projections(conversation_id),
  response_mode TEXT NOT NULL CHECK (response_mode IN ('calm', 'balanced', 'verbose')),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE team_member_removal_closures (
  workspace_id TEXT NOT NULL REFERENCES team_workspaces(workspace_id),
  user_id TEXT NOT NULL REFERENCES "user"(id),
  removed_at INTEGER NOT NULL,
  reason TEXT NOT NULL CHECK (reason = 'member-removed'),
  status TEXT NOT NULL CHECK (status IN ('pending', 'closed', 'blocked')),
  attempts INTEGER NOT NULL CHECK (attempts >= 0),
  next_attempt_at INTEGER NOT NULL,
  last_failure TEXT CHECK (last_failure IS NULL OR length(last_failure) <= 200),
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id, removed_at)
) WITHOUT ROWID;

CREATE TABLE team_workspace_invitations (
  invitation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES team_workspaces(workspace_id),
  email TEXT NOT NULL CHECK (email = lower(email)),
  role TEXT NOT NULL CHECK (role IN ('admin', 'maintainer', 'member')),
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'declined', 'revoked')),
  invited_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  -- Whether Resend accepted the invitation email; acceptance is not inbox delivery.
  email_status TEXT NOT NULL CHECK (email_status IN ('not-sent', 'accepted', 'failed')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE team_workspace_members (
  workspace_id TEXT NOT NULL REFERENCES team_workspaces(workspace_id),
  user_id TEXT NOT NULL REFERENCES "user"(id),
  role TEXT NOT NULL CHECK (role IN ('owner', 'admin', 'maintainer', 'member')),
  status TEXT NOT NULL CHECK (status IN ('active', 'removed')),
  version INTEGER NOT NULL CHECK (version >= 1),
  joined_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE team_workspace_purchased_seats (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES team_workspaces(workspace_id),
  seats INTEGER NOT NULL CHECK (seats >= 0),
  -- When the bought seats lapse; NULL when none are held.
  valid_until INTEGER,
  refreshed_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE team_workspaces (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80),
  -- A small image data URL; the API checks its format.
  logo TEXT CHECK (logo IS NULL OR length(logo) <= 48000),
  created_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  client_operation_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, slug TEXT CHECK (
  slug IS NULL OR (
    length(slug) BETWEEN 2 AND 40
    AND slug NOT GLOB '*[^a-z0-9-]*'
    AND slug NOT GLOB '-*'
    AND slug NOT GLOB '*-'
    AND slug NOT GLOB '*--*'
  )
),
  UNIQUE (created_by_user_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE template_operation_receipts (
  workspace_id TEXT NOT NULL,
  operation_id TEXT NOT NULL CHECK (length(operation_id) BETWEEN 1 AND 200),
  fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, operation_id)
) WITHOUT ROWID;

CREATE TABLE template_resource_origins (
  workspace_id TEXT NOT NULL,
  resource_kind TEXT NOT NULL,
  resource_id TEXT NOT NULL,
  template_id TEXT,
  template_name TEXT NOT NULL,
  template_version INTEGER NOT NULL,
  published_version_id TEXT,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, resource_kind, resource_id)
) WITHOUT ROWID;

CREATE TABLE tracker_collection_schemas (
  tracker_id TEXT NOT NULL REFERENCES trackers(tracker_id),
  revision INTEGER NOT NULL,
  collection TEXT NOT NULL,
  schema_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (tracker_id, revision, collection)
);

CREATE TABLE tracker_records (
  record_id TEXT PRIMARY KEY NOT NULL,
  tracker_id TEXT NOT NULL REFERENCES trackers(tracker_id),
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  collection TEXT NOT NULL,
  values_json TEXT NOT NULL,
  version INTEGER NOT NULL,
  client_operation_id TEXT NOT NULL,
  author_agent_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
, creation_request_fingerprint TEXT, creation_result_json TEXT);

CREATE TABLE tracker_spec_operation_receipts (
  owner_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL,
  PRIMARY KEY (owner_id, operation_id)
);

CREATE TABLE tracker_spec_revisions (
  tracker_id TEXT NOT NULL REFERENCES trackers(tracker_id),
  revision INTEGER NOT NULL,
  spec_json TEXT NOT NULL,
  author_agent_id TEXT,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (tracker_id, revision)
);

CREATE TABLE tracker_update_receipts (
  tracker_id TEXT NOT NULL,
  client_operation_id TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL,
  result_json TEXT NOT NULL,
  PRIMARY KEY (tracker_id, client_operation_id)
);

CREATE TABLE trackers (
  tracker_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL REFERENCES "user"("id"),
  slug TEXT NOT NULL,
  revision INTEGER NOT NULL,
  creator_agent_id TEXT,
  conversation_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE "user" (
  "id" TEXT PRIMARY KEY NOT NULL,
  "name" TEXT NOT NULL,
  "email" TEXT NOT NULL UNIQUE,
  "emailVerified" INTEGER NOT NULL DEFAULT 0,
  "image" TEXT,
  "createdAt" INTEGER NOT NULL,
  "updatedAt" INTEGER NOT NULL
);

CREATE TABLE user_acquisition_touches (
  user_id TEXT PRIMARY KEY NOT NULL REFERENCES "user"("id"),
  source TEXT CHECK (source IS NULL OR length(source) <= 100),
  medium TEXT CHECK (medium IS NULL OR length(medium) <= 100),
  campaign TEXT CHECK (campaign IS NULL OR length(campaign) <= 150),
  referrer_host TEXT CHECK (referrer_host IS NULL OR length(referrer_host) <= 253),
  landing_path TEXT CHECK (landing_path IS NULL OR length(landing_path) <= 300),
  first_seen_at INTEGER NOT NULL,
  recorded_at INTEGER NOT NULL,
  recorded_by TEXT NOT NULL CHECK (recorded_by IN ('browser', 'backfill'))
) WITHOUT ROWID;

CREATE TABLE user_profiles (
  user_id TEXT PRIMARY KEY NOT NULL REFERENCES "user"(id),
  username TEXT NOT NULL UNIQUE CHECK (
    length(username) BETWEEN 2 AND 40
    AND username NOT GLOB '*[^a-z0-9-]*'
    AND username NOT GLOB '-*'
    AND username NOT GLOB '*-'
    AND username NOT GLOB '*--*'
  ),
  -- A restyled mascot or an uploaded photo; NULL is the Human mascot seeded from the user id.
  avatar_json TEXT CHECK (avatar_json IS NULL OR json_valid(avatar_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE vault_variable_reveals (
  reveal_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  secret_id TEXT NOT NULL REFERENCES workspace_secrets(secret_id),
  version INTEGER NOT NULL CHECK (version BETWEEN 1 AND 999999999),
  revealed_by_user_id TEXT NOT NULL,
  revealed_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE "verification" (
  "id" TEXT PRIMARY KEY NOT NULL,
  "identifier" TEXT NOT NULL,
  "value" TEXT NOT NULL,
  "expiresAt" INTEGER NOT NULL,
  "createdAt" INTEGER NOT NULL,
  "updatedAt" INTEGER NOT NULL
);

CREATE TABLE wasm_computer_output_exports (
  session_id TEXT NOT NULL,
  action_id TEXT NOT NULL,
  source_path TEXT NOT NULL,
  fingerprint TEXT NOT NULL,
  generation INTEGER NOT NULL,
  instruction_revision INTEGER NOT NULL,
  filesystem_revision INTEGER NOT NULL,
  captured_sha256 TEXT NOT NULL,
  byte_size INTEGER NOT NULL CHECK(byte_size >= 0),
  workspace_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  job_id TEXT NOT NULL,
  file_id TEXT REFERENCES workspace_files(file_id),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (session_id, action_id, source_path)
);

CREATE TABLE watch_assignment_repair_queue (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  version INTEGER NOT NULL CHECK (version >= 1),
  queued_at INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE watch_assignment_repairs (
  workspace_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version >= 1),
  outcome TEXT NOT NULL CHECK (outcome IN ('repaired', 'skipped')),
  moved INTEGER NOT NULL CHECK (moved >= 0),
  finished_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, version)
) WITHOUT ROWID;

CREATE TABLE watch_plan_posts (
  workspace_id TEXT NOT NULL,
  -- The person the card is for (the personal Owner, or a Team member).
  user_id TEXT NOT NULL,
  local_date TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  receipt_id TEXT NOT NULL,
  posted_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id, local_date)
) WITHOUT ROWID;

CREATE TABLE watch_profile_queue (
  connection_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  queued_at INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE watch_suggestion_activations (
  suggestion_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  -- The suggestion's payload: an app or web Watch draft.
  payload_json TEXT NOT NULL,
  -- The one human a Private suggestion was for; NULL for the Owner audience.
  audience_user_id TEXT,
  queued_at INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  next_attempt_at INTEGER NOT NULL,
  outcome TEXT CHECK (outcome IN ('created', 'refused')),
  reason TEXT,
  watch_id TEXT,
  finished_at INTEGER
) WITHOUT ROWID;

CREATE TABLE web_search_operations (
  operation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  agent_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  turn_id TEXT NOT NULL,
  native_tool_call_id TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL,
  state TEXT NOT NULL CHECK (state IN (
    'admission-pending', 'reserved', 'dispatching', 'settlement-pending',
    'zero-settlement-pending', 'release-pending', 'completed', 'failed',
    'reconciliation-required', 'absorbed'
  )),
  execution_lease_id TEXT,
  execution_lease_expires_at INTEGER,
  result_json TEXT CHECK (result_json IS NULL OR json_valid(result_json)),
  failure_reason TEXT,
  provider_outcome TEXT CHECK (
    provider_outcome IS NULL OR provider_outcome IN (
      'usable-result', 'provider-rejected', 'timed-out', 'network', 'cancelled',
      'response-too-large', 'invalid-response', 'no-sources', 'lease-expired'
    )
  ),
  admitted_at INTEGER NOT NULL,
  dispatch_intent_at INTEGER,
  completed_at INTEGER,
  updated_at INTEGER NOT NULL, provider_expense_json TEXT,
  UNIQUE (workspace_id, agent_id, conversation_id, turn_id, native_tool_call_id),
  CHECK (
    (state = 'dispatching' AND execution_lease_id IS NOT NULL
      AND execution_lease_expires_at IS NOT NULL AND dispatch_intent_at IS NOT NULL)
    OR state <> 'dispatching'
  ),
  CHECK (state <> 'completed' OR result_json IS NOT NULL)
) WITHOUT ROWID;

CREATE TABLE web_search_orphan_release_claims (
  operation_id TEXT PRIMARY KEY NOT NULL REFERENCES paid_work_operations(operation_id),
  claimed_at INTEGER NOT NULL,
  release_completed_at INTEGER
) WITHOUT ROWID;

CREATE VIRTUAL TABLE work_memory_fts USING fts5(
  memory_id UNINDEXED, owner_id UNINDEXED, workspace_id UNINDEXED, agent_id UNINDEXED, content,
  tokenize = 'unicode61'
);

CREATE TABLE work_memory_search_records (
  memory_id TEXT PRIMARY KEY NOT NULL,
  owner_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  status TEXT NOT NULL CHECK (status IN ('active', 'retracted')),
  content TEXT NOT NULL,
  vector_id TEXT NOT NULL,
  embedding_complete INTEGER NOT NULL DEFAULT 0 CHECK (embedding_complete IN (0, 1)), private_user_id TEXT,
  UNIQUE(vector_id)
) WITHOUT ROWID;

CREATE TABLE work_memory_vector_deletions (
  memory_id TEXT NOT NULL,
  vector_id TEXT NOT NULL,
  PRIMARY KEY(memory_id, vector_id)
) WITHOUT ROWID;

CREATE VIRTUAL TABLE workspace_agent_profiles_fts USING fts5(
  agent_id UNINDEXED,
  workspace_id UNINDEXED,
  name,
  label,
  description,
  tokenize = 'unicode61 remove_diacritics 2'
);

CREATE TABLE workspace_agents (
  agent_id TEXT PRIMARY KEY NOT NULL REFERENCES agent_profiles(agent_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  UNIQUE (workspace_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE workspace_authority_revisions (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  revision INTEGER NOT NULL CHECK (revision >= 1)
) WITHOUT ROWID;

CREATE TABLE "workspace_billing_accounts" (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  external_customer_id TEXT NOT NULL UNIQUE,
  plan TEXT CHECK (plan IS NULL OR plan IN ('go', 'standard', 'plus', 'team')),
  plan_revision TEXT,
  plan_status TEXT NOT NULL DEFAULT 'unsubscribed'
    CHECK (plan_status IN ('unsubscribed', 'active', 'expired')),
  period_started_at INTEGER,
  period_ends_at INTEGER,
  billing_source_position TEXT NOT NULL DEFAULT '0',
  billing_evaluated_at INTEGER NOT NULL DEFAULT 0,
  billing_next_evaluation_at INTEGER,
  billing_change_checkpoint TEXT NOT NULL DEFAULT '0',
  billing_change_cursor TEXT,
  source_revision TEXT NOT NULL DEFAULT 'local-bootstrap-v1',
  billing_recovery_attempted_at INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL,
  billing_package_publication_generation TEXT
    CHECK (billing_package_publication_generation IS NULL OR (
      length(billing_package_publication_generation) BETWEEN 1 AND 16
      AND billing_package_publication_generation GLOB '[1-9]*'
      AND billing_package_publication_generation NOT GLOB '*[^0-9]*'
    )),
  billing_customer_missing_at INTEGER
    CHECK (billing_customer_missing_at IS NULL OR billing_customer_missing_at >= 0),
  CHECK (
    period_started_at IS NULL OR period_ends_at IS NULL
      OR period_ends_at > period_started_at
  ),
  CHECK (
    (plan_status = 'unsubscribed' AND plan IS NULL AND plan_revision IS NULL
      AND period_started_at IS NULL AND period_ends_at IS NULL)
    OR (plan_status = 'active' AND plan IS NOT NULL
      AND period_started_at IS NOT NULL)
    OR (plan_status = 'expired' AND plan IS NOT NULL
      AND period_ends_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE workspace_billing_customer_provisioning (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL UNIQUE,
  external_customer_id TEXT NOT NULL UNIQUE,
  contact_email TEXT NOT NULL,
  contact_name TEXT NOT NULL CHECK (
    length(contact_name) BETWEEN 1 AND 200 AND length(trim(contact_name)) > 0
  ),
  state TEXT NOT NULL CHECK (state IN ('pending', 'completed')),
  provider_created INTEGER CHECK (provider_created IN (0, 1)),
  provider_replayed INTEGER CHECK (provider_replayed IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK (
    (state = 'pending' AND provider_created IS NULL AND provider_replayed IS NULL)
    OR (state = 'completed' AND provider_created IS NOT NULL AND provider_replayed IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE "workspace_computer_allowance_waits" (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  provider_intent_id TEXT NOT NULL,
  runtime_session_id TEXT NOT NULL,
  agent_id TEXT,
  feature_key TEXT,
  usage_unit TEXT NOT NULL CHECK (
    length(usage_unit) BETWEEN 1 AND 128
      AND usage_unit GLOB '[a-z]*'
      AND usage_unit NOT GLOB '*[^a-z0-9._-]*'
  ),
  required_entitlement_key TEXT,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, provider_intent_id),
  FOREIGN KEY (workspace_id, agent_id) REFERENCES workspace_agents(workspace_id, agent_id)
) WITHOUT ROWID;

CREATE TABLE workspace_computer_dispatch_reservations (
  workspace_id TEXT NOT NULL,
  reservation_id TEXT NOT NULL,
  deletion_sequence INTEGER NOT NULL CHECK (deletion_sequence >= 0),
  runtime_generation INTEGER NOT NULL CHECK (runtime_generation >= 1),
  reserved_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, reservation_id),
  FOREIGN KEY (workspace_id) REFERENCES workspaces(workspace_id)
) WITHOUT ROWID;

CREATE TABLE workspace_computer_file_associations (
  workspace_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  entry_id TEXT NOT NULL,
  entry_revision TEXT NOT NULL CHECK (
    length(entry_revision) = 64 AND entry_revision NOT GLOB '*[^a-f0-9]*'
  ),
  path_at_capture TEXT NOT NULL CHECK (length(path_at_capture) BETWEEN 1 AND 2048),
  content_sha256 TEXT NOT NULL CHECK (
    length(content_sha256) = 64 AND content_sha256 NOT GLOB '*[^a-f0-9]*'
  ),
  association_version INTEGER NOT NULL CHECK (association_version >= 1),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, file_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE workspace_computer_file_grants (
  workspace_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  version INTEGER NOT NULL CHECK (version >= 1),
  authorized_by_user_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, file_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (workspace_id, authorized_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE workspace_computer_financial_stop_receipts (
  operation_id TEXT PRIMARY KEY NOT NULL
    REFERENCES workspace_computer_funding_segments(operation_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  runtime_session_id TEXT NOT NULL,
  runtime_generation INTEGER NOT NULL CHECK (runtime_generation >= 1),
  stop_intent_id TEXT NOT NULL UNIQUE,
  stop_context_json TEXT NOT NULL CHECK (json_valid(stop_context_json)),
  interval_stopped_at INTEGER,
  provenance TEXT CHECK (provenance IS NULL OR provenance = 'confirmed-provider-stop'),
  state TEXT NOT NULL CHECK (state IN (
    'observation-pending', 'recorded', 'settlement-pending', 'settled',
    'reconciliation-required'
  )),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (workspace_id, runtime_session_id, runtime_generation),
  CHECK (
    (state = 'observation-pending' AND interval_stopped_at IS NULL AND provenance IS NULL)
      OR (state IN ('recorded', 'settlement-pending', 'settled')
        AND interval_stopped_at IS NOT NULL AND provenance = 'confirmed-provider-stop')
      OR (state = 'reconciliation-required'
        AND ((interval_stopped_at IS NULL AND provenance IS NULL)
          OR (interval_stopped_at IS NOT NULL AND provenance = 'confirmed-provider-stop')))
  )
) WITHOUT ROWID;

CREATE TABLE workspace_computer_fresh_output_fences (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  operation_id TEXT NOT NULL,
  created_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_computer_funding_segments (
  operation_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  runtime_session_id TEXT NOT NULL,
  runtime_generation INTEGER NOT NULL CHECK (runtime_generation >= 1),
  segment_index INTEGER NOT NULL CHECK (segment_index >= 0),
  state TEXT NOT NULL CHECK (state IN (
    'planned', 'reserved', 'dispatch-intent', 'running', 'settlement-pending',
    'settled', 'released', 'reconciliation-required'
  )),
  planned_start_at INTEGER NOT NULL,
  reservation_expires_at INTEGER,
  interval_started_at INTEGER,
  funded_until INTEGER,
  interval_stopped_at INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, rate_revision TEXT, credits_per_hour TEXT CHECK (
  credits_per_hour IS NULL OR (
    length(credits_per_hour) BETWEEN 1 AND 78
      AND credits_per_hour NOT GLOB '*[^0-9]*'
      AND credits_per_hour <> '0'
      AND substr(credits_per_hour, 1, 1) <> '0'
  )
), reserved_quantity TEXT CHECK (
  reserved_quantity IS NULL OR (
    length(reserved_quantity) > 0 AND reserved_quantity NOT GLOB '*[^0-9]*'
  )
), elapsed_runtime_millis TEXT CHECK (
  elapsed_runtime_millis IS NULL OR (
    length(elapsed_runtime_millis) > 0 AND elapsed_runtime_millis NOT GLOB '*[^0-9]*'
  )
), actual_runtime_quantity TEXT CHECK (
  actual_runtime_quantity IS NULL OR (
    length(actual_runtime_quantity) > 0 AND actual_runtime_quantity NOT GLOB '*[^0-9]*'
  )
), customer_charged_quantity TEXT CHECK (
  customer_charged_quantity IS NULL OR (
    length(customer_charged_quantity) > 0 AND customer_charged_quantity NOT GLOB '*[^0-9]*'
  )
), merchant_absorbed_quantity TEXT CHECK (
  merchant_absorbed_quantity IS NULL OR (
    length(merchant_absorbed_quantity) > 0 AND merchant_absorbed_quantity NOT GLOB '*[^0-9]*'
  )
),
  UNIQUE (workspace_id, runtime_session_id, runtime_generation, segment_index),
  CHECK (
    (interval_started_at IS NULL AND funded_until IS NULL)
    OR (interval_started_at IS NOT NULL AND funded_until > interval_started_at)
  ),
  CHECK (interval_stopped_at IS NULL OR interval_started_at IS NOT NULL),
  CHECK (interval_stopped_at IS NULL OR interval_stopped_at >= interval_started_at)
) WITHOUT ROWID;

CREATE TABLE "workspace_computer_output_artifact_publications" (
  workspace_id TEXT NOT NULL,
  job_id TEXT NOT NULL,
  output_index INTEGER NOT NULL CHECK (output_index BETWEEN 0 AND 9007199254740991),
  reference_id TEXT NOT NULL UNIQUE,
  grant_id TEXT NOT NULL REFERENCES workspace_file_grants(grant_id),
  grant_version INTEGER NOT NULL CHECK (grant_version >= 1),
  grant_activated_by_publication INTEGER NOT NULL CHECK (grant_activated_by_publication IN (0, 1)),
  status TEXT NOT NULL CHECK (status IN ('prepared', 'committed', 'failed')),
  message_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  committed_at INTEGER,
  PRIMARY KEY (workspace_id, job_id, output_index),
  FOREIGN KEY (workspace_id, job_id, output_index) REFERENCES "workspace_computer_output_exports"(workspace_id, job_id, output_index),
  FOREIGN KEY (reference_id) REFERENCES artifact_references(reference_id),
  CHECK ((status = 'prepared' AND message_id IS NULL AND committed_at IS NULL)
    OR (status = 'committed' AND message_id IS NOT NULL AND committed_at IS NOT NULL)
    OR (status = 'failed' AND message_id IS NULL AND committed_at IS NULL))
) WITHOUT ROWID;

CREATE TABLE "workspace_computer_output_exports" (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  job_id TEXT NOT NULL,
  attempt_id TEXT NOT NULL,
  output_index INTEGER NOT NULL CHECK (output_index BETWEEN 0 AND 9007199254740991),
  source_path TEXT NOT NULL CHECK (length(source_path) BETWEEN 1 AND 1024),
  captured_sha256 TEXT NOT NULL CHECK (length(captured_sha256) = 64 AND captured_sha256 NOT GLOB '*[^a-f0-9]*'),
  byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 1 AND 100000000),
  owner_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  conversation_id TEXT NOT NULL,
  file_id TEXT,
  attachment_id TEXT,
  conversation_grant_id TEXT,
  attached_message_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('staged', 'accepted', 'attached')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  entry_id TEXT,
  entry_revision TEXT CHECK (entry_revision IS NULL OR (length(entry_revision) = 64 AND entry_revision NOT GLOB '*[^a-f0-9]*')),
  PRIMARY KEY (workspace_id, job_id, output_index),
  UNIQUE (file_id),
  UNIQUE (attachment_id),
  FOREIGN KEY (workspace_id, owner_id) REFERENCES workspace_memberships(workspace_id, user_id),
  FOREIGN KEY (workspace_id, agent_id) REFERENCES workspace_agents(workspace_id, agent_id),
  FOREIGN KEY (workspace_id, conversation_id) REFERENCES workspace_conversations(workspace_id, conversation_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (conversation_grant_id) REFERENCES workspace_file_grants(grant_id),
  CHECK ((status = 'staged' AND file_id IS NULL AND attachment_id IS NULL AND conversation_grant_id IS NULL AND attached_message_id IS NULL)
    OR (status = 'accepted' AND file_id IS NOT NULL AND conversation_grant_id IS NULL AND attached_message_id IS NULL)
    OR (status = 'attached' AND file_id IS NOT NULL AND attachment_id IS NOT NULL AND conversation_grant_id IS NOT NULL AND attached_message_id IS NOT NULL))
) WITHOUT ROWID;

CREATE TABLE workspace_computer_snapshot_file_imports (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  client_operation_id TEXT NOT NULL,
  file_reference_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  file_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('staged', 'accepted')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, client_operation_id),
  FOREIGN KEY (file_reference_id)
    REFERENCES workspace_computer_snapshot_search_results(file_reference_id),
  FOREIGN KEY (workspace_id, agent_id)
    REFERENCES workspace_agents(workspace_id, agent_id),
  FOREIGN KEY (file_id, workspace_id)
    REFERENCES workspace_files(file_id, workspace_id),
  CHECK (
    (status = 'staged' AND file_id IS NULL)
    OR (status = 'accepted' AND file_id IS NOT NULL)
  )
);

CREATE TABLE workspace_computer_snapshot_reference_mappings (
  workspace_id TEXT NOT NULL,
  source_provider_id TEXT NOT NULL,
  source_snapshot_id TEXT NOT NULL CHECK (length(source_snapshot_id) BETWEEN 1 AND 2048),
  source_provider_path TEXT NOT NULL CHECK (length(source_provider_path) BETWEEN 1 AND 2048),
  source_byte_size INTEGER NOT NULL CHECK (source_byte_size BETWEEN 1 AND 100000000),
  target_provider_id TEXT NOT NULL,
  target_checkpoint_id TEXT NOT NULL CHECK (length(target_checkpoint_id) BETWEEN 1 AND 2048),
  target_provider_path TEXT NOT NULL CHECK (length(target_provider_path) BETWEEN 1 AND 2048),
  target_byte_size INTEGER NOT NULL CHECK (target_byte_size BETWEEN 1 AND 100000000),
  content_sha256 TEXT NOT NULL CHECK (
    length(content_sha256) = 64 AND content_sha256 NOT GLOB '*[^a-f0-9]*'
  ),
  migration_operation_id TEXT NOT NULL,
  source_fence_token TEXT NOT NULL CHECK (length(source_fence_token) BETWEEN 1 AND 2048),
  mapped_at INTEGER NOT NULL,
  PRIMARY KEY (
    workspace_id,
    source_provider_id,
    source_snapshot_id,
    source_provider_path,
    source_byte_size
  )
) WITHOUT ROWID;

CREATE TABLE workspace_computer_snapshot_search_results (
  workspace_id TEXT NOT NULL,
  client_operation_id TEXT NOT NULL,
  result_index INTEGER NOT NULL CHECK (result_index BETWEEN 0 AND 19),
  file_reference_id TEXT NOT NULL UNIQUE,
  provider_path TEXT NOT NULL CHECK (length(provider_path) BETWEEN 1 AND 2048),
  workspace_path TEXT NOT NULL CHECK (length(workspace_path) BETWEEN 1 AND 1024),
  byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 1 AND 100000000), content_sha256 TEXT CHECK (
    content_sha256 IS NULL OR
    (length(content_sha256) = 64 AND content_sha256 NOT GLOB '*[^a-f0-9]*')
  ), checkpoint_id TEXT, entry_id TEXT, entry_revision TEXT CHECK (
  entry_revision IS NULL OR
  (length(entry_revision) = 64 AND entry_revision NOT GLOB '*[^a-f0-9]*')
),
  PRIMARY KEY (workspace_id, client_operation_id, result_index),
  FOREIGN KEY (workspace_id, client_operation_id)
    REFERENCES workspace_computer_snapshot_searches(workspace_id, client_operation_id)
);

CREATE TABLE workspace_computer_snapshot_searches (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  client_operation_id TEXT NOT NULL,
  agent_id TEXT NOT NULL,
  profile_version INTEGER NOT NULL CHECK (profile_version >= 1),
  query TEXT NOT NULL CHECK (length(query) BETWEEN 1 AND 200),
  directory TEXT,
  result_limit INTEGER NOT NULL CHECK (result_limit BETWEEN 1 AND 20),
  provider_id TEXT NOT NULL,
  snapshot_id TEXT NOT NULL,
  snapshot_captured_at INTEGER NOT NULL,
  inventory_complete INTEGER NOT NULL CHECK (inventory_complete IN (0, 1)),
  result_limited INTEGER NOT NULL CHECK (result_limited IN (0, 1)),
  results_json TEXT NOT NULL CHECK (length(results_json) BETWEEN 2 AND 100000),
  status TEXT NOT NULL CHECK (status IN ('staged', 'completed')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, client_operation_id),
  FOREIGN KEY (workspace_id, agent_id)
    REFERENCES workspace_agents(workspace_id, agent_id)
);

CREATE TABLE workspace_conversation_kinds (
  conversation_id TEXT PRIMARY KEY NOT NULL REFERENCES conversation_projections(conversation_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  kind TEXT NOT NULL CHECK (
    kind IN ('human-agent-direct', 'agent-agent-direct', 'group')
  )
) WITHOUT ROWID;

CREATE TABLE workspace_conversations (
  conversation_id TEXT PRIMARY KEY NOT NULL REFERENCES conversation_projections(conversation_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  UNIQUE (workspace_id, conversation_id)
) WITHOUT ROWID;

CREATE TABLE workspace_dashboard_versions (
  dashboard_id TEXT NOT NULL REFERENCES workspace_dashboards(dashboard_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  source TEXT NOT NULL,
  bundle TEXT NOT NULL,
  manifest_json TEXT NOT NULL,
  warnings_json TEXT NOT NULL,
  author_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (dashboard_id, version)
) WITHOUT ROWID;

CREATE TABLE workspace_dashboards (
  dashboard_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  slug TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  current_version INTEGER NOT NULL CHECK (current_version >= 1),
  creator_agent_id TEXT,
  conversation_id TEXT,
  -- The Tracker this Dashboard was converted from when Trackers were retired.
  source_tracker_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  archived_at INTEGER
, app_agent_id TEXT, app_conversation_id TEXT);

CREATE TABLE workspace_databases (
  database_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  metadata_json TEXT NOT NULL,
  last_operation_id TEXT NOT NULL,
  archived_at INTEGER,
  UNIQUE (workspace_id, database_id)
);

CREATE TABLE workspace_documents (
  document_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  title TEXT NOT NULL,
  icon TEXT,
  status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
  version INTEGER NOT NULL CHECK (version >= 1),
  content_json TEXT NOT NULL,
  content_bytes INTEGER NOT NULL CHECK (content_bytes >= 0),
  excerpt TEXT NOT NULL,
  created_by_user_id TEXT,
  created_by_agent_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  archived_at INTEGER,
  last_operation_id TEXT NOT NULL,
  CHECK ((created_by_user_id IS NULL) <> (created_by_agent_id IS NULL)),
  CHECK ((status = 'archived') = (archived_at IS NOT NULL))
);

CREATE TABLE workspace_file_deletion_agent_wakes (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  deletion_sequence INTEGER NOT NULL,
  agent_id TEXT NOT NULL,
  delivered_at INTEGER,
  PRIMARY KEY (workspace_id, deletion_sequence, agent_id),
  FOREIGN KEY (workspace_id, deletion_sequence)
    REFERENCES workspace_file_deletion_outbox(workspace_id, deletion_sequence)
) WITHOUT ROWID;

CREATE TABLE workspace_file_deletion_outbox (
  workspace_id TEXT NOT NULL,
  deletion_sequence INTEGER NOT NULL CHECK (deletion_sequence >= 1),
  file_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  entry_id TEXT,
  entry_revision TEXT CHECK (
    entry_revision IS NULL OR
    (length(entry_revision) = 64 AND entry_revision NOT GLOB '*[^a-f0-9]*')
  ),
  path_at_capture TEXT,
  content_sha256 TEXT,
  status TEXT NOT NULL CHECK (status IN ('pending', 'complete', 'conflict')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, deletion_sequence),
  UNIQUE (workspace_id, operation_id),
  FOREIGN KEY (workspace_id, file_id)
    REFERENCES workspace_file_tombstones(workspace_id, file_id),
  CHECK (
    (entry_id IS NULL AND entry_revision IS NULL AND path_at_capture IS NULL AND content_sha256 IS NULL)
    OR
    (entry_id IS NOT NULL AND entry_revision IS NOT NULL AND path_at_capture IS NOT NULL AND content_sha256 IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE workspace_file_folder_entries (
  workspace_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  folder_id TEXT NOT NULL,
  placed_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, file_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (workspace_id, folder_id) REFERENCES workspace_file_folders(workspace_id, folder_id)
) WITHOUT ROWID;

CREATE TABLE workspace_file_folders (
  folder_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  parent_folder_id TEXT,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 255),
  name_key TEXT NOT NULL CHECK (name_key = lower(name)),
  create_operation_id TEXT NOT NULL CHECK (length(create_operation_id) BETWEEN 1 AND 255),
  created_by_user_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  -- Soft deletion: set once every File inside the folder's subtree has a tombstone.
  delete_operation_id TEXT,
  deleted_at INTEGER,
  CHECK ((delete_operation_id IS NULL) = (deleted_at IS NULL)),
  CHECK (parent_folder_id IS NULL OR parent_folder_id <> folder_id),
  UNIQUE (workspace_id, folder_id),
  UNIQUE (workspace_id, create_operation_id),
  FOREIGN KEY (workspace_id, parent_folder_id)
    REFERENCES workspace_file_folders(workspace_id, folder_id),
  FOREIGN KEY (workspace_id, created_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id)
);

CREATE TABLE workspace_file_grants (
  grant_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  scope_kind TEXT NOT NULL CHECK (scope_kind IN ('agent', 'conversation')),
  agent_id TEXT,
  conversation_id TEXT,
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  version INTEGER NOT NULL CHECK (version >= 1),
  created_by_kind TEXT NOT NULL CHECK (created_by_kind IN ('owner', 'agent')),
  created_by_user_id TEXT,
  created_by_agent_id TEXT,
  created_by_profile_version INTEGER CHECK (created_by_profile_version >= 1),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, activation_share_intent_id TEXT
  REFERENCES workspace_file_share_intents(share_intent_id), activation_owner_attachment_id TEXT,
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (workspace_id, agent_id) REFERENCES workspace_agents(workspace_id, agent_id),
  FOREIGN KEY (workspace_id, conversation_id)
    REFERENCES workspace_conversations(workspace_id, conversation_id),
  FOREIGN KEY (workspace_id, created_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id),
  FOREIGN KEY (workspace_id, created_by_agent_id)
    REFERENCES workspace_agents(workspace_id, agent_id),
  CHECK (
    (scope_kind = 'agent' AND agent_id IS NOT NULL AND conversation_id IS NULL)
    OR
    (scope_kind = 'conversation' AND conversation_id IS NOT NULL AND agent_id IS NULL)
  ),
  CHECK (
    (created_by_kind = 'owner'
      AND created_by_user_id IS NOT NULL
      AND created_by_agent_id IS NULL
      AND created_by_profile_version IS NULL)
    OR
    (created_by_kind = 'agent'
      AND created_by_user_id IS NULL
      AND created_by_agent_id IS NOT NULL
      AND created_by_profile_version IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE workspace_file_image_dimension_backfill (
  file_id TEXT PRIMARY KEY NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0)
) WITHOUT ROWID;

CREATE TABLE workspace_file_operational_usage (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  accepted_bytes INTEGER NOT NULL DEFAULT 0 CHECK (accepted_bytes >= 0),
  reserved_bytes INTEGER NOT NULL DEFAULT 0 CHECK (reserved_bytes >= 0),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_file_presentation_representations (
  file_id TEXT NOT NULL, workspace_id TEXT NOT NULL,
  representation_version INTEGER NOT NULL CHECK (representation_version = 1),
  format TEXT NOT NULL CHECK (format = 'presentation-json-v1'),
  storage_key TEXT NOT NULL, byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 1 AND 12000000),
  original_sha256 TEXT NOT NULL CHECK (length(original_sha256) = 64),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (file_id, representation_version),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (file_id, representation_version) REFERENCES workspace_file_representations(file_id, version)
) WITHOUT ROWID;

CREATE TABLE workspace_file_processing_jobs (
  file_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  available_at INTEGER NOT NULL,
  claimed_at INTEGER,
  failure_code TEXT CHECK (failure_code IN (
    'malformed-file',
    'encrypted-file',
    'processing-limit-exceeded',
    'processing-failed'
  )),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, claim_token TEXT,
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  CHECK (
    (status = 'pending' AND claimed_at IS NULL AND failure_code IS NULL)
    OR (status = 'processing' AND claimed_at IS NOT NULL AND failure_code IS NULL)
    OR (status = 'completed' AND claimed_at IS NULL AND failure_code IS NULL)
    OR (status = 'failed' AND claimed_at IS NULL AND failure_code IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE workspace_file_publication_grants (
  portal_id TEXT NOT NULL,
  revision_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  asset_name TEXT NOT NULL,
  file_id TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('primary', 'image')),
  allow_download INTEGER NOT NULL CHECK (allow_download IN (0, 1)),
  PRIMARY KEY (portal_id, asset_name),
  FOREIGN KEY (portal_id, revision_id, workspace_id)
    REFERENCES portals(portal_id, revision_id, workspace_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  CHECK ((role = 'primary' AND asset_name = '$primary' AND allow_download = 1)
    OR (role = 'image' AND asset_name <> '$primary' AND allow_download = 0))
) WITHOUT ROWID;

CREATE TABLE workspace_file_representation_reservations (
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version >= 1),
  byte_size INTEGER NOT NULL CHECK (byte_size > 0),
  configured_limit_bytes INTEGER NOT NULL CHECK (configured_limit_bytes > 0),
  status TEXT NOT NULL CHECK (status IN ('reserved', 'accepted')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (file_id, version),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE workspace_file_representation_usage (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  accepted_bytes INTEGER NOT NULL DEFAULT 0 CHECK (accepted_bytes >= 0),
  reserved_bytes INTEGER NOT NULL DEFAULT 0 CHECK (reserved_bytes >= 0),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_file_representations (
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version >= 1),
  representation_kind TEXT NOT NULL CHECK (representation_kind IN ('utf8-text', 'csv-text')),
  storage_key TEXT NOT NULL UNIQUE,
  byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 1 AND 10000000),
  character_count INTEGER NOT NULL CHECK (character_count >= 1),
  line_count INTEGER NOT NULL CHECK (line_count >= 1),
  csv_row_count INTEGER CHECK (csv_row_count >= 1),
  csv_cell_count INTEGER CHECK (csv_cell_count >= 1),
  created_at INTEGER NOT NULL, viewer_format TEXT CHECK (
    viewer_format IS NULL OR viewer_format IN ('spreadsheet-json-v1', 'spreadsheet-json-v2')
  ), viewer_storage_key TEXT, viewer_byte_size INTEGER CHECK (
    viewer_byte_size IS NULL OR viewer_byte_size BETWEEN 1 AND 10000000
  ), accounted_byte_size INTEGER
CHECK (accounted_byte_size IS NULL OR accounted_byte_size >= byte_size),
  PRIMARY KEY (file_id, version),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  CHECK (
    (representation_kind = 'utf8-text'
      AND csv_row_count IS NULL AND csv_cell_count IS NULL)
    OR
    (representation_kind = 'csv-text'
      AND csv_row_count IS NOT NULL AND csv_cell_count IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE "workspace_file_share_intents" (
  share_intent_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_id TEXT NOT NULL,
  source_conversation_id TEXT NOT NULL,
  destination_conversation_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  sharing_agent_id TEXT NOT NULL,
  sharing_profile_version INTEGER NOT NULL CHECK (sharing_profile_version >= 1),
  client_operation_id TEXT NOT NULL,
  content TEXT NOT NULL CHECK (length(content) BETWEEN 0 AND 20000),
  status TEXT NOT NULL CHECK (status IN ('pending', 'grant-active', 'committed', 'failed')),
  failure_code TEXT CHECK (failure_code IN ('access-lost', 'destination-unavailable')),
  grant_id TEXT,
  grant_version INTEGER CHECK (grant_version >= 1),
  grant_activated_by_intent INTEGER CHECK (grant_activated_by_intent IN (0, 1)),
  display_name TEXT CHECK (display_name IS NULL OR length(display_name) BETWEEN 1 AND 255),
  media_type TEXT,
  byte_size INTEGER CHECK (byte_size IS NULL OR byte_size BETWEEN 0 AND 100000000),
  message_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  committed_at INTEGER,
  UNIQUE (workspace_id, sharing_agent_id, client_operation_id),
  FOREIGN KEY (workspace_id, owner_id)
    REFERENCES workspace_memberships(workspace_id, user_id),
  FOREIGN KEY (file_id, workspace_id)
    REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (workspace_id, sharing_agent_id)
    REFERENCES workspace_agents(workspace_id, agent_id),
  FOREIGN KEY (workspace_id, source_conversation_id)
    REFERENCES workspace_conversations(workspace_id, conversation_id),
  FOREIGN KEY (workspace_id, destination_conversation_id)
    REFERENCES workspace_conversations(workspace_id, conversation_id),
  FOREIGN KEY (grant_id) REFERENCES workspace_file_grants(grant_id),
  CHECK (
    (status = 'pending'
      AND failure_code IS NULL
      AND grant_id IS NULL
      AND grant_version IS NULL
      AND grant_activated_by_intent IS NULL
      AND display_name IS NULL
      AND media_type IS NULL
      AND byte_size IS NULL
      AND message_id IS NULL
      AND committed_at IS NULL)
    OR
    (status IN ('grant-active', 'committed')
      AND failure_code IS NULL
      AND grant_id IS NOT NULL
      AND grant_version IS NOT NULL
      AND grant_activated_by_intent IS NOT NULL
      AND display_name IS NOT NULL
      AND media_type IS NOT NULL
      AND byte_size IS NOT NULL
      AND ((status = 'grant-active' AND message_id IS NULL AND committed_at IS NULL)
        OR (status = 'committed' AND message_id IS NOT NULL AND committed_at IS NOT NULL)))
    OR
    (status = 'failed' AND failure_code IS NOT NULL AND committed_at IS NULL)
  )
) WITHOUT ROWID;

CREATE TABLE workspace_file_spreadsheet_representations (
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  representation_version INTEGER NOT NULL CHECK (representation_version = 3),
  format TEXT NOT NULL CHECK (format = 'spreadsheet-json-v3'),
  storage_key TEXT NOT NULL UNIQUE,
  byte_size INTEGER NOT NULL CHECK (byte_size BETWEEN 1 AND 10000000),
  importer_name TEXT NOT NULL CHECK (importer_name = 'nori'),
  importer_version TEXT NOT NULL CHECK (importer_version = '0.1.0'),
  original_sha256 TEXT NOT NULL CHECK (
    length(original_sha256) = 64 AND original_sha256 NOT GLOB '*[^a-f0-9]*'
  ),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (file_id, representation_version),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (file_id, representation_version)
    REFERENCES workspace_file_representations(file_id, version)
) WITHOUT ROWID;

CREATE TABLE workspace_file_text_backfill_jobs (
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK(version >= 1),
  storage_key TEXT NOT NULL,
  byte_size INTEGER NOT NULL CHECK(byte_size BETWEEN 1 AND 10000000),
  status TEXT NOT NULL CHECK(status IN ('pending', 'processing', 'completed', 'failed', 'obsolete')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts >= 0),
  available_at INTEGER NOT NULL,
  claimed_at INTEGER,
  claim_token TEXT,
  failure_reason TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY(file_id, version),
  FOREIGN KEY(file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  CHECK((status = 'processing' AND claimed_at IS NOT NULL AND claim_token IS NOT NULL)
     OR (status <> 'processing' AND claimed_at IS NULL AND claim_token IS NULL))
) WITHOUT ROWID;

CREATE TABLE workspace_file_text_chunks (
  id INTEGER PRIMARY KEY,
  file_id TEXT NOT NULL,
  version INTEGER NOT NULL,
  ordinal INTEGER NOT NULL CHECK(ordinal >= 0),
  scope_key TEXT NOT NULL,
  byte_offset INTEGER NOT NULL CHECK(byte_offset >= 0),
  core_end INTEGER NOT NULL CHECK(core_end > byte_offset),
  content_base64 TEXT NOT NULL CHECK(length(content_base64) BETWEEN 4 AND 22192),
  search_text TEXT NOT NULL CHECK(length(CAST(search_text AS BLOB)) BETWEEN 1 AND 16644),
  UNIQUE(file_id, version, ordinal),
  FOREIGN KEY(file_id, version) REFERENCES workspace_file_text_indexes(file_id, version)
);

CREATE VIRTUAL TABLE workspace_file_text_fts USING fts5(
  scope_key, search_text,
  content = 'workspace_file_text_chunks', content_rowid = 'id',
  tokenize = 'trigram case_sensitive 1'
);

CREATE TABLE workspace_file_text_indexes (
  file_id TEXT NOT NULL,
  workspace_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK(version >= 1),
  scope_key TEXT NOT NULL UNIQUE,
  content_sha256 TEXT NOT NULL CHECK(length(content_sha256) = 64),
  byte_size INTEGER NOT NULL CHECK(byte_size BETWEEN 1 AND 10000000),
  chunk_count INTEGER NOT NULL CHECK(chunk_count BETWEEN 1 AND 612),
  ready INTEGER NOT NULL DEFAULT 0 CHECK(ready IN (0, 1)),
  PRIMARY KEY(file_id, version),
  FOREIGN KEY(file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id)
) WITHOUT ROWID;

CREATE TABLE workspace_file_tombstones (
  workspace_id TEXT NOT NULL,
  file_id TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  deletion_version INTEGER NOT NULL CHECK (deletion_version >= 1),
  deleted_by_user_id TEXT NOT NULL,
  deleted_at INTEGER NOT NULL, content_released_at INTEGER, purged_at INTEGER,
  PRIMARY KEY (workspace_id, file_id),
  UNIQUE (workspace_id, operation_id),
  FOREIGN KEY (file_id, workspace_id) REFERENCES workspace_files(file_id, workspace_id),
  FOREIGN KEY (workspace_id, deleted_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE workspace_file_usage (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  accepted_bytes INTEGER NOT NULL DEFAULT 0 CHECK (accepted_bytes >= 0),
  reserved_bytes INTEGER NOT NULL DEFAULT 0 CHECK (reserved_bytes >= 0),
  limit_bytes INTEGER NOT NULL CHECK (limit_bytes IN (2000000000, 10000000000, 20000000000)),
  updated_at INTEGER NOT NULL
, limit_version INTEGER NOT NULL DEFAULT 0 CHECK (limit_version >= 0)) WITHOUT ROWID;

CREATE TABLE workspace_file_user_event_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT NOT NULL,
  conversation_id TEXT,
  FOREIGN KEY (workspace_id, user_id)
    REFERENCES workspace_memberships(workspace_id, user_id),
  FOREIGN KEY (workspace_id, conversation_id)
    REFERENCES workspace_conversations(workspace_id, conversation_id)
);

CREATE TABLE "workspace_files" (
  file_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  upload_operation_id TEXT NOT NULL,
  original_name TEXT NOT NULL CHECK (length(original_name) BETWEEN 1 AND 255),
  display_name TEXT NOT NULL CHECK (length(display_name) BETWEEN 1 AND 255),
  display_name_key TEXT NOT NULL CHECK (length(display_name_key) BETWEEN 1 AND 255),
  media_type TEXT NOT NULL CHECK (media_type IN (
    'application/octet-stream',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'application/pdf',
    'image/jpeg',
    'image/png',
    'image/webp',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'text/csv',
    'text/plain',
    'text/markdown',
    'application/json',
    'application/xml',
    'text/xml',
    'text/html',
    'text/css',
    'text/javascript',
    'application/javascript',
    'text/typescript',
    'application/typescript'
  )),
  media_kind TEXT NOT NULL CHECK (media_kind IN (
    'pdf', 'image', 'document', 'spreadsheet', 'presentation', 'text', 'file'
  )),
  declared_byte_size INTEGER NOT NULL CHECK (
    declared_byte_size BETWEEN 1 AND 100000000
  ),
  accepted_byte_size INTEGER,
  storage_key TEXT,
  status TEXT NOT NULL CHECK (status IN (
    'uploading', 'processing', 'readable', 'upload-failed', 'processing-failed'
  )),
  failure_code TEXT CHECK (failure_code IN (
    'upload-expired',
    'upload-failed',
    'size-mismatch',
    'media-mismatch',
    'malformed-file',
    'encrypted-file',
    'processing-limit-exceeded',
    'processing-failed'
  )),
  representation_version INTEGER CHECK (representation_version >= 1),
  reservation_expires_at INTEGER,
  accepted_at INTEGER,
  created_by_user_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, source_provenance TEXT NOT NULL DEFAULT 'user-upload'
CHECK (source_provenance IN ('user-upload', 'computer-export', 'agent-generated', 'system-generated')), operational_limit_bytes INTEGER
CHECK (operational_limit_bytes IS NULL OR operational_limit_bytes > 0), created_by_service_id TEXT, service_upload_sha256 TEXT, created_by_machine_id TEXT REFERENCES machines(machine_id), machine_prompt_image INTEGER NOT NULL DEFAULT 0
  CHECK (machine_prompt_image IN (0, 1)), machine_session_id TEXT, temporary_expires_at INTEGER, image_width INTEGER CHECK (image_width IS NULL OR image_width > 0), image_height INTEGER CHECK (image_height IS NULL OR image_height > 0),
  UNIQUE (file_id, workspace_id),
  UNIQUE (workspace_id, upload_operation_id),
  UNIQUE (workspace_id, display_name_key),
  UNIQUE (storage_key),
  FOREIGN KEY (workspace_id, created_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id),
  CHECK (
    (status = 'uploading'
      AND accepted_byte_size IS NULL
      AND storage_key IS NULL
      AND failure_code IS NULL
      AND representation_version IS NULL
      AND reservation_expires_at IS NOT NULL
      AND accepted_at IS NULL)
    OR
    (status = 'upload-failed'
      AND accepted_byte_size IS NULL
      AND failure_code IN ('upload-expired', 'upload-failed', 'size-mismatch', 'media-mismatch')
      AND representation_version IS NULL
      AND reservation_expires_at IS NULL
      AND accepted_at IS NULL)
    OR
    (status = 'processing'
      AND accepted_byte_size BETWEEN 1 AND declared_byte_size
      AND storage_key IS NOT NULL
      AND failure_code IS NULL
      AND representation_version IS NULL
      AND reservation_expires_at IS NULL
      AND accepted_at IS NOT NULL)
    OR
    (status = 'readable'
      AND accepted_byte_size BETWEEN 1 AND declared_byte_size
      AND storage_key IS NOT NULL
      AND failure_code IS NULL
      AND representation_version >= 1
      AND reservation_expires_at IS NULL
      AND accepted_at IS NOT NULL)
    OR
    (status = 'processing-failed'
      AND accepted_byte_size BETWEEN 1 AND declared_byte_size
      AND storage_key IS NOT NULL
      AND failure_code IN (
        'malformed-file',
        'encrypted-file',
        'processing-limit-exceeded',
        'processing-failed'
      )
      AND representation_version IS NULL
      AND reservation_expires_at IS NULL
      AND accepted_at IS NOT NULL)
  )
) WITHOUT ROWID;

CREATE TABLE workspace_former_slugs (
  slug TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  retired_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_forms (
  form_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  database_id TEXT NOT NULL UNIQUE REFERENCES workspace_databases(database_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  status TEXT NOT NULL CHECK (status IN ('draft', 'open', 'closed', 'archived')),
  published_revision INTEGER,
  form_json TEXT NOT NULL,
  last_operation_id TEXT NOT NULL
);

CREATE TABLE workspace_human_visits (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  user_id TEXT NOT NULL,
  visited_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_memberships (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  user_id TEXT NOT NULL REFERENCES "user"("id"),
  role TEXT NOT NULL CHECK (role IN ('owner', 'member')),
  status TEXT NOT NULL CHECK (status IN ('active', 'removed')),
  version INTEGER NOT NULL CHECK (version >= 1),
  joined_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE workspace_message_search_candidates (
  search_id TEXT NOT NULL
    REFERENCES workspace_message_search_sessions(search_id) ON DELETE CASCADE,
  ordinal INTEGER NOT NULL CHECK (ordinal BETWEEN 0 AND 99),
  message_id TEXT NOT NULL,
  PRIMARY KEY (search_id, ordinal),
  UNIQUE (search_id, message_id)
) WITHOUT ROWID;

CREATE TABLE workspace_message_search_continuations (
  token TEXT PRIMARY KEY NOT NULL,
  search_id TEXT NOT NULL
    REFERENCES workspace_message_search_sessions(search_id) ON DELETE CASCADE,
  message_offset INTEGER NOT NULL CHECK (
    message_offset BETWEEN 20 AND 80 AND message_offset % 20 = 0
  ),
  UNIQUE (search_id, message_offset)
) WITHOUT ROWID;

CREATE VIRTUAL TABLE workspace_message_search_fts USING fts5(
  message_id UNINDEXED,
  conversation_id UNINDEXED,
  owner_id UNINDEXED,
  visible_content,
  tokenize = 'unicode61 remove_diacritics 2'
);

CREATE TABLE workspace_message_search_records (
  message_id TEXT PRIMARY KEY NOT NULL,
  conversation_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  sequence INTEGER NOT NULL CHECK (sequence >= 1),
  author_kind TEXT NOT NULL CHECK (author_kind IN ('owner', 'agent', 'system')),
  author_id TEXT,
  author_profile_version INTEGER,
  visible_content TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  UNIQUE (conversation_id, sequence)
) WITHOUT ROWID;

CREATE TABLE workspace_message_search_sessions (
  search_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  query_fingerprint TEXT NOT NULL,
  candidate_count INTEGER NOT NULL CHECK (candidate_count BETWEEN 0 AND 100),
  capped INTEGER NOT NULL CHECK (capped IN (0, 1)),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL CHECK (expires_at > created_at)
) WITHOUT ROWID;

CREATE TABLE workspace_message_search_state (
  conversation_id TEXT PRIMARY KEY NOT NULL,
  indexed_through_sequence INTEGER NOT NULL CHECK (indexed_through_sequence >= 0),
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_observation_erasures (
  erasure_id INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL,
  connection_id TEXT,
  reason TEXT NOT NULL CHECK (reason IN (
    'disconnected', 'last-grant-revoked', 'uninstalled', 'workspace-deleted'
  )),
  queued_at INTEGER NOT NULL
);

CREATE TABLE workspace_plugin_activations (
  activation_id TEXT PRIMARY KEY NOT NULL,
  installation_id TEXT NOT NULL REFERENCES plugin_installations(installation_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'deactivated')),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  client_operation_id TEXT NOT NULL,
  activated_at INTEGER NOT NULL,
  deactivated_at INTEGER,
  updated_at INTEGER NOT NULL,
  UNIQUE (installation_id, workspace_id),
  UNIQUE (workspace_id, client_operation_id)
) WITHOUT ROWID;

CREATE TABLE workspace_proactive_settings (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  nudges_enabled INTEGER NOT NULL CHECK (nudges_enabled IN (0, 1)),
  daily_nudge_cap INTEGER NOT NULL CHECK (daily_nudge_cap BETWEEN 0 AND 24),
  quiet_hours_start TEXT NOT NULL CHECK (quiet_hours_start GLOB '[0-2][0-9]:[0-5][0-9]'),
  quiet_hours_end TEXT NOT NULL CHECK (quiet_hours_end GLOB '[0-2][0-9]:[0-5][0-9]'),
  default_proactive_agent_id TEXT REFERENCES agent_profiles(agent_id),
  dreaming_enabled INTEGER NOT NULL CHECK (dreaming_enabled IN (0, 1)),
  updated_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  updated_at INTEGER NOT NULL
, default_commitments_interest INTEGER NOT NULL DEFAULT 1
  CHECK (default_commitments_interest IN (0, 1)), evening_digest_at TEXT NOT NULL DEFAULT '18:00'
  CHECK (evening_digest_at GLOB '[0-2][0-9]:[0-5][0-9]')) WITHOUT ROWID;

CREATE TABLE workspace_reference_directory_revisions (
  workspace_id TEXT PRIMARY KEY NOT NULL REFERENCES workspaces(workspace_id),
  revision INTEGER NOT NULL CHECK (revision >= 1)
) WITHOUT ROWID;

CREATE TABLE "workspace_resource_user_event_outbox" (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  resource_kind TEXT NOT NULL
    CHECK (resource_kind IN ('design', 'site', 'form', 'database', 'tracker', 'document', 'dashboard')),
  resource_id TEXT NOT NULL
);

CREATE TABLE workspace_secrets (
  secret_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  created_by_user_id TEXT NOT NULL,
  environment_name TEXT NOT NULL,
  label TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version BETWEEN 1 AND 999999999),
  encrypted_value_json TEXT NOT NULL CHECK (json_valid(encrypted_value_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  revoked_at INTEGER, browser_origin TEXT DEFAULT NULL, kind TEXT NOT NULL DEFAULT 'secret'
  CHECK (kind IN ('secret', 'variable')), sensitive INTEGER DEFAULT NULL
  CHECK (
    (kind = 'secret' AND sensitive IS NULL)
    OR (kind = 'variable' AND COALESCE(sensitive IN (0, 1), 0))
  ), owner_user_id TEXT REFERENCES "user"(id), visibility TEXT NOT NULL DEFAULT 'workspace'
  CHECK (visibility IN ('personal', 'workspace')), shared_at INTEGER,
  FOREIGN KEY (workspace_id, created_by_user_id)
    REFERENCES workspace_memberships(workspace_id, user_id)
) WITHOUT ROWID;

CREATE TABLE workspace_service_administration_receipts (
  operation_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  fingerprint TEXT NOT NULL,
  action TEXT NOT NULL,
  actor_user_id TEXT NOT NULL REFERENCES "user"(id),
  actor_agent_id TEXT REFERENCES agent_profiles(agent_id),
  result_json TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE workspace_service_capability_grants (
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  revision_id TEXT NOT NULL,
  alias TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('database', 'tracker', 'calendar', 'file-read', 'file-upload', 'agent-invoke', 'plugin-tool')),
  target_id TEXT NOT NULL,
  operation TEXT NOT NULL,
  granted_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  created_at INTEGER NOT NULL,
  revoked_at INTEGER,
  revocation_reason TEXT CHECK (revocation_reason IN ('owner', 'superseded', 'reauthorized')),
  PRIMARY KEY (service_id, revision_id, alias, kind, target_id, operation)
);

CREATE TABLE workspace_service_configuration (
  service_id TEXT PRIMARY KEY REFERENCES workspace_services(service_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  values_json TEXT NOT NULL CHECK (json_valid(values_json)),
  operation_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_service_event_activation (
  service_id TEXT PRIMARY KEY NOT NULL REFERENCES workspace_services(service_id),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  activation_epoch INTEGER NOT NULL CHECK (activation_epoch BETWEEN 0 AND 2147483647),
  desired_state TEXT NOT NULL CHECK (desired_state IN ('enabled','paused','archived')),
  updated_at INTEGER NOT NULL CHECK (updated_at >= 0)
) WITHOUT ROWID;

CREATE TABLE workspace_service_flow_draft_history (
  service_id TEXT NOT NULL REFERENCES workspace_service_flow_drafts(service_id),
  revision INTEGER NOT NULL CHECK (revision >= 1),
  workspace_id TEXT NOT NULL,
  author_json TEXT NOT NULL CHECK (json_valid(author_json)),
  summary TEXT NOT NULL,
  node_ids_json TEXT NOT NULL CHECK (json_valid(node_ids_json)),
  published_number INTEGER,
  draft_json TEXT NOT NULL CHECK (json_valid(draft_json)),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (service_id, revision)
) WITHOUT ROWID;

CREATE TABLE workspace_service_flow_drafts (
  service_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES "user"(id),
  name TEXT NOT NULL,
  revision INTEGER NOT NULL CHECK (revision >= 1),
  draft_json TEXT NOT NULL CHECK (json_valid(draft_json)),
  -- The graph last published, to tell which steps changed since and need the Owner's review.
  published_graph_json TEXT CHECK (published_graph_json IS NULL OR json_valid(published_graph_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  archived_at INTEGER
) WITHOUT ROWID;

CREATE TABLE workspace_service_flow_runs (
  run_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  service_id TEXT NOT NULL,
  revision_number INTEGER NOT NULL,
  trigger_kind TEXT NOT NULL,
  trigger_label TEXT NOT NULL,
  test INTEGER NOT NULL CHECK (test IN (0, 1)),
  state TEXT NOT NULL
    CHECK (state IN ('running', 'waiting', 'succeeded', 'failed', 'uncertain', 'stopped', 'expired')),
  waiting_on TEXT CHECK (waiting_on IS NULL OR waiting_on IN ('owner', 'agent', 'time', 'computer')),
  started_at INTEGER NOT NULL,
  ended_at INTEGER,
  step_count INTEGER NOT NULL,
  error TEXT,
  search_text TEXT NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_service_flow_user_event_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  workspace_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  service_id TEXT NOT NULL,
  scope TEXT NOT NULL CHECK (scope IN ('draft', 'runs', 'inbox')),
  run_id TEXT
);

CREATE TABLE workspace_service_inbox_items (
  item_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  owner_user_id TEXT NOT NULL REFERENCES "user"(id),
  service_id TEXT NOT NULL,
  run_id TEXT NOT NULL,
  step_key TEXT NOT NULL,
  node_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('approval', 'input')),
  title TEXT NOT NULL,
  details TEXT NOT NULL,
  fields_json TEXT NOT NULL CHECK (json_valid(fields_json)),
  state TEXT NOT NULL CHECK (state IN ('waiting', 'answered', 'expired', 'cancelled')),
  created_at INTEGER NOT NULL,
  expires_at INTEGER NOT NULL,
  reminded_at INTEGER,
  answered_at INTEGER,
  answered_by_user_id TEXT,
  answer_json TEXT CHECK (answer_json IS NULL OR json_valid(answer_json))
) WITHOUT ROWID;

CREATE TABLE "workspace_service_ingress_diagnostics" (
  diagnostic_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  created_at INTEGER NOT NULL,
  result TEXT NOT NULL CHECK (result IN ('admitted','verification-rejected','invalid-request','body-too-large','request-timeout','service-unavailable','secret-unavailable','admission-conflict','ping-received','event-ignored','unconfirmed-received')),
  invocation_id TEXT,
  CHECK ((result = 'admitted') = (invocation_id IS NOT NULL))
);

CREATE TABLE workspace_service_ingress_policies (
  service_id TEXT PRIMARY KEY REFERENCES workspace_services(service_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  policy_json TEXT NOT NULL,
  operation_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE workspace_service_ingress_secrets (
  secret_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  created_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  version INTEGER NOT NULL CHECK (version BETWEEN 1 AND 999999999),
  encrypted_value_json TEXT NOT NULL CHECK (json_valid(encrypted_value_json)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  revoked_at INTEGER
) WITHOUT ROWID;

CREATE TABLE workspace_service_setup_observations (
  service_id TEXT PRIMARY KEY REFERENCES workspace_services(service_id),
  first_verified_delivery_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE workspace_service_tool_grants (
  service_id TEXT NOT NULL REFERENCES workspace_services(service_id),
  tool_name TEXT NOT NULL,
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  granted_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  created_at INTEGER NOT NULL,
  revoked_at INTEGER,
  PRIMARY KEY (service_id, tool_name, agent_id)
);

CREATE TABLE workspace_service_trigger_outbox (
  sequence INTEGER PRIMARY KEY AUTOINCREMENT,
  database_id TEXT NOT NULL,
  record_id TEXT NOT NULL,
  event TEXT NOT NULL CHECK (event IN ('added', 'changed', 'deleted')),
  before_json TEXT,
  after_json TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE workspace_service_trigger_subscriptions (
  service_id TEXT NOT NULL,
  trigger_index INTEGER NOT NULL CHECK (trigger_index BETWEEN 0 AND 7),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  kind TEXT NOT NULL CHECK (kind IN ('database', 'form', 'calendar')),
  -- The Database a database or form trigger watches, or the Owner a calendar trigger watches.
  target_id TEXT NOT NULL,
  form_id TEXT,
  settings_json TEXT NOT NULL CHECK (json_valid(settings_json)),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (service_id, trigger_index)
) WITHOUT ROWID;

CREATE TABLE workspace_services (
  service_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  name TEXT NOT NULL,
  created_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  creator_agent_id TEXT REFERENCES agent_profiles(agent_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'archived')),
  endpoint_id TEXT NOT NULL UNIQUE,
  endpoint_version INTEGER NOT NULL DEFAULT 1 CHECK (endpoint_version >= 1),
  prior_endpoint_id TEXT UNIQUE,
  prior_endpoint_until INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  archived_at INTEGER,
  CHECK ((status = 'active' AND archived_at IS NULL) OR (status = 'archived' AND archived_at IS NOT NULL)),
  CHECK ((prior_endpoint_id IS NULL AND prior_endpoint_until IS NULL) OR (prior_endpoint_id IS NOT NULL AND prior_endpoint_until IS NOT NULL))
);

CREATE TABLE workspace_sites (
  site_id TEXT PRIMARY KEY,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  version INTEGER NOT NULL CHECK(version >= 1),
  status TEXT NOT NULL CHECK(status IN ('active', 'deleted')),
  head_revision_id TEXT,
  metadata_json TEXT NOT NULL CHECK(json_valid(metadata_json)),
  last_operation_id TEXT NOT NULL
, deleted_at INTEGER, purged_at INTEGER);

CREATE TABLE workspace_skill_objects (
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  content_sha256 TEXT NOT NULL CHECK (length(content_sha256) = 64),
  byte_size INTEGER NOT NULL CHECK (byte_size >= 0),
  status TEXT NOT NULL CHECK (status IN ('reserved', 'retained')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, content_sha256)
) WITHOUT ROWID;

CREATE TABLE workspace_skill_versions (
  workspace_id TEXT NOT NULL,
  skill_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version > 0),
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  instructions_markdown TEXT NOT NULL,
  files_json TEXT NOT NULL,
  file_count INTEGER NOT NULL CHECK (file_count >= 0),
  author_user_id TEXT NOT NULL,
  author_agent_id TEXT,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (workspace_id, skill_id, version),
  FOREIGN KEY (workspace_id, skill_id) REFERENCES workspace_skills(workspace_id, skill_id)
) WITHOUT ROWID;

CREATE TABLE workspace_skills (
  skill_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  created_by_user_id TEXT NOT NULL REFERENCES "user"(id),
  client_operation_id TEXT NOT NULL,
  version INTEGER NOT NULL DEFAULT 1 CHECK (version > 0),
  name TEXT NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 120),
  description TEXT NOT NULL CHECK (length(trim(description)) BETWEEN 1 AND 600),
  instructions_markdown TEXT NOT NULL CHECK (length(trim(instructions_markdown)) BETWEEN 1 AND 32000),
  -- Original create payload is retained for truthful idempotent retries after later edits.
  create_content_json TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER, created_by_agent_id TEXT, files_json TEXT NOT NULL DEFAULT '[]' CHECK (json_valid(files_json) AND json_type(files_json) = 'array'), updated_by_user_id TEXT, updated_by_agent_id TEXT, origin_skill_version_id TEXT
  REFERENCES marketplace_skill_versions(skill_version_id), origin_workspace_version INTEGER
  CHECK (origin_workspace_version IS NULL OR origin_workspace_version > 0),
  UNIQUE (workspace_id, client_operation_id)
);

CREATE TABLE workspace_template_versions (
  template_id TEXT NOT NULL REFERENCES workspace_templates(template_id),
  version INTEGER NOT NULL CHECK (version >= 1),
  -- TemplateBundle JSON: Workspace-independent, local keys only.
  bundle_json TEXT NOT NULL CHECK (length(bundle_json) <= 4000000),
  includes_data INTEGER NOT NULL CHECK (includes_data IN (0, 1)),
  created_at INTEGER NOT NULL,
  PRIMARY KEY (template_id, version)
) WITHOUT ROWID;

CREATE TABLE "workspace_templates" (
  template_id TEXT PRIMARY KEY NOT NULL,
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  kind TEXT NOT NULL CHECK (kind IN ('design', 'database', 'tracker', 'form', 'site', 'workflow', 'document', 'bot', 'routine')),
  name TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 80),
  description TEXT NOT NULL DEFAULT '' CHECK (length(description) <= 500),
  status TEXT NOT NULL CHECK (status IN ('active', 'deleted')),
  current_version INTEGER NOT NULL CHECK (current_version >= 1),
  -- Saved Templates remember their source Resource for Update from source; installed ones remember
  -- the Published Template version they came from. Exactly one of the two is set. A Bot Template
  -- made in the wizard records source kind 'bot-draft' and its source Bot, or 'scratch'.
  source_kind TEXT,
  source_id TEXT,
  installed_from TEXT,
  creator_user_id TEXT,
  creator_agent_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, installed_definition_id TEXT,
  CHECK ((source_kind IS NULL) = (source_id IS NULL)),
  CHECK ((source_kind IS NULL) <> (installed_from IS NULL))
) WITHOUT ROWID;

CREATE TABLE workspace_vault_versions (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  version INTEGER NOT NULL,
  ever_maskable INTEGER NOT NULL DEFAULT 0 CHECK (ever_maskable IN (0, 1))
) WITHOUT ROWID;

CREATE TABLE workspaces (
  workspace_id TEXT PRIMARY KEY NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('personal')),
  status TEXT NOT NULL CHECK (status IN ('active', 'soft-deleted')),
  created_by_user_id TEXT NOT NULL REFERENCES "user"("id"),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL, design_renderer TEXT
  CHECK (design_renderer IS NULL OR design_renderer IN ('engine', 'dom')),
  UNIQUE (created_by_user_id, kind)
) WITHOUT ROWID;

CREATE TABLE x_connect_notices (
  x_user_id TEXT PRIMARY KEY NOT NULL,
  noticed_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE x_connections (
  user_id TEXT PRIMARY KEY NOT NULL REFERENCES "user"("id"),
  workspace_id TEXT NOT NULL REFERENCES workspaces(workspace_id),
  x_user_id TEXT NOT NULL,
  x_username TEXT NOT NULL,
  agent_id TEXT NOT NULL REFERENCES agent_profiles(agent_id),
  status TEXT NOT NULL CHECK (status IN ('active', 'revoked')),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE x_mention_cursor (
  bot_user_id TEXT PRIMARY KEY NOT NULL,
  since_post_id TEXT NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE x_mention_replies (
  mention_post_id TEXT NOT NULL REFERENCES x_mentions(post_id),
  ordinal INTEGER NOT NULL CHECK (ordinal >= 1),
  state TEXT NOT NULL CHECK (state IN ('posting', 'posted', 'uncertain', 'failed')),
  billing_operation_id TEXT NOT NULL,
  reply_post_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (mention_post_id, ordinal)
) WITHOUT ROWID;

CREATE TABLE x_mentions (
  post_id TEXT PRIMARY KEY NOT NULL,
  author_id TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (
    status IN ('received', 'ignored', 'dispatched', 'replied', 'unfunded', 'failed')
  ),
  user_id TEXT REFERENCES "user"("id"),
  workspace_id TEXT REFERENCES workspaces(workspace_id),
  agent_id TEXT REFERENCES agent_profiles(agent_id),
  supernala_conversation_id TEXT,
  answer_text TEXT,
  -- 'posting' is written before the X call; a lapsed 'posting' row has an unknown outcome and
  -- is never posted again, because a second post would charge the User twice.
  reply_state TEXT NOT NULL DEFAULT 'none' CHECK (reply_state IN ('none', 'posting', 'posted')),
  billing_operation_id TEXT,
  reply_charge TEXT,
  reply_post_id TEXT,
  failure_reason TEXT,
  attempts INTEGER NOT NULL DEFAULT 0,
  lease_until INTEGER NOT NULL DEFAULT 0,
  received_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
) WITHOUT ROWID;

CREATE TABLE x_post_cache (
  post_id TEXT PRIMARY KEY NOT NULL,
  author_id TEXT NOT NULL,
  author_username TEXT,
  text TEXT NOT NULL,
  conversation_id TEXT NOT NULL,
  in_reply_to_post_id TEXT,
  created_at INTEGER NOT NULL,
  cached_at INTEGER NOT NULL,
  -- When this post's direct replies were last searched; a recent search is reused from the
  -- cache instead of paying for the same replies again.
  replies_searched_at INTEGER
) WITHOUT ROWID;

CREATE UNIQUE INDEX "account_provider_account_idx" ON "account" ("providerId", "accountId");

CREATE INDEX account_study_queue_due ON account_study_queue (next_attempt_at);

CREATE INDEX "account_userId_idx" ON "account" ("userId");

CREATE INDEX agent_action_receipt_outbox_pending
  ON agent_action_receipt_outbox (delivered_at, created_at, receipt_id);

CREATE UNIQUE INDEX agent_agent_direct_active_pair
  ON agent_agent_direct_conversations (workspace_id, first_agent_id, second_agent_id)
  WHERE status = 'active';

CREATE INDEX agent_backends_workspace ON agent_backends (workspace_id, agent_id);

CREATE INDEX agent_browser_screenshot_grants_work
  ON agent_browser_screenshot_grants (agent_id, conversation_id, work_id, invocation_id);

CREATE INDEX agent_carousel_export_grants_work
  ON agent_carousel_export_grants (agent_id, conversation_id, work_id, invocation_id);

CREATE INDEX agent_document_export_grants_work
  ON agent_document_export_grants (agent_id, conversation_id, work_id, invocation_id);

CREATE INDEX agent_image_generation_grants_work
  ON agent_image_generation_grants (agent_id, conversation_id, work_id, invocation_id);

CREATE INDEX agent_pinned_resources_by_position
  ON agent_pinned_resources (owner_id, agent_id, position);

CREATE INDEX agent_plugin_grants_active_workspace_agent
  ON agent_plugin_grants (workspace_id, agent_id, connection_id)
  WHERE status = 'active';

CREATE INDEX agent_profiles_owner_updated ON agent_profiles (owner_id, updated_at DESC);

CREATE INDEX agent_question_turn_recoveries_due
  ON agent_question_turn_recoveries (status, next_attempt_at, question_id);

CREATE UNIQUE INDEX agent_questions_open_tool_call
  ON agent_questions (agent_id, thread_id, invoking_turn_id, tool_call_id)
  WHERE thread_id IS NOT NULL AND invoking_turn_id IS NOT NULL AND tool_call_id IS NOT NULL;

CREATE INDEX agent_questions_owner_conversation
  ON agent_questions (owner_id, conversation_id, created_at DESC);

CREATE INDEX agent_questions_pending_admission_watermark
  ON agent_questions (
    owner_id,
    conversation_id,
    status,
    purpose,
    admission_owner_message_sequence
  );

CREATE INDEX agent_questions_work_id ON agent_questions(agent_work_id)
  WHERE agent_work_id IS NOT NULL;

CREATE INDEX application_user_event_outbox_sequence
  ON application_user_event_outbox (sequence);

CREATE INDEX artifact_prepared_object_files_by_file
  ON artifact_prepared_object_files (workspace_id, file_id);

CREATE INDEX artifact_references_recovery
  ON artifact_references (status, updated_at, reference_id)
  WHERE status = 'prepared';

CREATE INDEX bot_area_understandings_workspace ON bot_area_understandings (workspace_id);

CREATE INDEX bot_chat_operations_owner_conversation
  ON bot_chat_operations (owner_id, conversation_id);

CREATE INDEX bot_connector_chats_conversation ON bot_connector_chats (conversation_id, status);

CREATE UNIQUE INDEX bot_connector_chats_external
  ON bot_connector_chats (connector_id, external_chat_id, external_thread_id);

CREATE INDEX bot_connector_guest_sessions_conversation
  ON bot_connector_guest_sessions (conversation_id, handed_to_owner_at);

CREATE INDEX bot_connector_guest_sessions_guest
  ON bot_connector_guest_sessions (connector_id, scope, external_user_id);

CREATE INDEX bot_connector_guest_turns_agent ON bot_connector_guest_turns (agent_id, created_at);

CREATE INDEX bot_connector_guest_turns_created ON bot_connector_guest_turns (created_at);

CREATE INDEX bot_connector_inbound_pending ON bot_connector_inbound (state, updated_at);

CREATE INDEX bot_connector_link_codes_connector ON bot_connector_link_codes (connector_id, status);

CREATE INDEX bot_connector_machine_approvals_agent
  ON bot_connector_machine_approvals (agent_id, status);

CREATE INDEX bot_connector_machine_approvals_chat
  ON bot_connector_machine_approvals (connector_id, scope, status);

CREATE INDEX bot_connector_machine_approvals_expiry
  ON bot_connector_machine_approvals (status, expires_at);

CREATE INDEX bot_connector_seen_last_seen ON bot_connector_seen (last_seen_at);

CREATE UNIQUE INDEX bot_connectors_live_agent_platform
  ON bot_connectors (workspace_id, agent_id, platform)
  WHERE status <> 'disconnected';

CREATE UNIQUE INDEX bot_connectors_live_bot
  ON bot_connectors (platform, external_bot_id)
  WHERE status <> 'disconnected';

CREATE INDEX bot_template_drafts_conversation
  ON bot_template_drafts (creator_conversation_id, creator_agent_id, status)
  WHERE creator_conversation_id IS NOT NULL;

CREATE INDEX browser_routine_runs_batch ON browser_routine_runs (batch_id, batch_index);

CREATE INDEX browser_routine_runs_routine ON browser_routine_runs (routine_id, started_at);

CREATE INDEX browser_routine_runs_workspace ON browser_routine_runs (workspace_id, started_at);

CREATE INDEX browser_routine_schedules_due ON browser_routine_schedules (status, next_run_at);

CREATE INDEX browser_routine_schedules_routine ON browser_routine_schedules (routine_id);

CREATE INDEX browser_routines_agent ON browser_routines (workspace_id, agent_id, status);

CREATE INDEX browser_routines_workspace ON browser_routines (workspace_id, status, updated_at);

CREATE INDEX browser_secret_inputs_available
  ON browser_secret_inputs (workspace_id, agent_id, conversation_id, environment_name, created_at DESC)
  WHERE consumed_at IS NULL;

CREATE INDEX browser_secret_inputs_ciphertext_expiry
  ON browser_secret_inputs (expires_at)
  WHERE encrypted_value_json IS NOT NULL;

CREATE INDEX browser_secret_inputs_temporary
  ON browser_secret_inputs (workspace_id, agent_id, environment_name, expires_at DESC)
  WHERE reusable = 1;

CREATE INDEX calendar_authorization_attempts_expiry
  ON calendar_authorization_attempts (expires_at);

CREATE UNIQUE INDEX calendar_event_links_external
  ON calendar_event_links (integration_id, external_event_id);

CREATE INDEX calendar_event_user_event_outbox_sequence
  ON calendar_event_user_event_outbox (sequence);

CREATE INDEX calendar_events_alerting_series ON calendar_events(updated_at, event_id) WHERE recurrence_rule IS NOT NULL AND status = 'confirmed' AND alert_minutes_before IS NOT NULL;

CREATE UNIQUE INDEX calendar_events_creation_operation ON calendar_events(owner_id, client_operation_id);

CREATE INDEX calendar_events_owner_creator ON calendar_events(owner_id, creator_agent_id, starts_at);

CREATE INDEX calendar_events_owner_service ON calendar_events(owner_id, creator_service_id, starts_at);

CREATE INDEX calendar_events_owner_span ON calendar_events(owner_id, starts_at);

CREATE UNIQUE INDEX calendar_events_series_occurrence ON calendar_events(owner_id, series_event_id, original_starts_at) WHERE series_event_id IS NOT NULL;

CREATE INDEX calendar_integrations_connected_by
  ON calendar_integrations (owner_id, connected_by_user_id);

CREATE INDEX calendar_integrations_owner ON calendar_integrations (owner_id, created_at);

CREATE UNIQUE INDEX calendar_integrations_owner_account
  ON calendar_integrations (owner_id, provider, external_account_id)
  WHERE external_account_id IS NOT NULL;

CREATE INDEX calendar_integrations_sync_due ON calendar_integrations (status, synced_at);

CREATE INDEX carousels_owner_live ON carousels (owner_id, updated_at) WHERE deleted_at IS NULL;

CREATE INDEX carousels_workspace_kind_live
  ON carousels (workspace_id, owner_id, kind, updated_at)
  WHERE deleted_at IS NULL;

CREATE INDEX ceramic_search_completion_recovery ON ceramic_search_attempts (state, updated_at, operation_id);

CREATE INDEX conversation_message_search_scope
  ON conversation_message_search_records (owner_id, conversation_id, sequence DESC);

CREATE INDEX conversation_projections_active_owner_updated
  ON conversation_projections (owner_id, updated_at DESC, conversation_id)
  WHERE status = 'active';

CREATE INDEX conversation_projections_owner_updated
  ON conversation_projections (owner_id, updated_at DESC);

CREATE INDEX conversation_read_states_conversation
  ON conversation_read_states (conversation_id, owner_id);

CREATE UNIQUE INDEX dashboards_owner_slug ON dashboards (owner_id, slug);

CREATE INDEX database_indexed_properties_building
  ON database_indexed_properties(requested_at, database_id, property)
  WHERE status = 'building';

CREATE INDEX database_record_values_order
  ON database_record_values(database_id, property, value, record_id);

CREATE INDEX database_records_live ON database_records(database_id, archived_at, record_id);

CREATE UNIQUE INDEX dataset_rows_creation_operation
  ON dataset_rows (owner_id, client_operation_id);

CREATE INDEX dataset_rows_owner_dataset_time
  ON dataset_rows (owner_id, dataset, recorded_at);

CREATE INDEX document_file_references_file ON document_file_references(file_id);

CREATE INDEX dream_reports_by_owner ON dream_reports (owner_id, created_at);

CREATE INDEX dream_skill_changes_by_agent
  ON dream_skill_changes (workspace_id, agent_id, created_at DESC);

CREATE INDEX dream_skill_changes_by_skill
  ON dream_skill_changes (workspace_id, skill_id, created_at DESC);

CREATE INDEX dream_suggestions_by_fingerprint
  ON dream_suggestions (owner_id, agent_id, fingerprint, status);

CREATE UNIQUE INDEX dream_suggestions_one_pending
  ON dream_suggestions (owner_id, agent_id, fingerprint) WHERE status = 'pending';

CREATE INDEX dream_suggestions_pending_by_owner
  ON dream_suggestions (owner_id, status, created_at);

CREATE UNIQUE INDEX form_submissions_canonical_operation ON form_submissions(operation_id) WHERE portal_authority_fingerprint IS NOT NULL;

CREATE INDEX form_submissions_recent ON form_submissions(form_id, submitted_at, record_id);

CREATE INDEX gateway_usage_operations_workspace_time
  ON gateway_usage_operations (workspace_id, recorded_at);

CREATE UNIQUE INDEX human_agent_direct_active_pair
  ON human_agent_direct_conversations (workspace_id, user_id, agent_id)
  WHERE status = 'active';

CREATE INDEX image_generation_operations_recovery
  ON image_generation_operations (updated_at, operation_id)
  WHERE state IN ('reserved', 'dispatching', 'settlement-pending', 'failed');

CREATE INDEX image_generation_operations_turn_reuse
  ON image_generation_operations (conversation_id, agent_id, turn_id, reuse_key)
  WHERE result_json IS NOT NULL;

CREATE INDEX inference_absorption_release_receipts
  ON inference_absorption_release_audit (receipt_at, operation_id);

CREATE INDEX inference_policy_waits_created_at
  ON inference_policy_waits (created_at, conversation_id, invocation_id);

CREATE INDEX machine_pairings_address ON machine_pairings (client_address_digest, created_at);

CREATE UNIQUE INDEX machine_pairings_pending_code
  ON machine_pairings (user_code)
  WHERE status = 'pending';

CREATE INDEX machine_people_user ON machine_people (user_id, machine_id);

CREATE UNIQUE INDEX machine_projects_active_path ON machine_projects (machine_id, path)
  WHERE archived_at IS NULL;

CREATE INDEX machine_projects_workspace ON machine_projects (workspace_id, created_at);

CREATE INDEX machine_session_participants_user
  ON machine_session_participants (workspace_id, user_id, session_id);

CREATE INDEX machine_session_tombstones_unpurged ON machine_session_tombstones (purged_at, deleted_at);

CREATE INDEX machine_sessions_machine ON machine_sessions (machine_id, last_activity_at);

CREATE INDEX machine_sessions_owner
  ON machine_sessions (workspace_id, owner_user_id, last_activity_at);

CREATE INDEX machine_sessions_parent
  ON machine_sessions (workspace_id, created_by_machine_session_id)
  WHERE created_by_machine_session_id IS NOT NULL;

CREATE INDEX machine_sessions_project ON machine_sessions (project_id, last_activity_at);

CREATE INDEX machine_sessions_workspace ON machine_sessions (workspace_id, last_activity_at);

CREATE INDEX machine_terminal_sessions_machine ON machine_terminal_sessions (machine_id, issued_at);

CREATE INDEX machine_tool_calls_machine_time ON machine_tool_calls (machine_id, created_at);

CREATE INDEX machine_tool_calls_target ON machine_tool_calls (target_id, target_machine_id);

CREATE INDEX machines_workspace_active ON machines (workspace_id, removed_at, created_at);

CREATE INDEX marketplace_authors_owner ON marketplace_authors (owner_user_id);

CREATE INDEX marketplace_invitations_email_due
  ON marketplace_invitations (email_next_attempt_at)
  WHERE email_status IN ('pending', 'sending', 'retry', 'uncertain');

CREATE INDEX marketplace_invitations_invitee
  ON marketplace_invitations (invitee_email, status);

CREATE UNIQUE INDEX marketplace_invitations_live
  ON marketplace_invitations (marketplace_id, invitee_email)
  WHERE status IN ('pending', 'accepted');

CREATE INDEX marketplace_invitations_member
  ON marketplace_invitations (invitee_user_id, status, marketplace_id)
  WHERE invitee_user_id IS NOT NULL;

CREATE UNIQUE INDEX marketplace_skill_reports_open_per_reporter
  ON marketplace_skill_reports (reporter_user_id, skill_definition_id)
  WHERE status = 'open';

CREATE INDEX marketplace_skill_reports_queue
  ON marketplace_skill_reports (status, created_at);

CREATE INDEX marketplace_skill_versions_current
  ON marketplace_skill_versions (skill_definition_id, status, version_ordinal DESC);

CREATE UNIQUE INDEX marketplace_skill_versions_publish_operation
  ON marketplace_skill_versions (published_by_user_id, publish_operation_id)
  WHERE publish_operation_id IS NOT NULL;

CREATE INDEX marketplace_skill_versions_publisher
  ON marketplace_skill_versions (published_by_user_id, published_at)
  WHERE published_by_user_id IS NOT NULL;

CREATE INDEX marketplace_template_definitions_catalog
  ON marketplace_template_definitions (marketplace_id, status, kind, updated_at DESC);

CREATE INDEX marketplace_template_definitions_publisher
  ON marketplace_template_definitions (publisher_namespace, trust_class);

CREATE UNIQUE INDEX marketplace_template_reports_open_per_reporter
  ON marketplace_template_reports (reporter_user_id, template_definition_id)
  WHERE status = 'open';

CREATE INDEX marketplace_template_reports_queue
  ON marketplace_template_reports (status, created_at);

CREATE UNIQUE INDEX marketplace_template_versions_publish_operation
  ON marketplace_template_versions (published_by_user_id, publish_operation_id);

CREATE INDEX marketplace_template_versions_publisher
  ON marketplace_template_versions (published_by_user_id, published_at);

CREATE INDEX member_pinned_agents_by_position
  ON member_pinned_agents (owner_id, user_id, position);

CREATE INDEX memory_edges_identity
  ON memory_edges (owner_id, agent_id, relation)
  WHERE relation IN ('sameAs', 'contradicts');

CREATE INDEX memory_edges_target ON memory_edges (owner_id, agent_id, to_kind, to_id);

CREATE INDEX memory_mutation_proposals_owner_status
  ON memory_mutation_proposals (owner_id, status, created_at DESC);

CREATE INDEX memory_nodes_active_agent_recent
  ON memory_nodes (owner_id, scope_kind, scope_id, updated_at DESC, memory_id)
  WHERE status = 'active';

CREATE INDEX memory_nodes_agent_kind
  ON memory_nodes (owner_id, scope_id, kind, status, updated_at DESC);

CREATE INDEX memory_nodes_legacy_unprocessed
  ON memory_nodes (owner_id, scope_id, created_at)
  WHERE kind = 'legacy-note' AND dream_processed_at IS NULL AND status = 'active';

CREATE INDEX memory_nodes_owner_updated ON memory_nodes (owner_id, updated_at DESC);

CREATE INDEX memory_nodes_source_key
  ON memory_nodes (owner_id, source_key)
  WHERE source_key IS NOT NULL;

CREATE INDEX memory_records_active_agent_recent
  ON memory_records (owner_id, scope_kind, scope_id, updated_at DESC, memory_id)
  WHERE status = 'active';

CREATE INDEX memory_records_owner_updated ON memory_records (owner_id, updated_at DESC);

CREATE INDEX memory_records_scope ON memory_records (owner_id, scope_kind, scope_id, status);

CREATE INDEX monetization_allowance_waits_by_workspace
  ON monetization_allowance_waits (workspace_id, created_at, conversation_id);

CREATE INDEX monetization_allowance_waits_by_workspace_unit
  ON monetization_allowance_waits
    (workspace_id, feature_key, usage_unit, required_entitlement_key, created_at, conversation_id);

CREATE UNIQUE INDEX monetization_funding_wakes_configured_identity
  ON monetization_funding_wakes
    (workspace_id, feature_key, usage_unit, required_entitlement_key)
  WHERE credit_identity_kind = 'configured-feature';

CREATE UNIQUE INDEX monetization_funding_wakes_legacy_identity
  ON monetization_funding_wakes (workspace_id, usage_unit)
  WHERE credit_identity_kind = 'retained-legacy';

CREATE INDEX monetization_usage_facts_operational_evidence
  ON monetization_usage_facts(evidence_quality, operation_id);

CREATE INDEX notification_channel_link_tokens_user
  ON notification_channel_link_tokens (user_id, kind, created_at);

CREATE UNIQUE INDEX notification_channels_active_address
  ON notification_channels(kind, address) WHERE status = 'active';

CREATE INDEX notification_channels_address
  ON notification_channels (kind, address, status);

CREATE INDEX option_a_release_observations_by_time
  ON option_a_release_observations (release_id, observed_at, stage_percentage);

CREATE INDEX option_a_release_request_samples_by_window
  ON option_a_release_request_samples (
    release_id, worker_version_id, observed_at, duration_millis
  );

CREATE INDEX owner_pinned_agents_by_position ON owner_pinned_agents (owner_id, position);

CREATE INDEX owner_workspace_file_message_intents_recovery
  ON owner_workspace_file_message_intents (status, updated_at, client_operation_id)
  WHERE status = 'pending';

CREATE INDEX paid_work_operations_operational_state_updated
  ON paid_work_operations(state, updated_at);

CREATE INDEX paid_work_operations_recovery
  ON paid_work_operations (state, updated_at, workspace_id, operation_id);

CREATE INDEX plugin_approvals_pending_invocation_created
  ON plugin_approvals (invocation_id, created_at DESC)
  WHERE status = 'pending';

CREATE INDEX plugin_approvals_turn_reuse
  ON plugin_approvals (grant_id, connection_id, approval_scope, status);

CREATE INDEX plugin_auth_setup_attempts_activation
  ON plugin_auth_setup_attempts (activation_id, state, created_at);

CREATE INDEX plugin_behavior_source_items_due
  ON plugin_behavior_source_items (status, next_attempt_at);

CREATE INDEX plugin_behavior_source_registrations_account
  ON plugin_behavior_source_registrations (adapter, external_account, status);

CREATE INDEX plugin_behavior_source_registrations_due
  ON plugin_behavior_source_registrations (status, kind, next_poll_at);

CREATE INDEX plugin_behavior_source_registrations_workspace
  ON plugin_behavior_source_registrations (workspace_id, plugin_definition_id, status);

CREATE INDEX plugin_call_failures_open_by_tool
  ON plugin_call_failures(connection_id, tool_id, status, recorded_at);

CREATE INDEX plugin_connection_monitoring_outbox_due
  ON plugin_connection_monitoring_outbox(status, next_attempt_at, connection_id);

CREATE INDEX plugin_connection_monitoring_workspace
  ON plugin_connection_monitoring(workspace_id, desired_state, connection_id);

CREATE INDEX plugin_connections_activation_status
  ON plugin_connections (activation_id, status, created_at);

CREATE INDEX plugin_connections_owner_status
  ON plugin_connections (owner_user_id, status, activation_id);

CREATE INDEX plugin_device_oauth_attempts_due
  ON plugin_device_oauth_attempts (next_poll_at, last_outcome);

CREATE INDEX plugin_event_outbox_pending
  ON plugin_event_outbox (delivered_at, sequence);

CREATE INDEX plugin_follow_up_monitors_by_connection
  ON plugin_follow_up_monitors(connection_id, status);

CREATE INDEX plugin_follow_up_monitors_by_invocation
  ON plugin_follow_up_monitors(write_invocation_id);

CREATE INDEX plugin_follow_up_monitors_due
  ON plugin_follow_up_monitors(status, next_check_at);

CREATE INDEX plugin_gmail_mailbox_push_sources ON plugin_gmail_mailboxes(watch_project_digest,mailbox_address,expires_at,connection_id);

CREATE UNIQUE INDEX plugin_installations_active_definition
  ON plugin_installations (user_id, plugin_definition_id)
  WHERE status = 'active';

CREATE UNIQUE INDEX plugin_invocation_attempts_disposable_sandbox
ON plugin_invocation_attempts(code_sandbox_id)
WHERE code_sandbox_id NOT GLOB 'work-session-*';

CREATE INDEX plugin_invocation_attempts_work_sandbox
ON plugin_invocation_attempts(code_sandbox_id, code_sandbox_generation);

CREATE UNIQUE INDEX plugin_invocations_logical_operation
  ON plugin_invocations (workspace_id, agent_id, conversation_id, logical_operation_id)
  WHERE logical_operation_id IS NOT NULL;

CREATE INDEX plugin_machine_approvals_session
  ON plugin_machine_approvals (session_id, status, created_at);

CREATE INDEX plugin_machine_approvals_turn
  ON plugin_machine_approvals (session_id, turn_id, status);

CREATE INDEX plugin_machine_connection_access_connection
  ON plugin_machine_connection_access (connection_id, machine_id);

CREATE INDEX plugin_machine_tool_audit_history
  ON plugin_machine_tool_audit (tool_call_id, recorded_at);

CREATE INDEX plugin_machine_tool_calls_history
  ON plugin_machine_tool_calls (machine_id, created_at, tool_call_id);

CREATE INDEX plugin_marketplaces_owner
  ON plugin_marketplaces (owner_user_id, status)
  WHERE owner_user_id IS NOT NULL;

CREATE INDEX plugin_normalized_event_expiry ON plugin_normalized_events(expires_at,event_id) WHERE payload_json IS NOT NULL;

CREATE INDEX plugin_oauth_apps_workspace_provider
  ON plugin_oauth_apps (workspace_id, provider_registration_id, status, created_at);

CREATE INDEX plugin_oauth_provider_definitions_active_identity
  ON plugin_oauth_provider_definitions
    (status, provider, resource_identity, provider_definition_digest);

CREATE UNIQUE INDEX plugin_oauth_provider_definitions_digest_revision
  ON plugin_oauth_provider_definitions (provider_definition_digest, revision);

CREATE INDEX plugin_oauth_refresh_operations_connection_phase
  ON plugin_oauth_refresh_operations (connection_id, phase, updated_at);

CREATE INDEX plugin_oauth_registration_material_sources_active
  ON plugin_oauth_registration_material_sources
    (provider_registration_id, status, source_revision, material_version);

CREATE INDEX plugin_oauth_revocation_operations_phase
  ON plugin_oauth_revocation_operations (phase, updated_at, connection_id);

CREATE UNIQUE INDEX plugin_oauth_runtime_attempts_connection
  ON plugin_oauth_runtime_attempts (connection_id) WHERE connection_id IS NOT NULL;

CREATE INDEX plugin_oauth_runtime_attempts_phase
  ON plugin_oauth_runtime_attempts (phase, updated_at, oauth_attempt_id);

CREATE INDEX plugin_result_files_agent_listing
  ON plugin_result_files (workspace_id, agent_id, created_at DESC);

CREATE INDEX plugin_service_event_delivery_capacity ON plugin_service_event_deliveries(subscription_id,state);

CREATE INDEX plugin_service_event_delivery_due ON plugin_service_event_deliveries(state,next_attempt_at,delivery_id);

CREATE INDEX plugin_service_event_delivery_receipts ON plugin_service_event_deliveries(event_id,subscription_id,state);

CREATE INDEX plugin_service_event_owner_directory ON plugin_service_event_subscriptions(workspace_id, owner_user_id, service_id, trigger_index);

CREATE INDEX plugin_service_event_source_subscribers ON plugin_service_event_subscriptions(connection_id, desired_state, subscription_id);

CREATE INDEX plugin_service_tool_audit_history ON plugin_service_tool_audit(tool_call_id,recorded_at);

CREATE INDEX plugin_service_tool_bindings_source ON plugin_service_tool_bindings(connection_id, connection_revision, service_id);

CREATE INDEX plugin_service_tool_calls_history ON plugin_service_tool_calls(service_id,created_at,tool_call_id);

CREATE INDEX plugin_tool_calls_connection_created ON plugin_tool_calls (connection_id, created_at);

CREATE UNIQUE INDEX plugin_user_event_outbox_pending_usage
  ON plugin_user_event_outbox (workspace_id, user_id)
  WHERE change_kind = 'usage';

CREATE INDEX plugin_user_event_outbox_sequence
  ON plugin_user_event_outbox (sequence);

CREATE INDEX plugin_versions_installable
  ON plugin_versions (plugin_definition_id, status, release_date DESC);

CREATE INDEX plugin_versions_oauth_definition_authority
  ON plugin_versions
    (provider_definition_digest, provider_definition_revision, status, review_status);

CREATE INDEX plugin_versions_oauth_registration_authority
  ON plugin_versions
    (provider_registration_id, provider_registration_authority_revision);

CREATE INDEX plugin_work_approvals_protocol_work ON plugin_work_approvals(protocol, work_id);

CREATE INDEX plugin_work_approvals_work_id ON plugin_work_approvals(work_id);

CREATE INDEX portal_collaboration_home ON portal_collaboration_routes(home_workspace_id, portal_id);

CREATE INDEX portal_item_manager_discovery_active ON portal_item_manager_discovery(user_id, active, kind, item_id);

CREATE INDEX portal_member_discovery_active ON portal_member_discovery(user_id, active, portal_id);

CREATE INDEX portal_request_windows_expiry ON portal_request_windows(minute);

CREATE INDEX portal_resource_navigation ON portal_resource_bindings(portal_id, resource_id);

CREATE INDEX portals_owner ON portals(workspace_id, owner_user_id, status, created_at);

CREATE INDEX proactive_action_receipts_conversation
  ON proactive_action_receipts (owner_id, conversation_id, created_at);

CREATE INDEX proactive_pauses_active ON proactive_pauses (workspace_id, resumed_at, until_at);

CREATE INDEX provider_registrations_oauth_authority
  ON provider_registrations
    (oauth_provider_definition_digest, oauth_provider_definition_revision,
     oauth_authority_revision, status);

CREATE INDEX push_subscriptions_user_status
  ON push_subscriptions (user_id, status, subscription_id);

CREATE INDEX resource_access_grants_grantee
  ON resource_access_grants (workspace_id, grantee_kind, grantee_id, kind);

CREATE INDEX resource_access_owner
  ON resource_access (workspace_id, owner_user_id, kind, level);

CREATE INDEX resource_ancestors_by_ancestor
  ON resource_ancestors (workspace_id, ancestor_kind, ancestor_id);

CREATE INDEX resource_edges_by_parent ON resource_edges (workspace_id, parent_kind, parent_id, via);

CREATE UNIQUE INDEX result_finalization_owner_turn
  ON result_only_finalization_calls (workspace_id, owner_turn, agent_id)
  WHERE funding_purpose = 'result-finalization';

CREATE INDEX result_only_finalization_recovery
  ON result_only_finalization_calls (completed_at, last_checked_at, admitted_at, operation_id);

CREATE INDEX retrieval_embedding_jobs_pending
  ON retrieval_embedding_jobs (status, next_attempt_at, entity_kind, entity_id);

CREATE INDEX router_ledger_operations_customer
  ON router_ledger_operations(external_customer_id, recorded_at);

CREATE INDEX router_ledger_operations_unsettled
  ON router_ledger_operations(status, recorded_at) WHERE status = 'recorded' AND mode = 'enforce';

CREATE INDEX router_ledger_operations_workspace_activity
  ON router_ledger_operations(workspace_id, activity_kind, activity_id);

CREATE INDEX router_ledger_operations_workspace_agent
  ON router_ledger_operations(workspace_id, agent_id, recorded_at);

CREATE INDEX router_ledger_operations_workspace_time
  ON router_ledger_operations(workspace_id, recorded_at);

CREATE INDEX "session_userId_idx" ON "session" ("userId");

CREATE INDEX site_authoring_editor ON site_authoring_sessions(editor_workspace_id, editor_agent_id, editor_work_id);

CREATE INDEX site_capture_claim_reference ON site_capture_canonical_claims(home_workspace_id, site_id, capture_id);

CREATE UNIQUE INDEX site_capture_original_operation ON site_capture_abandonments(workspace_id, site_id, client_operation_id);

CREATE INDEX site_data_refreshes_due ON site_data_refreshes(due_at, site_id);

CREATE INDEX site_data_sources_source ON site_data_sources(source_kind, source_id, site_id);

CREATE INDEX site_delivery_tickets_expiry ON site_delivery_tickets(expires_at);

CREATE INDEX site_designs_workspace ON site_designs (workspace_id);

CREATE UNIQUE INDEX site_exposures_active_name ON site_exposures(site_id, name) WHERE revoked_at IS NULL;

CREATE INDEX site_exposures_resource ON site_exposures(kind, resource_id) WHERE revoked_at IS NULL;

CREATE INDEX site_hostname_releases_hostname ON site_hostname_releases(hostname, released_at);

CREATE INDEX site_hostnames_site ON site_hostnames(site_id);

CREATE INDEX site_revisions_capture_reference ON site_revisions(workspace_id, site_id, json_extract(revision_json, '$.source.captureId'));

CREATE INDEX site_revisions_history ON site_revisions(workspace_id, site_id, created_at, revision_id);

CREATE INDEX site_storage_workspace ON site_storage_objects(workspace_id, status);

CREATE INDEX site_view_tokens_expiry ON site_view_tokens(expires_at);

CREATE INDEX social_accounts_provider ON social_accounts(platform, provider_account_id);

CREATE INDEX social_accounts_workspace ON social_accounts(workspace_id, account_id);

CREATE INDEX social_activity_log ON social_activity(workspace_id, requested_at DESC, action_id);

CREATE INDEX social_comment_syncs_due ON social_comment_syncs(synced_at);

CREATE INDEX social_comments_inbox ON social_comments(workspace_id, from_account, status, published_at DESC, comment_id);

CREATE INDEX social_comments_thread ON social_comments(account_id, provider_parent_id);

CREATE INDEX social_follower_snapshots_day ON social_follower_snapshots(day);

CREATE INDEX social_oauth_expiry ON social_oauth_attempts(expires_at);

CREATE INDEX social_oauth_grants_user ON social_oauth_grants(user_id, revoked_at);

CREATE INDEX social_oauth_requests_expiry ON social_oauth_requests(expires_at);

CREATE INDEX social_oauth_tokens_grant ON social_oauth_tokens(grant_id, kind);

CREATE INDEX social_post_schedules_due ON social_post_schedules(state, publish_at);

CREATE INDEX social_posts_history ON social_posts(workspace_id, created_at DESC, post_id);

CREATE INDEX social_publish_checks_due ON social_publish_checks(next_check_at);

CREATE INDEX social_workspace_invitations_email ON social_workspace_invitations(email, status);

CREATE UNIQUE INDEX social_workspace_invitations_pending
  ON social_workspace_invitations(social_workspace_id, email) WHERE status = 'pending';

CREATE INDEX social_workspace_members_user ON social_workspace_members(user_id, status);

CREATE INDEX success_billing_absorbed_snapshot
  ON success_billing_operations(operation_id, admitted_at)
  WHERE state = 'absorbed';

CREATE INDEX success_billing_customer_unsettled
  ON success_billing_operations(external_customer_id, feature_key, admitted_at)
  WHERE state IN ('admitted', 'debit-pending');

CREATE INDEX success_billing_pending_debits ON success_billing_operations(updated_at, operation_id)
  WHERE state = 'debit-pending';

CREATE INDEX success_billing_unfinished_snapshot
  ON success_billing_operations(operation_id, admitted_at)
  WHERE state IN ('admitted', 'debit-pending');

CREATE INDEX success_inference_rating_recovery
  ON success_inference_rating (billing_recorded_at, last_checked_at, admitted_at, operation_id);

CREATE INDEX team_conversation_humans_user
  ON team_conversation_humans (workspace_id, user_id, status, conversation_id);

CREATE INDEX team_member_removal_closures_due
  ON team_member_removal_closures (status, next_attempt_at)
  WHERE status = 'pending';

CREATE INDEX team_workspace_invitations_email
  ON team_workspace_invitations (email, status, workspace_id);

CREATE UNIQUE INDEX team_workspace_invitations_pending
  ON team_workspace_invitations (workspace_id, email)
  WHERE status = 'pending';

CREATE UNIQUE INDEX team_workspace_members_single_owner
  ON team_workspace_members (workspace_id)
  WHERE role = 'owner' AND status = 'active';

CREATE INDEX team_workspace_members_user
  ON team_workspace_members (user_id, status, workspace_id);

CREATE UNIQUE INDEX team_workspaces_slug ON team_workspaces (slug) WHERE slug IS NOT NULL;

CREATE UNIQUE INDEX tracker_records_creation_operation
  ON tracker_records (tracker_id, client_operation_id);

CREATE INDEX tracker_records_live
  ON tracker_records (tracker_id, collection, created_at)
  WHERE deleted_at IS NULL;

CREATE INDEX tracker_records_owner ON tracker_records (owner_id, tracker_id);

CREATE UNIQUE INDEX trackers_owner_slug ON trackers (owner_id, slug);

CREATE INDEX vault_variable_reveals_entry
  ON vault_variable_reveals (workspace_id, secret_id, revealed_at);

CREATE INDEX "verification_identifier_idx" ON "verification" ("identifier");

CREATE INDEX wasm_computer_output_exports_file ON wasm_computer_output_exports(file_id);

CREATE INDEX watch_assignment_repair_queue_due ON watch_assignment_repair_queue (next_attempt_at);

CREATE INDEX watch_plan_posts_by_date ON watch_plan_posts (local_date);

CREATE INDEX watch_profile_queue_due ON watch_profile_queue (next_attempt_at);

CREATE INDEX watch_suggestion_activations_due
  ON watch_suggestion_activations (next_attempt_at) WHERE finished_at IS NULL;

CREATE INDEX web_search_operations_owner_attempts
  ON web_search_operations (workspace_id, admitted_at, state, operation_id);

CREATE INDEX web_search_operations_recovery
  ON web_search_operations (state, execution_lease_expires_at, updated_at, operation_id);

CREATE INDEX web_search_orphan_release_claims_pending
  ON web_search_orphan_release_claims (release_completed_at, claimed_at, operation_id);

CREATE INDEX work_memory_search_scope ON work_memory_search_records(owner_id, workspace_id, agent_id, status);

CREATE INDEX work_preservation_absorption
  ON result_only_finalization_calls (funding_purpose, completed_at, admitted_at);

CREATE UNIQUE INDEX work_preservation_progress
  ON result_only_finalization_calls (workspace_id, owner_turn, agent_id, preservation_progress)
  WHERE funding_purpose = 'work-preservation';

CREATE INDEX workspace_agents_workspace
  ON workspace_agents (workspace_id, agent_id);

CREATE INDEX workspace_computer_allowance_waits_funding
  ON workspace_computer_allowance_waits
    (workspace_id, feature_key, usage_unit, required_entitlement_key, created_at);

CREATE INDEX workspace_computer_file_grants_active
  ON workspace_computer_file_grants (workspace_id, status, file_id);

CREATE INDEX workspace_computer_financial_stop_receipts_recovery
  ON workspace_computer_financial_stop_receipts (state, updated_at, operation_id);

CREATE INDEX workspace_computer_funding_segments_recovery
  ON workspace_computer_funding_segments (state, updated_at, workspace_id, operation_id);

CREATE INDEX workspace_computer_output_exports_job ON workspace_computer_output_exports (workspace_id, job_id, output_index);

CREATE INDEX workspace_computer_segments_operational_state
ON workspace_computer_funding_segments(state, operation_id);

CREATE INDEX workspace_conversation_kinds_workspace_kind
  ON workspace_conversation_kinds (workspace_id, kind, conversation_id);

CREATE INDEX workspace_conversations_workspace
  ON workspace_conversations (workspace_id, conversation_id);

CREATE UNIQUE INDEX workspace_dashboards_active_slug
  ON workspace_dashboards(workspace_id, slug) WHERE archived_at IS NULL;

CREATE UNIQUE INDEX workspace_dashboards_source_tracker
  ON workspace_dashboards(source_tracker_id) WHERE source_tracker_id IS NOT NULL;

CREATE INDEX workspace_dashboards_workspace
  ON workspace_dashboards(workspace_id, archived_at, updated_at);

CREATE INDEX workspace_databases_workspace ON workspace_databases(workspace_id, archived_at, database_id);

CREATE INDEX workspace_documents_library
  ON workspace_documents(workspace_id, status, updated_at DESC, document_id);

CREATE INDEX workspace_file_folder_entries_folder
  ON workspace_file_folder_entries (workspace_id, folder_id);

CREATE UNIQUE INDEX workspace_file_folders_active_sibling_name
  ON workspace_file_folders (workspace_id, ifnull(parent_folder_id, ''), name_key)
  WHERE deleted_at IS NULL;

CREATE INDEX workspace_file_folders_parent
  ON workspace_file_folders (workspace_id, parent_folder_id, deleted_at);

CREATE INDEX workspace_file_grants_agent_fingerprint
  ON workspace_file_grants(agent_id)
  WHERE agent_id IS NOT NULL;

CREATE UNIQUE INDEX workspace_file_grants_agent_route
  ON workspace_file_grants (file_id, agent_id)
  WHERE scope_kind = 'agent';

CREATE INDEX workspace_file_grants_authorized_agent
  ON workspace_file_grants (workspace_id, agent_id, status, file_id)
  WHERE scope_kind = 'agent';

CREATE INDEX workspace_file_grants_authorized_conversation
  ON workspace_file_grants (workspace_id, conversation_id, status, file_id)
  WHERE scope_kind = 'conversation';

CREATE INDEX workspace_file_grants_conversation_fingerprint
  ON workspace_file_grants(conversation_id)
  WHERE conversation_id IS NOT NULL;

CREATE UNIQUE INDEX workspace_file_grants_conversation_route
  ON workspace_file_grants (file_id, conversation_id)
  WHERE scope_kind = 'conversation';

CREATE INDEX workspace_file_processing_jobs_ready
  ON workspace_file_processing_jobs (status, available_at, workspace_id, file_id);

CREATE INDEX workspace_file_representation_reservations_by_workspace
  ON workspace_file_representation_reservations (workspace_id, status, file_id, version);

CREATE INDEX workspace_file_representations_workspace
  ON workspace_file_representations (workspace_id, file_id, version);

CREATE INDEX workspace_file_share_intents_recovery
  ON workspace_file_share_intents (status, updated_at, share_intent_id)
  WHERE status IN ('pending', 'grant-active');

CREATE INDEX workspace_file_spreadsheet_representations_workspace
  ON workspace_file_spreadsheet_representations (workspace_id, file_id, representation_version);

CREATE INDEX workspace_file_text_backfill_ready
  ON workspace_file_text_backfill_jobs(status, available_at, file_id, version);

CREATE INDEX workspace_file_text_chunks_scope ON workspace_file_text_chunks(scope_key, byte_offset);

CREATE INDEX workspace_file_tombstones_unpurged
  ON workspace_file_tombstones (deleted_at) WHERE purged_at IS NULL;

CREATE INDEX workspace_file_user_event_outbox_sequence
  ON workspace_file_user_event_outbox (sequence);

CREATE INDEX workspace_files_browse_name
  ON workspace_files (workspace_id, display_name_key, file_id);

CREATE INDEX workspace_files_machine_creator
  ON workspace_files(workspace_id, created_by_machine_id, file_id)
  WHERE created_by_machine_id IS NOT NULL;

CREATE INDEX workspace_files_machine_session
  ON workspace_files (machine_session_id) WHERE machine_session_id IS NOT NULL;

CREATE INDEX workspace_files_operational_projection
ON workspace_files(workspace_id, source_provenance, status);

CREATE INDEX workspace_files_service_creator ON workspace_files(workspace_id, created_by_service_id, file_id) WHERE created_by_service_id IS NOT NULL;

CREATE INDEX workspace_files_temporary_expiry
  ON workspace_files (temporary_expires_at) WHERE temporary_expires_at IS NOT NULL;

CREATE INDEX workspace_files_workspace_status
  ON workspace_files (workspace_id, status, created_at, file_id);

CREATE INDEX workspace_former_slugs_workspace ON workspace_former_slugs (workspace_id, retired_at);

CREATE INDEX workspace_forms_library ON workspace_forms(workspace_id, status, form_id);

CREATE INDEX workspace_memberships_user_status
  ON workspace_memberships (user_id, status, workspace_id);

CREATE INDEX workspace_message_search_scope
  ON workspace_message_search_records (owner_id, conversation_id, created_at DESC);

CREATE INDEX workspace_message_search_sessions_expiry
  ON workspace_message_search_sessions (expires_at);

CREATE INDEX workspace_observation_erasures_queue
  ON workspace_observation_erasures (erasure_id);

CREATE UNIQUE INDEX workspace_secrets_active_personal_name
  ON workspace_secrets (workspace_id, owner_user_id, environment_name)
  WHERE revoked_at IS NULL AND visibility = 'personal';

CREATE UNIQUE INDEX workspace_secrets_active_shared_name
  ON workspace_secrets (workspace_id, environment_name)
  WHERE revoked_at IS NULL AND visibility = 'workspace';

CREATE INDEX workspace_secrets_workspace
  ON workspace_secrets (workspace_id, revoked_at, environment_name);

CREATE INDEX workspace_service_agent_tools ON workspace_service_tool_grants(agent_id, service_id, tool_name) WHERE revoked_at IS NULL;

CREATE INDEX workspace_service_current_capabilities ON workspace_service_capability_grants(service_id, revision_id, kind, target_id, operation) WHERE revoked_at IS NULL;

CREATE UNIQUE INDEX workspace_service_flow_draft_names
  ON workspace_service_flow_drafts(workspace_id, name) WHERE archived_at IS NULL;

CREATE INDEX workspace_service_flow_drafts_workspace
  ON workspace_service_flow_drafts(workspace_id, updated_at DESC);

CREATE INDEX workspace_service_flow_runs_service
  ON workspace_service_flow_runs(workspace_id, service_id, started_at DESC);

CREATE INDEX workspace_service_flow_runs_state
  ON workspace_service_flow_runs(workspace_id, state, started_at DESC);

CREATE INDEX workspace_service_flow_runs_workspace
  ON workspace_service_flow_runs(workspace_id, started_at DESC);

CREATE INDEX workspace_service_inbox_reminders
  ON workspace_service_inbox_items(state, created_at) WHERE state = 'waiting' AND reminded_at IS NULL;

CREATE INDEX workspace_service_inbox_run ON workspace_service_inbox_items(run_id, step_key);

CREATE INDEX workspace_service_inbox_waiting
  ON workspace_service_inbox_items(workspace_id, state, created_at DESC);

CREATE INDEX workspace_service_ingress_diagnostics_window ON workspace_service_ingress_diagnostics(workspace_id,service_id,created_at DESC,diagnostic_id DESC);

CREATE INDEX workspace_service_ingress_secret_scope ON workspace_service_ingress_secrets(service_id, revoked_at);

CREATE INDEX workspace_service_trigger_targets
  ON workspace_service_trigger_subscriptions(kind, target_id);

CREATE UNIQUE INDEX workspace_services_active_name ON workspace_services(workspace_id, name) WHERE status = 'active';

CREATE INDEX workspace_services_directory ON workspace_services(workspace_id, status, service_id);

CREATE INDEX workspace_sites_directory ON workspace_sites(workspace_id, status, site_id);

CREATE UNIQUE INDEX workspace_sites_scoped_identity ON workspace_sites(workspace_id, site_id);

CREATE INDEX workspace_sites_unpurged
  ON workspace_sites (deleted_at) WHERE status = 'deleted' AND purged_at IS NULL;

CREATE INDEX workspace_skills_library ON workspace_skills (workspace_id, deleted_at, updated_at DESC, skill_id DESC);

CREATE INDEX workspace_skills_marketplace_installs
  ON workspace_skills (origin_skill_version_id, workspace_id)
  WHERE deleted_at IS NULL AND origin_skill_version_id IS NOT NULL;

CREATE INDEX workspace_skills_marketplace_origin
  ON workspace_skills (workspace_id, origin_skill_version_id)
  WHERE origin_skill_version_id IS NOT NULL;

CREATE UNIQUE INDEX workspace_skills_workspace_identity
  ON workspace_skills (workspace_id, skill_id);

CREATE UNIQUE INDEX workspace_templates_installed_once
  ON workspace_templates (workspace_id, installed_definition_id)
  WHERE installed_definition_id IS NOT NULL AND status = 'active';

CREATE INDEX workspace_templates_installs
  ON workspace_templates (installed_definition_id, workspace_id)
  WHERE installed_definition_id IS NOT NULL AND status = 'active';

CREATE INDEX workspace_templates_library
  ON workspace_templates (workspace_id, status, kind, updated_at DESC);

CREATE UNIQUE INDEX x_connections_active_x_user
  ON x_connections (x_user_id)
  WHERE status = 'active';

CREATE INDEX x_mentions_pending ON x_mentions (status, lease_until, received_at);

CREATE INDEX x_post_cache_cached_at ON x_post_cache (cached_at);

CREATE INDEX x_post_cache_reply_parent ON x_post_cache (in_reply_to_post_id);

CREATE VIEW plugin_connection_predecessor AS
SELECT c.connection_id, (
  SELECT p.connection_id FROM plugin_connections p
  WHERE p.activation_id = c.activation_id
    AND p.provider_account_subject = c.provider_account_subject
    AND p.connection_id <> c.connection_id AND p.created_at <= c.created_at
  ORDER BY p.created_at DESC, p.connection_id DESC
  LIMIT 1
) AS predecessor_id
FROM plugin_connections c;

CREATE VIEW plugin_connection_starting_choice AS
SELECT c.connection_id, s.kind, s.copy_from_connection_id
FROM plugin_connections c
JOIN plugin_connection_starting_access s ON s.activation_id = c.activation_id
WHERE s.client_operation_id = c.client_operation_id
  OR EXISTS (
    SELECT 1 FROM plugin_oauth_attempts o
    WHERE o.oauth_attempt_id = c.client_operation_id
      AND o.user_id = s.user_id AND o.client_operation_id = s.client_operation_id)
  OR EXISTS (
    SELECT 1 FROM plugin_auth_setup_attempts a
    WHERE a.setup_attempt_id = c.client_operation_id
      AND a.user_id = s.user_id AND a.client_operation_id = s.client_operation_id);

CREATE VIEW success_billing_feature_metrics AS
SELECT operation_id, kind, feature_key, usage_unit, state, absorption_reason,
       actual_units, actual_charge, customer_charge, merchant_absorbed, outcome_json,
       provider_cost_json, cost_resolution, admitted_at, completed_at
FROM success_billing_operations;

CREATE TRIGGER account_study_drop_on_disconnect
AFTER UPDATE OF status ON plugin_connections
WHEN new.status = 'disconnected' AND old.status <> 'disconnected'
BEGIN
  DELETE FROM account_study_queue WHERE connection_id = new.connection_id;
END;

CREATE TRIGGER account_study_on_connection_ready_insert
AFTER INSERT ON plugin_connections
WHEN new.status = 'ready'
BEGIN
  INSERT INTO account_study_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  SELECT new.connection_id, a.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM workspace_plugin_activations a WHERE a.activation_id = new.activation_id
  ON CONFLICT (connection_id) DO NOTHING;
END;

CREATE TRIGGER account_study_on_connection_ready_update
AFTER UPDATE OF status ON plugin_connections
WHEN new.status = 'ready' AND old.status <> 'ready'
BEGIN
  INSERT INTO account_study_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  SELECT new.connection_id, a.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM workspace_plugin_activations a WHERE a.activation_id = new.activation_id
  ON CONFLICT (connection_id) DO NOTHING;
END;

CREATE TRIGGER agent_agent_direct_authorization_before_insert
BEFORE INSERT ON agent_agent_direct_conversations
WHEN NOT EXISTS (
  SELECT 1
  FROM workspace_conversation_kinds k
  JOIN workspace_agents first_agent
    ON first_agent.workspace_id = k.workspace_id
      AND first_agent.agent_id = new.first_agent_id
  JOIN workspace_agents second_agent
    ON second_agent.workspace_id = k.workspace_id
      AND second_agent.agent_id = new.second_agent_id
  WHERE k.conversation_id = new.conversation_id
    AND k.workspace_id = new.workspace_id
    AND k.kind = 'agent-agent-direct'
)
BEGIN
  SELECT RAISE(ABORT, 'Agent-Agent direct conversation is outside its authorized Workspace');
END;

CREATE TRIGGER agent_plugin_grants_authority_delete
AFTER DELETE ON agent_plugin_grants
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER agent_plugin_grants_authority_insert
AFTER INSERT ON agent_plugin_grants
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER agent_plugin_grants_authority_update
AFTER UPDATE OF status, revision, workspace_id, agent_id, connection_id ON agent_plugin_grants
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER agent_profile_workspace_after_insert
AFTER INSERT ON agent_profiles
BEGIN
  INSERT INTO workspace_agents (agent_id, workspace_id)
  VALUES (new.agent_id, new.owner_id);
END;

CREATE TRIGGER agent_profiles_authority_update
AFTER UPDATE OF status, owner_id, version ON agent_profiles
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_agents WHERE agent_id = NEW.agent_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER agent_question_turn_recovery_after_insert
AFTER INSERT ON agent_questions
WHEN (new.status IN ('answered', 'superseded') OR (new.status = 'dismissed' AND new.purpose = 'bot-onboarding'))
  AND new.invoking_turn_id IS NOT NULL
BEGIN
  INSERT OR IGNORE INTO agent_question_turn_recoveries
    (question_id, status, attempts, next_attempt_at, updated_at)
  VALUES (
    new.question_id,
    'pending',
    0,
    COALESCE(new.answered_at, new.superseded_at, unixepoch('subsec') * 1000),
    unixepoch('subsec') * 1000
  );
END;

CREATE TRIGGER agent_question_turn_recovery_after_resolution
AFTER UPDATE OF status, invoking_turn_id ON agent_questions
WHEN (new.status IN ('answered', 'superseded') OR (new.status = 'dismissed' AND new.purpose = 'bot-onboarding'))
  AND new.invoking_turn_id IS NOT NULL
BEGIN
  INSERT OR IGNORE INTO agent_question_turn_recoveries
    (question_id, status, attempts, next_attempt_at, updated_at)
  VALUES (
    new.question_id,
    'pending',
    0,
    COALESCE(new.answered_at, new.superseded_at, unixepoch('subsec') * 1000),
    unixepoch('subsec') * 1000
  );
END;

CREATE TRIGGER agent_web_fetch_operations_no_delete
BEFORE DELETE ON agent_web_fetch_operations
BEGIN
  SELECT RAISE(ABORT, 'agent web fetch operations are retained in v0');
END;

CREATE TRIGGER artifact_creation_operation_conflict
BEFORE UPDATE ON artifact_creation_operations
WHEN NEW.request_identity <> OLD.request_identity OR NEW.revision_id <> OLD.revision_id
BEGIN SELECT RAISE(ABORT, 'Artifact creation operation conflict'); END;

CREATE TRIGGER artifact_creation_operation_retained BEFORE DELETE ON artifact_creation_operations
BEGIN SELECT RAISE(ABORT, 'Artifact creation operations are retained'); END;

CREATE TRIGGER artifact_creation_source_match BEFORE INSERT ON artifact_creation_operations
WHEN NOT EXISTS (SELECT 1 FROM artifact_revisions r
  WHERE r.revision_id = NEW.revision_id AND r.workspace_id = NEW.workspace_id
  AND r.primary_file_id = json_extract(NEW.request_identity, '$[0]'))
BEGIN SELECT RAISE(ABORT, 'Artifact creation source conflict'); END;

CREATE TRIGGER artifact_references_before_delete
BEFORE DELETE ON artifact_references
BEGIN
  SELECT RAISE(ABORT, 'artifact references are retained in v0');
END;

CREATE TRIGGER artifact_references_before_immutable_update
BEFORE UPDATE OF artifact_id, revision_id, workspace_id, conversation_id, file_id,
  grant_id, display_name, media_type, byte_size, created_at
ON artifact_references
BEGIN
  SELECT RAISE(ABORT, 'artifact references pin an immutable revision placement');
END;

CREATE TRIGGER artifact_references_before_terminal_update
BEFORE UPDATE ON artifact_references
WHEN OLD.status IN ('committed', 'failed') AND (
  NEW.status <> OLD.status
  OR NEW.message_id IS NOT OLD.message_id
  OR NEW.committed_at IS NOT OLD.committed_at
)
BEGIN
  SELECT RAISE(ABORT, 'artifact reference terminal state is immutable');
END;

CREATE TRIGGER artifact_revision_image_declared BEFORE INSERT ON artifact_revision_images
WHEN NOT EXISTS (
  SELECT 1 FROM artifact_creation_operations operation,
    json_each(json_extract(operation.request_identity, '$[1]')) binding
  WHERE operation.revision_id = NEW.revision_id AND operation.workspace_id = NEW.workspace_id
    AND json_extract(binding.value, '$[0]') = NEW.asset_name
    AND json_extract(binding.value, '$[1]') = NEW.file_id
)
BEGIN SELECT RAISE(ABORT, 'Artifact image must belong to its immutable creation manifest'); END;

CREATE TRIGGER artifact_revision_images_no_delete BEFORE DELETE ON artifact_revision_images
BEGIN SELECT RAISE(ABORT, 'Artifact image bindings are retained'); END;

CREATE TRIGGER artifact_revision_images_no_update BEFORE UPDATE ON artifact_revision_images
BEGIN SELECT RAISE(ABORT, 'Artifact image bindings are immutable'); END;

CREATE TRIGGER artifact_revisions_before_delete
BEFORE DELETE ON artifact_revisions
BEGIN
  SELECT RAISE(ABORT, 'artifact revisions are retained in v0');
END;

CREATE TRIGGER artifact_revisions_before_update
BEFORE UPDATE ON artifact_revisions
BEGIN
  SELECT RAISE(ABORT, 'artifact revisions are immutable');
END;

CREATE TRIGGER artifacts_before_delete
BEFORE DELETE ON artifacts
BEGIN
  SELECT RAISE(ABORT, 'artifacts are retained in v0');
END;

CREATE TRIGGER ceramic_search_risk_claim AFTER INSERT ON ceramic_search_attempts
BEGIN
  UPDATE ceramic_search_risk_budgets SET booked_usd = booked_usd + NEW.maximum_usd
  WHERE budget_key = NEW.budget_key;
END;

CREATE TRIGGER ceramic_search_risk_reclaim AFTER UPDATE OF state ON ceramic_search_attempts
WHEN OLD.state = 'released' AND NEW.state = 'reserved'
BEGIN
  UPDATE ceramic_search_risk_budgets SET booked_usd = booked_usd + NEW.maximum_usd
  WHERE budget_key = NEW.budget_key;
END;

CREATE TRIGGER ceramic_search_risk_release AFTER UPDATE OF state ON ceramic_search_attempts
WHEN OLD.state = 'reserved' AND NEW.state = 'released'
BEGIN
  UPDATE ceramic_search_risk_budgets SET booked_usd = booked_usd - NEW.maximum_usd
  WHERE budget_key = NEW.budget_key;
END;

CREATE TRIGGER conversation_agent_agent_direct_after_soft_delete
AFTER UPDATE OF status ON conversation_projections
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  UPDATE agent_agent_direct_conversations
  SET status = 'retired'
  WHERE conversation_id = new.conversation_id AND status = 'active';
END;

CREATE TRIGGER conversation_agent_projections_authority_delete
AFTER DELETE ON conversation_agent_projections
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_conversations WHERE conversation_id = OLD.conversation_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER conversation_agent_projections_authority_insert
AFTER INSERT ON conversation_agent_projections
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_conversations WHERE conversation_id = NEW.conversation_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER conversation_agent_projections_authority_update
AFTER UPDATE ON conversation_agent_projections
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_conversations WHERE conversation_id = NEW.conversation_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER conversation_human_agent_direct_after_soft_delete
AFTER UPDATE OF status ON conversation_projections
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  UPDATE human_agent_direct_conversations
  SET status = 'retired'
  WHERE conversation_id = new.conversation_id AND status = 'active';
END;

CREATE TRIGGER conversation_member_explicit_kind_after_insert
AFTER INSERT ON conversation_agent_projections
WHEN new.status = 'active'
BEGIN
  INSERT OR IGNORE INTO workspace_conversation_kinds
    (conversation_id, workspace_id, kind)
  SELECT
    c.conversation_id,
    wc.workspace_id,
    CASE WHEN c.kind = 'direct' THEN 'human-agent-direct' ELSE 'group' END
  FROM conversation_projections c
  JOIN workspace_conversations wc ON wc.conversation_id = c.conversation_id
  WHERE c.conversation_id = new.conversation_id;
END;

CREATE TRIGGER conversation_member_human_agent_direct_after_insert
AFTER INSERT ON conversation_agent_projections
WHEN
  new.status = 'active'
  AND (
    SELECT kind FROM conversation_projections
    WHERE conversation_id = new.conversation_id
  ) = 'direct'
BEGIN
  INSERT INTO human_agent_direct_conversations
    (conversation_id, workspace_id, user_id, agent_id, status)
  SELECT
    c.conversation_id,
    wc.workspace_id,
    COALESCE(
      (
        SELECT h.user_id FROM team_conversation_humans h
        WHERE h.conversation_id = c.conversation_id AND h.status = 'active'
        LIMIT 1
      ),
      c.owner_id
    ),
    new.agent_id,
    'active'
  FROM conversation_projections c
  JOIN workspace_conversations wc ON wc.conversation_id = c.conversation_id
  WHERE c.conversation_id = new.conversation_id
    AND c.status <> 'soft-deleted';
END;

CREATE TRIGGER conversation_message_embedding_job_insert
AFTER INSERT ON conversation_message_search_records
BEGIN
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, conversation_id, version, operation,
     status, next_attempt_at)
  VALUES
    ('message', new.message_id, new.owner_id, new.conversation_id, 1, 'upsert',
     'pending', new.created_at);
END;

CREATE TRIGGER conversation_message_search_fts_delete
AFTER DELETE ON conversation_message_search_records
BEGIN
  DELETE FROM conversation_message_search_fts WHERE message_id = old.message_id;
END;

CREATE TRIGGER conversation_message_search_fts_insert
AFTER INSERT ON conversation_message_search_records
BEGIN
  INSERT INTO conversation_message_search_fts
    (message_id, conversation_id, owner_id, sequence, content)
  VALUES
    (new.message_id, new.conversation_id, new.owner_id, new.sequence, new.content);
END;

CREATE TRIGGER conversation_message_search_fts_update
AFTER UPDATE ON conversation_message_search_records
BEGIN
  DELETE FROM conversation_message_search_fts WHERE message_id = old.message_id;
  INSERT INTO conversation_message_search_fts
    (message_id, conversation_id, owner_id, sequence, content)
  VALUES
    (new.message_id, new.conversation_id, new.owner_id, new.sequence, new.content);
END;

CREATE TRIGGER conversation_projection_workspace_after_insert
AFTER INSERT ON conversation_projections
BEGIN
  INSERT INTO workspace_conversations (conversation_id, workspace_id)
  VALUES (new.conversation_id, new.owner_id);
END;

CREATE TRIGGER conversation_projections_authority_update
AFTER UPDATE OF status, owner_id ON conversation_projections
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_conversations WHERE conversation_id = NEW.conversation_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER database_records_index_delete
AFTER DELETE ON database_records
BEGIN
  DELETE FROM database_record_values
  WHERE database_id = old.database_id
    AND record_id = old.record_id
    AND property IN (
      SELECT property FROM database_indexed_properties WHERE database_id = old.database_id
    );
END;

CREATE TRIGGER database_records_index_insert
AFTER INSERT ON database_records
WHEN new.archived_at IS NULL
BEGIN
  INSERT OR REPLACE INTO database_record_values (database_id, property, record_id, value)
  SELECT new.database_id, p.property, new.record_id,
    json_extract(new.record_json, '$.values.' || p.property)
  FROM database_indexed_properties p
  WHERE p.database_id = new.database_id;
END;

CREATE TRIGGER database_records_index_update
AFTER UPDATE OF record_json, archived_at ON database_records
BEGIN
  DELETE FROM database_record_values
  WHERE database_id = old.database_id
    AND record_id = old.record_id
    AND property IN (
      SELECT property FROM database_indexed_properties WHERE database_id = old.database_id
    );
  INSERT OR REPLACE INTO database_record_values (database_id, property, record_id, value)
  SELECT new.database_id, p.property, new.record_id,
    json_extract(new.record_json, '$.values.' || p.property)
  FROM database_indexed_properties p
  WHERE p.database_id = new.database_id AND new.archived_at IS NULL;
END;

CREATE TRIGGER form_submission_original_immutable
BEFORE UPDATE OF original_json ON form_submissions
WHEN OLD.original_json IS NOT NEW.original_json
BEGIN
  SELECT RAISE(ABORT, 'accepted Form response original is immutable');
END;

CREATE TRIGGER historical_paid_work_no_success_operation BEFORE INSERT ON paid_work_operations
WHEN EXISTS (SELECT 1 FROM success_billing_operations WHERE operation_id=NEW.operation_id)
BEGIN SELECT RAISE(ABORT, 'historical_paid_work_success_operation_conflict'); END;

CREATE TRIGGER inference_runtime_evidence_immutable_delete
BEFORE DELETE ON inference_runtime_evidence
BEGIN
  SELECT RAISE(ABORT, 'inference runtime evidence is immutable');
END;

CREATE TRIGGER inference_runtime_evidence_immutable_update
BEFORE UPDATE ON inference_runtime_evidence
BEGIN
  SELECT RAISE(ABORT, 'inference runtime evidence is immutable');
END;

CREATE TRIGGER inference_runtime_policy_publications_immutable_delete
BEFORE DELETE ON inference_runtime_policy_publications
BEGIN
  SELECT RAISE(ABORT, 'inference runtime policy publication is immutable');
END;

CREATE TRIGGER inference_runtime_policy_publications_immutable_update
BEFORE UPDATE ON inference_runtime_policy_publications
BEGIN
  SELECT RAISE(ABORT, 'inference runtime policy publication is immutable');
END;

CREATE TRIGGER machine_session_bytes_after_delete
AFTER DELETE ON machine_sessions
BEGIN
  UPDATE workspace_file_usage SET accepted_bytes = MAX(0, accepted_bytes - old.counted_bytes)
  WHERE workspace_id = old.workspace_id;
END;

CREATE TRIGGER machine_session_bytes_after_insert
AFTER INSERT ON machine_sessions
WHEN new.counted_bytes > 0
BEGIN
  UPDATE workspace_file_usage SET accepted_bytes = accepted_bytes + new.counted_bytes, updated_at = new.last_activity_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER machine_session_bytes_after_update
AFTER UPDATE OF counted_bytes ON machine_sessions
WHEN new.counted_bytes <> old.counted_bytes
BEGIN
  UPDATE workspace_file_usage
  SET accepted_bytes = MAX(0, accepted_bytes + new.counted_bytes - old.counted_bytes), updated_at = new.last_activity_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER machine_session_participants_after_session_delete
AFTER DELETE ON machine_sessions
BEGIN
  DELETE FROM machine_session_participants WHERE session_id = old.session_id;
END;

CREATE TRIGGER marketplace_authors_curated_namespace_reserved
BEFORE INSERT ON marketplace_authors
WHEN EXISTS (
  SELECT 1 FROM marketplace_skill_definitions
  WHERE publisher_namespace = new.handle AND trust_class = 'supernala-curated'
)
BEGIN
  SELECT RAISE(ABORT, 'marketplace author handle is reserved');
END;

CREATE TRIGGER marketplace_authors_identity_immutable
BEFORE UPDATE OF handle, owner_user_id ON marketplace_authors
WHEN old.handle <> new.handle OR old.owner_user_id <> new.owner_user_id
BEGIN
  SELECT RAISE(ABORT, 'marketplace author handles are permanent');
END;

CREATE TRIGGER marketplace_authors_no_delete
BEFORE DELETE ON marketplace_authors
BEGIN
  SELECT RAISE(ABORT, 'marketplace authors are retained');
END;

CREATE TRIGGER marketplace_moderation_actions_append_only
BEFORE UPDATE ON marketplace_moderation_actions
BEGIN
  SELECT RAISE(ABORT, 'marketplace moderation actions are append-only');
END;

CREATE TRIGGER marketplace_moderation_actions_no_delete
BEFORE DELETE ON marketplace_moderation_actions
BEGIN
  SELECT RAISE(ABORT, 'marketplace moderation actions are retained');
END;

CREATE TRIGGER marketplace_skill_definitions_private_owner
BEFORE INSERT ON marketplace_skill_definitions
WHEN EXISTS (
  SELECT 1 FROM plugin_marketplaces m
  WHERE m.marketplace_id = new.marketplace_id AND m.visibility = 'private'
    AND (
      new.trust_class <> 'community'
      OR NOT EXISTS (
        SELECT 1 FROM marketplace_authors a
        WHERE a.handle = new.publisher_namespace AND a.owner_user_id = m.owner_user_id
      )
    )
)
BEGIN
  SELECT RAISE(ABORT, 'only the owner publishes into a private marketplace');
END;

CREATE TRIGGER marketplace_skill_definitions_trust_immutable
BEFORE UPDATE OF trust_class, publisher_namespace ON marketplace_skill_definitions
WHEN old.trust_class <> new.trust_class OR old.publisher_namespace <> new.publisher_namespace
BEGIN
  SELECT RAISE(ABORT, 'marketplace skill trust and namespace are permanent');
END;

CREATE TRIGGER marketplace_skill_definitions_trust_namespace
BEFORE INSERT ON marketplace_skill_definitions
WHEN (
  new.trust_class = 'supernala-curated'
  AND EXISTS (SELECT 1 FROM marketplace_authors WHERE handle = new.publisher_namespace)
) OR (
  new.trust_class = 'community'
  AND NOT EXISTS (
    SELECT 1 FROM marketplace_authors
    WHERE handle = new.publisher_namespace AND status = 'active'
  )
)
BEGIN
  SELECT RAISE(ABORT, 'marketplace skill namespace does not match its trust class');
END;

CREATE TRIGGER marketplace_skill_versions_content_immutable
BEFORE UPDATE ON marketplace_skill_versions
WHEN NOT (
  old.status = 'published' AND new.status = 'withdrawn'
  AND old.skill_version_id = new.skill_version_id
  AND old.skill_definition_id = new.skill_definition_id
  AND old.semantic_version = new.semantic_version
  AND old.version_ordinal = new.version_ordinal
  AND old.skill_name = new.skill_name
  AND old.skill_description = new.skill_description
  AND old.instructions_markdown = new.instructions_markdown
  AND old.files_json = new.files_json
  AND old.file_count = new.file_count
  AND old.byte_size = new.byte_size
  AND old.license_spdx = new.license_spdx
  AND old.attribution = new.attribution
  AND old.source_json = new.source_json
  AND old.release_digest = new.release_digest
  AND old.published_at = new.published_at
  AND old.published_by_user_id IS new.published_by_user_id
  AND old.publish_operation_id IS new.publish_operation_id
  AND old.source_workspace_id IS new.source_workspace_id
  AND old.source_workspace_skill_id IS new.source_workspace_skill_id
  AND old.source_workspace_version IS new.source_workspace_version
)
BEGIN
  SELECT RAISE(ABORT, 'marketplace skill versions are immutable and can only be withdrawn');
END;

CREATE TRIGGER marketplace_skill_versions_no_delete
BEFORE DELETE ON marketplace_skill_versions
BEGIN
  SELECT RAISE(ABORT, 'marketplace skill versions are retained');
END;

CREATE TRIGGER marketplace_template_versions_content_immutable
BEFORE UPDATE ON marketplace_template_versions
WHEN NOT (
  old.status = 'published' AND new.status = 'withdrawn'
  AND old.template_version_id = new.template_version_id
  AND old.template_definition_id = new.template_definition_id
  AND old.semantic_version = new.semantic_version
  AND old.version_ordinal = new.version_ordinal
  AND old.name = new.name
  AND old.description = new.description
  AND old.bundle_json = new.bundle_json
  AND old.includes_data = new.includes_data
  AND old.byte_size = new.byte_size
  AND old.published_at = new.published_at
  AND old.published_by_user_id = new.published_by_user_id
  AND old.publish_operation_id = new.publish_operation_id
  AND old.source_workspace_id = new.source_workspace_id
  AND old.source_template_id = new.source_template_id
  AND old.source_template_version = new.source_template_version
)
BEGIN
  SELECT RAISE(ABORT, 'marketplace template versions are immutable and can only be withdrawn');
END;

CREATE TRIGGER marketplace_template_versions_no_delete
BEFORE DELETE ON marketplace_template_versions
BEGIN
  SELECT RAISE(ABORT, 'marketplace template versions are retained');
END;

CREATE TRIGGER memory_embedding_job_insert
AFTER INSERT ON memory_records
WHEN new.status = 'active'
BEGIN
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, scope_kind, scope_id, version, operation,
     status, next_attempt_at)
  VALUES
    ('memory', new.memory_id, new.owner_id, new.scope_kind, new.scope_id,
     new.version, 'upsert', 'pending', new.updated_at);
END;

CREATE TRIGGER memory_embedding_job_update
AFTER UPDATE OF content, status, version ON memory_records
BEGIN
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, scope_kind, scope_id, version, operation,
     status, next_attempt_at)
  VALUES
    ('memory', old.memory_id, old.owner_id, old.scope_kind, old.scope_id,
     old.version, 'delete', 'pending', new.updated_at);
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, scope_kind, scope_id, version, operation,
     status, next_attempt_at)
  SELECT 'memory', new.memory_id, new.owner_id, new.scope_kind, new.scope_id,
         new.version, 'upsert', 'pending', new.updated_at
  WHERE new.status = 'active';
END;

CREATE TRIGGER memory_graph_revision_insert
AFTER INSERT ON memory_nodes
BEGIN
  INSERT INTO memory_graph_revisions (owner_id, agent_id, revision)
  VALUES (new.owner_id, new.scope_id, 1)
  ON CONFLICT (owner_id, agent_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER memory_graph_revision_update
AFTER UPDATE ON memory_nodes
BEGIN
  INSERT INTO memory_graph_revisions (owner_id, agent_id, revision)
  VALUES (new.owner_id, new.scope_id, 1)
  ON CONFLICT (owner_id, agent_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER memory_node_embedding_job_insert
AFTER INSERT ON memory_nodes
WHEN new.status = 'active' AND new.origin != 'import'
BEGIN
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, scope_kind, scope_id, version, operation,
     status, next_attempt_at)
  VALUES
    ('memory', new.memory_id, new.owner_id, new.scope_kind, new.scope_id,
     new.version, 'upsert', 'pending', new.updated_at);
END;

CREATE TRIGGER memory_node_embedding_job_update
AFTER UPDATE OF content, status, version ON memory_nodes
BEGIN
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, scope_kind, scope_id, version, operation,
     status, next_attempt_at)
  VALUES
    ('memory', old.memory_id, old.owner_id, old.scope_kind, old.scope_id,
     old.version, 'delete', 'pending', new.updated_at);
  INSERT OR IGNORE INTO retrieval_embedding_jobs
    (entity_kind, entity_id, owner_id, scope_kind, scope_id, version, operation,
     status, next_attempt_at)
  SELECT 'memory', new.memory_id, new.owner_id, new.scope_kind, new.scope_id,
         new.version, 'upsert', 'pending', new.updated_at
  WHERE new.status = 'active';
END;

CREATE TRIGGER memory_node_scope_revision_insert
AFTER INSERT ON memory_nodes
WHEN new.origin NOT IN ('chat-observer', 'dream', 'plugin', 'import')
BEGIN
  INSERT INTO memory_scope_revisions
    (owner_id, scope_kind, scope_id, content_revision, privacy_revision,
     exclude_before_created_at)
  VALUES
    (new.owner_id, new.scope_kind, new.scope_id, 1,
     IIF(new.status = 'retracted', 1, 0),
     IIF(
       new.source_message_id IS NULL AND new.status = 'retracted',
       new.updated_at,
       NULL
     ))
  ON CONFLICT (owner_id, scope_kind, scope_id) DO UPDATE SET
    content_revision = content_revision + 1,
    privacy_revision = privacy_revision + IIF(new.status = 'retracted', 1, 0),
    exclude_before_created_at = IIF(
      new.source_message_id IS NOT NULL OR new.status != 'retracted',
      exclude_before_created_at,
      IIF(
        exclude_before_created_at IS NULL,
        new.updated_at,
        MAX(exclude_before_created_at, new.updated_at)
      )
    );
END;

CREATE TRIGGER memory_node_scope_revision_update
AFTER UPDATE OF content, status, version ON memory_nodes
BEGIN
  INSERT INTO memory_scope_revisions
    (owner_id, scope_kind, scope_id, content_revision, privacy_revision,
     exclude_before_created_at)
  VALUES
    (new.owner_id, new.scope_kind, new.scope_id, 1,
     IIF(old.status != 'retracted' AND new.status = 'retracted', 1, 0),
     IIF(
       new.source_message_id IS NULL AND
         (old.content != new.content OR (old.status != 'retracted' AND new.status = 'retracted')),
       new.updated_at,
       NULL
     ))
  ON CONFLICT (owner_id, scope_kind, scope_id) DO UPDATE SET
    content_revision = content_revision + 1,
    privacy_revision = privacy_revision +
      IIF(old.status != 'retracted' AND new.status = 'retracted', 1, 0),
    exclude_before_created_at = IIF(
      new.source_message_id IS NOT NULL OR
        (old.content = new.content AND (old.status = 'retracted' OR new.status != 'retracted')),
      exclude_before_created_at,
      IIF(
        exclude_before_created_at IS NULL,
        new.updated_at,
        MAX(exclude_before_created_at, new.updated_at)
      )
    );

  INSERT INTO conversation_message_access_exclusions
    (owner_id, message_id, invalidated_at, reason)
  SELECT new.owner_id,
         new.source_message_id,
         new.updated_at,
         IIF(
           old.status != 'retracted' AND new.status = 'retracted',
           'memory-retracted',
           'memory-corrected'
         )
  WHERE new.source_message_id IS NOT NULL AND
    (old.content != new.content OR (old.status != 'retracted' AND new.status = 'retracted'))
  ON CONFLICT (owner_id, message_id) DO UPDATE SET
    invalidated_at = MAX(invalidated_at, excluded.invalidated_at),
    reason = excluded.reason;
END;

CREATE TRIGGER memory_nodes_fts_delete
AFTER DELETE ON memory_nodes
BEGIN
  DELETE FROM memory_nodes_fts WHERE memory_id = old.memory_id;
END;

CREATE TRIGGER memory_nodes_fts_insert
AFTER INSERT ON memory_nodes
BEGIN
  INSERT INTO memory_nodes_fts
    (memory_id, owner_id, scope_kind, scope_id, status, version, kind, content, subject)
  VALUES
    (new.memory_id, new.owner_id, new.scope_kind, new.scope_id, new.status, new.version,
     new.kind, new.content, coalesce(new.subject, ''));
END;

CREATE TRIGGER memory_nodes_fts_update
AFTER UPDATE OF content, subject, status, version, kind ON memory_nodes
BEGIN
  DELETE FROM memory_nodes_fts WHERE memory_id = old.memory_id;
  INSERT INTO memory_nodes_fts
    (memory_id, owner_id, scope_kind, scope_id, status, version, kind, content, subject)
  VALUES
    (new.memory_id, new.owner_id, new.scope_kind, new.scope_id, new.status, new.version,
     new.kind, new.content, coalesce(new.subject, ''));
END;

CREATE TRIGGER memory_nodes_immutable_agent_owner_update
BEFORE UPDATE OF scope_kind, scope_id, owner_id ON memory_nodes
WHEN new.scope_kind <> old.scope_kind
  OR new.scope_id <> old.scope_id
  OR new.owner_id <> old.owner_id
BEGIN
  SELECT RAISE(ABORT, 'Memory Agent ownership is immutable');
END;

CREATE TRIGGER memory_nodes_immutable_scope_update
BEFORE UPDATE OF visibility, private_user_id ON memory_nodes
WHEN new.visibility <> old.visibility
  OR coalesce(new.private_user_id, '') <> coalesce(old.private_user_id, '')
BEGIN
  SELECT RAISE(ABORT, 'Memory scope is immutable');
END;

CREATE TRIGGER memory_operation_requires_committed_version
BEFORE INSERT ON memory_operations
WHEN new.operation_kind IN ('save', 'correct', 'retract')
  AND NOT EXISTS (
    SELECT 1
    FROM memory_nodes
    WHERE owner_id = new.owner_id
      AND memory_id = new.memory_id
      AND version = new.result_version
      AND last_operation_id = new.client_operation_id
  )
  AND NOT EXISTS (
    SELECT 1
    FROM memory_records
    WHERE owner_id = new.owner_id
      AND memory_id = new.memory_id
      AND version = new.result_version
      AND last_operation_id = new.client_operation_id
  )
BEGIN
  SELECT RAISE(ABORT, 'Memory operation has no matching committed record version');
END;

CREATE TRIGGER memory_records_fts_delete
AFTER DELETE ON memory_records
BEGIN
  DELETE FROM memory_records_fts WHERE memory_id = old.memory_id;
END;

CREATE TRIGGER memory_records_fts_insert
AFTER INSERT ON memory_records
BEGIN
  INSERT INTO memory_records_fts
    (memory_id, owner_id, scope_kind, scope_id, status, version, content)
  VALUES
    (new.memory_id, new.owner_id, new.scope_kind, new.scope_id, new.status, new.version, new.content);
END;

CREATE TRIGGER memory_records_fts_update
AFTER UPDATE ON memory_records
BEGIN
  DELETE FROM memory_records_fts WHERE memory_id = old.memory_id;
  INSERT INTO memory_records_fts
    (memory_id, owner_id, scope_kind, scope_id, status, version, content)
  VALUES
    (new.memory_id, new.owner_id, new.scope_kind, new.scope_id, new.status, new.version, new.content);
END;

CREATE TRIGGER memory_records_immutable_agent_owner_update
BEFORE UPDATE OF scope_kind, scope_id ON memory_records
WHEN new.scope_kind <> 'agent-private'
  OR new.scope_kind <> old.scope_kind
  OR new.scope_id <> old.scope_id
BEGIN
  SELECT RAISE(ABORT, 'Memory Agent ownership is immutable');
END;

CREATE TRIGGER memory_records_require_agent_owner_insert
BEFORE INSERT ON memory_records
WHEN new.scope_kind <> 'agent-private'
BEGIN
  SELECT RAISE(ABORT, 'Memory must belong to one Agent');
END;

CREATE TRIGGER memory_scope_revision_insert
AFTER INSERT ON memory_records
BEGIN
  INSERT INTO memory_scope_revisions
    (owner_id, scope_kind, scope_id, content_revision, privacy_revision,
     exclude_before_created_at)
  VALUES
    (new.owner_id, new.scope_kind, new.scope_id, 1,
     IIF(new.status = 'retracted', 1, 0),
     IIF(
       new.source_message_id IS NULL AND new.status = 'retracted',
       new.updated_at,
       NULL
     ))
  ON CONFLICT (owner_id, scope_kind, scope_id) DO UPDATE SET
    content_revision = content_revision + 1,
    privacy_revision = privacy_revision + IIF(new.status = 'retracted', 1, 0),
    exclude_before_created_at = IIF(
      new.source_message_id IS NOT NULL OR new.status != 'retracted',
      exclude_before_created_at,
      IIF(
        exclude_before_created_at IS NULL,
        new.updated_at,
        MAX(exclude_before_created_at, new.updated_at)
      )
    );
END;

CREATE TRIGGER memory_scope_revision_update
AFTER UPDATE OF content, status, version ON memory_records
BEGIN
  INSERT INTO memory_scope_revisions
    (owner_id, scope_kind, scope_id, content_revision, privacy_revision,
     exclude_before_created_at)
  VALUES
    (new.owner_id, new.scope_kind, new.scope_id, 1,
     IIF(old.status != 'retracted' AND new.status = 'retracted', 1, 0),
     IIF(
       new.source_message_id IS NULL AND
         (old.content != new.content OR (old.status != 'retracted' AND new.status = 'retracted')),
       new.updated_at,
       NULL
     ))
  ON CONFLICT (owner_id, scope_kind, scope_id) DO UPDATE SET
    content_revision = content_revision + 1,
    privacy_revision = privacy_revision +
      IIF(old.status != 'retracted' AND new.status = 'retracted', 1, 0),
    exclude_before_created_at = IIF(
      new.source_message_id IS NOT NULL OR
        (old.content = new.content AND (old.status = 'retracted' OR new.status != 'retracted')),
      exclude_before_created_at,
      IIF(
        exclude_before_created_at IS NULL,
        new.updated_at,
        MAX(exclude_before_created_at, new.updated_at)
      )
    );

  INSERT INTO conversation_message_access_exclusions
    (owner_id, message_id, invalidated_at, reason)
  SELECT new.owner_id,
         new.source_message_id,
         new.updated_at,
         IIF(
           old.status != 'retracted' AND new.status = 'retracted',
           'memory-retracted',
           'memory-corrected'
         )
  WHERE new.source_message_id IS NOT NULL AND
    (old.content != new.content OR (old.status != 'retracted' AND new.status = 'retracted'))
  ON CONFLICT (owner_id, message_id) DO UPDATE SET
    invalidated_at = MAX(invalidated_at, excluded.invalidated_at),
    reason = excluded.reason;
END;

CREATE TRIGGER monetization_repair_command_before_delete
BEFORE DELETE ON monetization_repair_commands
BEGIN
  SELECT RAISE(ABORT, 'Monetization repair command receipt is retained');
END;

CREATE TRIGGER monetization_repair_command_identity_before_update
BEFORE UPDATE ON monetization_repair_commands
WHEN old.repair_id <> new.repair_id
  OR old.operation_id <> new.operation_id
  OR old.action <> new.action
  OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'Monetization repair command identity cannot change');
END;

CREATE TRIGGER notification_channels_after_account_soft_delete_insert
AFTER INSERT ON owner_preferences
WHEN new.status = 'soft-deleted'
BEGIN
  UPDATE notification_channels
  SET status = 'revoked', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER notification_channels_after_account_soft_delete_update
AFTER UPDATE OF status ON owner_preferences
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  UPDATE notification_channels
  SET status = 'revoked', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER option_a_release_before_delete
BEFORE DELETE ON option_a_releases
BEGIN
  SELECT RAISE(ABORT, 'Option A release evidence is retained');
END;

CREATE TRIGGER option_a_release_identity_before_update
BEFORE UPDATE ON option_a_releases
WHEN old.release_id <> new.release_id
  OR old.source_commit <> new.source_commit
  OR old.baseline_source_commit <> new.baseline_source_commit
  OR old.worker_script_name <> new.worker_script_name
  OR old.classification <> new.classification
  OR (old.candidate_version_id IS NOT NULL
    AND old.candidate_version_id IS NOT new.candidate_version_id)
  OR (old.stable_version_id IS NOT NULL AND old.stable_version_id IS NOT new.stable_version_id)
  OR old.policy_json <> new.policy_json
  OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'Option A release identity and policy cannot change');
END;

CREATE TRIGGER option_a_release_observation_before_delete
BEFORE DELETE ON option_a_release_observations
BEGIN
  SELECT RAISE(ABORT, 'Option A release observations are retained');
END;

CREATE TRIGGER option_a_release_observation_before_update
BEFORE UPDATE ON option_a_release_observations
BEGIN
  SELECT RAISE(ABORT, 'Option A release observations are immutable');
END;

CREATE TRIGGER owner_preferences_authority_update
AFTER UPDATE OF status ON owner_preferences
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_memberships WHERE user_id = NEW.owner_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER owner_preferences_workspace_after_soft_delete_insert
AFTER INSERT ON owner_preferences
WHEN new.status = 'soft-deleted'
BEGIN
  UPDATE workspaces
  SET status = 'soft-deleted', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE workspace_id = new.owner_id AND status = 'active';

  UPDATE workspace_memberships
  SET
    status = 'removed',
    version = version + 1,
    updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE workspace_id = new.owner_id AND user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER owner_preferences_workspace_after_soft_delete_update
AFTER UPDATE OF status ON owner_preferences
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  UPDATE workspaces
  SET status = 'soft-deleted', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE workspace_id = new.owner_id AND status = 'active';

  UPDATE workspace_memberships
  SET
    status = 'removed',
    version = version + 1,
    updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE workspace_id = new.owner_id AND user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER owner_workspace_file_message_attachments_before_delete
BEFORE DELETE ON owner_workspace_file_message_attachments
BEGIN
  SELECT RAISE(ABORT, 'owner workspace file message attachments are retained in v0');
END;

CREATE TRIGGER owner_workspace_file_message_intents_before_delete
BEFORE DELETE ON owner_workspace_file_message_intents
BEGIN
  SELECT RAISE(ABORT, 'owner workspace file message intents are retained in v0');
END;

CREATE TRIGGER plugin_approval_terminal_turn_fence
BEFORE INSERT ON plugin_approvals
WHEN EXISTS (
  SELECT 1 FROM plugin_invocations i JOIN plugin_terminal_turns terminal
    ON terminal.agent_id = i.agent_id AND terminal.conversation_id = i.conversation_id
    AND terminal.turn_id = i.turn_id
  WHERE i.invocation_id = NEW.invocation_id
)
BEGIN
  SELECT RAISE(ABORT, 'Plugin turn is terminal');
END;

CREATE TRIGGER plugin_auth_setup_attempt_retained
BEFORE DELETE ON plugin_auth_setup_attempts
BEGIN
  SELECT RAISE(ABORT, 'Plugin authentication setup attempts are retained');
END;

CREATE TRIGGER plugin_auth_strategy_definition_immutable
BEFORE UPDATE ON plugin_auth_strategy_definitions
WHEN NOT (
  old.auth_definition_digest IS new.auth_definition_digest
  AND old.schema_version IS new.schema_version
  AND old.canonical_definition_json IS new.canonical_definition_json
  AND old.profile IS new.profile
  AND old.revision IS new.revision
  AND old.source_kind IS new.source_kind
  AND old.source_digest IS new.source_digest
  AND old.reviewed_at IS new.reviewed_at
  AND old.created_at IS new.created_at
  AND old.status = 'active'
  AND new.status = 'retired'
  AND new.updated_at >= old.updated_at
)
BEGIN
  SELECT RAISE(ABORT, 'Plugin authentication strategy definition is immutable');
END;

CREATE TRIGGER plugin_behavior_declarations_immutable_delete
BEFORE DELETE ON plugin_behavior_declarations
BEGIN
  SELECT RAISE(ABORT, 'plugin behavior declaration revisions are immutable');
END;

CREATE TRIGGER plugin_behavior_declarations_immutable_update
BEFORE UPDATE ON plugin_behavior_declarations
BEGIN
  SELECT RAISE(ABORT, 'plugin behavior declaration revisions are immutable');
END;

CREATE TRIGGER plugin_behavior_sources_remove_on_disconnect
AFTER UPDATE OF status ON plugin_connections
WHEN NEW.status = 'disconnected' AND OLD.status <> 'disconnected'
BEGIN
  UPDATE plugin_behavior_source_registrations
  SET status = 'removed', removed_at = NEW.updated_at, removed_reason = 'disconnected',
      updated_at = NEW.updated_at
  WHERE connection_id = NEW.connection_id AND status = 'active';
  UPDATE plugin_behavior_source_items
  SET status = 'skipped', settled_at = NEW.updated_at, problem = 'source-removed'
  WHERE connection_id = NEW.connection_id AND status = 'pending';
  DELETE FROM plugin_behavior_source_reconciliations WHERE connection_id = NEW.connection_id;
END;

CREATE TRIGGER plugin_behavior_sources_remove_on_last_grant
AFTER UPDATE OF status ON agent_plugin_grants
WHEN NEW.status = 'revoked' AND OLD.status = 'active'
  AND NOT EXISTS (
    SELECT 1 FROM agent_plugin_grants other
    WHERE other.connection_id = NEW.connection_id AND other.status = 'active'
  )
BEGIN
  UPDATE plugin_behavior_source_registrations
  SET status = 'removed', removed_reason = 'last-grant-revoked',
      removed_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000,
      updated_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000
  WHERE connection_id = NEW.connection_id AND status = 'active';
  UPDATE plugin_behavior_source_items
  SET status = 'skipped', problem = 'source-removed',
      settled_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000
  WHERE connection_id = NEW.connection_id AND status = 'pending';
  DELETE FROM plugin_behavior_source_reconciliations WHERE connection_id = NEW.connection_id;
END;

CREATE TRIGGER plugin_behavior_sources_remove_on_uninstall
AFTER UPDATE OF status ON plugin_installations
WHEN NEW.status <> 'active' AND OLD.status = 'active'
BEGIN
  UPDATE plugin_behavior_source_registrations
  SET status = 'removed', removed_reason = 'uninstalled',
      removed_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000,
      updated_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000
  WHERE status = 'active' AND connection_id IN (
    SELECT c.connection_id FROM plugin_connections c
    JOIN workspace_plugin_activations a ON a.activation_id = c.activation_id
    WHERE a.installation_id = NEW.installation_id
  );
  DELETE FROM plugin_behavior_source_reconciliations WHERE connection_id IN (
    SELECT c.connection_id FROM plugin_connections c
    JOIN workspace_plugin_activations a ON a.activation_id = c.activation_id
    WHERE a.installation_id = NEW.installation_id
  );
END;

CREATE TRIGGER plugin_bulk_grant_revision_fence
BEFORE UPDATE ON agent_plugin_grants
WHEN new.client_operation_id LIKE 'bulk-grant:%'
BEGIN
  SELECT RAISE(ABORT, 'Plugin bulk grant changed before save')
  WHERE NOT EXISTS (
    SELECT 1 FROM plugin_bulk_grant_operations operation
    WHERE operation.workspace_id = old.workspace_id
      AND operation.connection_id = old.connection_id
      AND new.client_operation_id = 'bulk-grant:' || operation.client_operation_id || ':' || old.agent_id
      AND json_type(operation.expected_revisions_json, '$."' || old.agent_id || '"') = 'integer'
      AND old.revision = json_extract(operation.expected_revisions_json, '$."' || old.agent_id || '"')
      AND new.revision = old.revision + 1
  );
END;

CREATE TRIGGER plugin_bulk_grant_scope_fence
BEFORE INSERT ON plugin_bulk_grant_operations
BEGIN
  SELECT RAISE(ABORT, 'Plugin bulk grant scope changed before save')
  WHERE EXISTS (
    SELECT 1 FROM json_each(new.agent_ids_json) target
    WHERE NOT EXISTS (
      SELECT 1 FROM agent_profiles profile
      WHERE profile.agent_id = target.value
        AND profile.owner_id = new.workspace_id AND profile.status = 'active'
    )
  ) OR (
    json_extract(new.request_json, '$.scope') = 'all'
    AND (SELECT count(*) FROM agent_profiles
         WHERE owner_id = new.workspace_id AND status = 'active') != json_array_length(new.agent_ids_json)
  );
END;

CREATE TRIGGER plugin_connection_auth_credential_retained
BEFORE DELETE ON plugin_connection_auth_credentials
BEGIN
  SELECT RAISE(ABORT, 'Plugin Connection authentication credentials are retained');
END;

CREATE TRIGGER plugin_connection_monitoring_versions_no_delete
BEFORE DELETE ON plugin_connection_monitoring_versions
BEGIN
  SELECT RAISE(ABORT, 'Monitoring intent revisions are retained');
END;

CREATE TRIGGER plugin_connection_monitoring_versions_no_update
BEFORE UPDATE ON plugin_connection_monitoring_versions
BEGIN
  SELECT RAISE(ABORT, 'Monitoring intent revisions are immutable');
END;

CREATE TRIGGER plugin_connections_authority_update
AFTER UPDATE OF status, revision, activation_id ON plugin_connections
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM workspace_plugin_activations WHERE activation_id = NEW.activation_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER plugin_connections_ready_resumes_follow_ups
AFTER UPDATE OF status ON plugin_connections
WHEN NEW.status = 'ready' AND OLD.status <> 'ready'
BEGIN
  UPDATE plugin_follow_up_monitors
  SET status = 'active', updated_at = NEW.updated_at
  WHERE connection_id = NEW.connection_id AND status = 'paused';
  DELETE FROM plugin_owner_fix_wakes WHERE connection_id = NEW.connection_id;
END;

CREATE TRIGGER plugin_curated_logo_default_after_insert
AFTER INSERT ON plugin_definitions
WHEN new.marketplace_id = 'supernala-public'
  AND new.publisher_namespace = 'supernala'
  AND new.publisher_trust = 'supernala-curated'
  AND new.logo_domain IS NULL
  AND new.plugin_slug IN ('amp-api', 'atlassian', 'atlassian-api', 'atlassian-api-token', 'buffer', 'canva', 'cloudflare', 'github', 'gmail', 'gmail-send', 'google-docs', 'google-drive', 'google-maps', 'google-sheets', 'jev', 'jev-openrouter', 'linear', 'maple', 'mayar', 'meta-ads-token', 'notion', 'posthog', 'resend', 'resend-api', 'slack', 'supernala-social', 'vercel', 'vercel-api', 'wordpress-com', 'wordpress-self-hosted')
BEGIN
  UPDATE plugin_definitions
  SET logo_domain = CASE new.plugin_slug
    WHEN 'amp-api' THEN 'ampcode.com'
    WHEN 'atlassian' THEN 'atlassian.com'
    WHEN 'atlassian-api' THEN 'atlassian.com'
    WHEN 'atlassian-api-token' THEN 'atlassian.com'
    WHEN 'buffer' THEN 'buffer.com'
    WHEN 'canva' THEN 'canva.com'
    WHEN 'cloudflare' THEN 'cloudflare.com'
    WHEN 'github' THEN 'github.com'
    WHEN 'gmail' THEN 'gmail.com'
    WHEN 'gmail-send' THEN 'gmail.com'
    WHEN 'jev' THEN 'typesafe.ai'
    WHEN 'jev-openrouter' THEN 'typesafe.ai'
    WHEN 'google-docs' THEN 'docs.google.com'
    WHEN 'google-drive' THEN 'drive.google.com'
    WHEN 'google-maps' THEN 'maps.google.com'
    WHEN 'google-sheets' THEN 'sheets.google.com'
    WHEN 'meta-ads-token' THEN 'meta.com'
    WHEN 'linear' THEN 'linear.app'
    WHEN 'maple' THEN 'maple.dev'
    WHEN 'mayar' THEN 'mayar.id'
    WHEN 'notion' THEN 'notion.so'
    WHEN 'posthog' THEN 'posthog.com'
    WHEN 'resend' THEN 'resend.com'
    WHEN 'resend-api' THEN 'resend.com'
    WHEN 'slack' THEN 'slack.com'
    WHEN 'supernala-social' THEN 'social.supernala.com'
    WHEN 'vercel' THEN 'vercel.com'
    WHEN 'vercel-api' THEN 'vercel.com'
    WHEN 'wordpress-com' THEN 'wordpress.org'
    WHEN 'wordpress-self-hosted' THEN 'wordpress.org'
  END
  WHERE plugin_definition_id = new.plugin_definition_id;
END;

CREATE TRIGGER plugin_default_grants_after_agent_insert
AFTER INSERT ON agent_profiles WHEN new.status = 'active'
BEGIN
  INSERT OR IGNORE INTO agent_plugin_grants
    (grant_id, workspace_id, agent_id, connection_id, catalog_snapshot_id,
     status, revision, client_operation_id, granted_at, revoked_at, updated_at)
  SELECT 'default-grant:' || new.agent_id || ':' || connection.connection_id,
    activation.workspace_id, new.agent_id, connection.connection_id, version.catalog_snapshot_id,
    'active', 1, 'default-grant:' || new.agent_id || ':' || connection.connection_id,
    MAX(new.created_at, connection.created_at), NULL, MAX(new.created_at, connection.created_at)
  FROM plugin_connections connection
  JOIN workspace_plugin_activations activation ON activation.activation_id = connection.activation_id
  JOIN plugin_installations installation ON installation.installation_id = activation.installation_id
  JOIN plugin_versions version ON version.plugin_version_id = installation.plugin_version_id
  JOIN plugin_definitions definition ON definition.plugin_definition_id = version.plugin_definition_id
  JOIN workspace_memberships membership ON membership.workspace_id = activation.workspace_id
    AND membership.user_id = new.owner_id AND membership.role = 'owner'
    AND membership.status = 'active'
  WHERE connection.status = 'ready' AND activation.status = 'active'
    AND installation.status = 'active' AND definition.status = 'active' AND version.status = 'published'
    AND version.review_status = 'approved';
END;

CREATE TRIGGER plugin_default_grants_after_connection_ready
AFTER UPDATE OF status ON plugin_connections
WHEN new.status = 'ready' AND old.status <> 'ready'
BEGIN
  INSERT OR IGNORE INTO agent_plugin_grants
    (grant_id, workspace_id, agent_id, connection_id, catalog_snapshot_id,
     status, revision, client_operation_id, granted_at, revoked_at, updated_at)
  SELECT 'default-grant:' || profile.agent_id || ':' || new.connection_id,
    activation.workspace_id, profile.agent_id, new.connection_id, version.catalog_snapshot_id,
    'active', 1, 'default-grant:' || profile.agent_id || ':' || new.connection_id,
    MAX(profile.created_at, new.updated_at), NULL, MAX(profile.created_at, new.updated_at)
  FROM workspace_plugin_activations activation
  JOIN plugin_installations installation ON installation.installation_id = activation.installation_id
  JOIN plugin_versions version ON version.plugin_version_id = installation.plugin_version_id
  JOIN plugin_definitions definition ON definition.plugin_definition_id = version.plugin_definition_id
  JOIN workspace_memberships membership ON membership.workspace_id = activation.workspace_id
    AND membership.role = 'owner' AND membership.status = 'active'
  JOIN agent_profiles profile ON profile.owner_id = membership.user_id AND profile.status = 'active'
  WHERE activation.activation_id = new.activation_id AND activation.status = 'active'
    AND installation.status = 'active' AND definition.status = 'active' AND version.status = 'published'
    AND version.review_status = 'approved';
END;

CREATE TRIGGER plugin_default_grants_after_ready_connection_insert
AFTER INSERT ON plugin_connections WHEN new.status = 'ready'
BEGIN
  INSERT OR IGNORE INTO agent_plugin_grants
    (grant_id, workspace_id, agent_id, connection_id, catalog_snapshot_id,
     status, revision, client_operation_id, granted_at, revoked_at, updated_at)
  SELECT 'default-grant:' || profile.agent_id || ':' || new.connection_id,
    activation.workspace_id, profile.agent_id, new.connection_id, version.catalog_snapshot_id,
    'active', 1, 'default-grant:' || profile.agent_id || ':' || new.connection_id,
    MAX(profile.created_at, new.created_at), NULL, MAX(profile.created_at, new.created_at)
  FROM workspace_plugin_activations activation
  JOIN plugin_installations installation ON installation.installation_id = activation.installation_id
  JOIN plugin_versions version ON version.plugin_version_id = installation.plugin_version_id
  JOIN plugin_definitions definition ON definition.plugin_definition_id = version.plugin_definition_id
  JOIN workspace_memberships membership ON membership.workspace_id = activation.workspace_id
    AND membership.role = 'owner' AND membership.status = 'active'
  JOIN agent_profiles profile ON profile.owner_id = membership.user_id AND profile.status = 'active'
  WHERE activation.activation_id = new.activation_id AND activation.status = 'active'
    AND installation.status = 'active' AND definition.status = 'active' AND version.status = 'published'
    AND version.review_status = 'approved';
END;

CREATE TRIGGER plugin_default_policies_after_grant_insert
AFTER INSERT ON agent_plugin_grants
WHEN new.grant_id = 'default-grant:' || new.agent_id || ':' || new.connection_id
  AND new.status = 'active' AND new.revision = 1
BEGIN
  -- 1a. Same as another account.
  INSERT INTO plugin_tool_policies
    (grant_id, tool_id, policy, policy_revision, created_at, updated_at)
  SELECT new.grant_id, tool.tool_id, source_policy.policy, 1, new.granted_at, new.granted_at
  FROM plugin_connection_starting_choice choice
  JOIN agent_plugin_grants source_grant
    ON source_grant.connection_id = choice.copy_from_connection_id
    AND source_grant.agent_id = new.agent_id AND source_grant.status = 'active'
  JOIN plugin_tool_policies source_policy ON source_policy.grant_id = source_grant.grant_id
  JOIN plugin_catalog_tools tool
    ON tool.catalog_snapshot_id = new.catalog_snapshot_id AND tool.tool_id = source_policy.tool_id
  WHERE choice.connection_id = new.connection_id AND choice.kind = 'copy';

  -- 1b. Full access, Ask or Block; and Same as for a Bot that has no grant on that account at all
  -- (a Bot created since). One whose access there was revoked gets none here either.
  INSERT INTO plugin_tool_policies
    (grant_id, tool_id, policy, policy_revision, created_at, updated_at)
  SELECT new.grant_id, tool.tool_id,
    CASE choice.kind WHEN 'copy' THEN 'allow' ELSE choice.kind END,
    1, new.granted_at, new.granted_at
  FROM plugin_connection_starting_choice choice
  JOIN plugin_catalog_tools tool ON tool.catalog_snapshot_id = new.catalog_snapshot_id
  WHERE choice.connection_id = new.connection_id
    AND (choice.kind <> 'copy' OR NOT EXISTS (
      SELECT 1 FROM agent_plugin_grants source_grant
      WHERE source_grant.connection_id = choice.copy_from_connection_id
        AND source_grant.agent_id = new.agent_id));

  -- 2. The replaced account's tools, when no choice was made.
  INSERT INTO plugin_tool_policies
    (grant_id, tool_id, policy, policy_revision, created_at, updated_at)
  SELECT new.grant_id, tool.tool_id, old_policy.policy, 1, new.granted_at, new.granted_at
  FROM plugin_connection_predecessor predecessor
  JOIN agent_plugin_grants old_grant ON old_grant.grant_id = (
    SELECT g.grant_id FROM agent_plugin_grants g
    WHERE g.connection_id = predecessor.predecessor_id AND g.agent_id = new.agent_id
    ORDER BY g.updated_at DESC, g.grant_id DESC LIMIT 1)
  JOIN plugin_tool_policies old_policy ON old_policy.grant_id = old_grant.grant_id
  JOIN plugin_catalog_tools tool
    ON tool.catalog_snapshot_id = new.catalog_snapshot_id AND tool.tool_id = old_policy.tool_id
  WHERE predecessor.connection_id = new.connection_id
    AND (old_grant.status = 'active' OR old_grant.client_operation_id LIKE 'installation-update:%')
    AND NOT EXISTS (
      SELECT 1 FROM plugin_connection_starting_choice choice
      WHERE choice.connection_id = new.connection_id);

  -- 3. Every tool allowed.
  INSERT INTO plugin_tool_policies
    (grant_id, tool_id, policy, policy_revision, created_at, updated_at)
  SELECT new.grant_id, tool.tool_id, 'allow', 1, new.granted_at, new.granted_at
  FROM plugin_catalog_tools tool
  WHERE tool.catalog_snapshot_id = new.catalog_snapshot_id
    AND NOT EXISTS (
      SELECT 1 FROM plugin_connection_starting_choice choice
      WHERE choice.connection_id = new.connection_id)
    AND NOT EXISTS (
      SELECT 1 FROM plugin_connection_predecessor predecessor
      JOIN agent_plugin_grants g ON g.connection_id = predecessor.predecessor_id
      WHERE predecessor.connection_id = new.connection_id AND g.agent_id = new.agent_id);

  INSERT INTO plugin_grant_revision_history (grant_id, revision, status, tools_json, recorded_at)
  SELECT new.grant_id, 1, 'active',
    (SELECT json_group_array(json_object('toolId', policy.tool_id,
      'policy', policy.policy, 'policyRevision', policy.policy_revision))
     FROM (SELECT tool_id, policy, policy_revision FROM plugin_tool_policies
       WHERE grant_id = new.grant_id ORDER BY tool_id) policy), new.granted_at;
END;

CREATE TRIGGER plugin_installation_requires_published_version
BEFORE INSERT ON plugin_installations
BEGIN
  SELECT RAISE(ABORT, 'Plugin version is not installable')
  WHERE NOT EXISTS (
    SELECT 1
    FROM plugin_versions
    WHERE plugin_version_id = new.plugin_version_id
      AND status = 'published'
      AND review_status = 'approved'
  );
END;

CREATE TRIGGER plugin_machine_usage_event_scope BEFORE INSERT ON plugin_usage_events
WHEN NEW.machine_tool_call_id IS NOT NULL AND (
  NEW.agent_id IS NOT NULL OR NEW.invocation_id IS NOT NULL OR NEW.service_tool_call_id IS NOT NULL
  OR NOT EXISTS (
    SELECT 1 FROM plugin_machine_tool_calls call WHERE call.tool_call_id = NEW.machine_tool_call_id
      AND call.workspace_id = NEW.workspace_id AND call.plugin_version_id = NEW.plugin_version_id
      AND call.connection_id = NEW.connection_id))
BEGIN SELECT RAISE(ABORT, 'invalid Machine Plugin usage scope'); END;

CREATE TRIGGER plugin_machine_usage_interval_scope BEFORE INSERT ON plugin_usage_intervals
WHEN NEW.machine_tool_call_id IS NOT NULL AND (
  NEW.agent_id IS NOT NULL OR NEW.service_tool_call_id IS NOT NULL OR NOT EXISTS (
    SELECT 1 FROM plugin_machine_tool_calls call WHERE call.tool_call_id = NEW.machine_tool_call_id
      AND call.workspace_id = NEW.workspace_id AND call.plugin_version_id = NEW.plugin_version_id))
BEGIN SELECT RAISE(ABORT, 'invalid Machine Plugin interval scope'); END;

CREATE TRIGGER plugin_marketplaces_owner_immutable
BEFORE UPDATE OF visibility, owner_user_id, trust_class ON plugin_marketplaces
WHEN old.visibility IS NOT new.visibility
  OR old.owner_user_id IS NOT new.owner_user_id
  OR old.trust_class IS NOT new.trust_class
BEGIN
  SELECT RAISE(ABORT, 'marketplace ownership and visibility are permanent');
END;

CREATE TRIGGER plugin_oauth_app_retained
BEFORE DELETE ON plugin_oauth_apps
BEGIN
  SELECT RAISE(ABORT, 'Workspace OAuth apps are retained');
END;

CREATE TRIGGER plugin_oauth_connection_credential_retained
BEFORE DELETE ON plugin_oauth_connection_credentials
BEGIN
  SELECT RAISE(ABORT, 'OAuth Connection credential authority is retained');
END;

CREATE TRIGGER plugin_oauth_connection_credential_transition
BEFORE UPDATE ON plugin_oauth_connection_credentials
WHEN NOT (
  old.connection_id IS new.connection_id AND old.oauth_attempt_id IS new.oauth_attempt_id
  AND old.created_at IS new.created_at AND new.updated_at >= old.updated_at
  AND ((old.status = 'staged' AND new.status = 'active' AND new.lineage = 1
    AND old.credential_reference IS new.credential_reference
    AND EXISTS (SELECT 1 FROM plugin_oauth_runtime_attempts a
      WHERE a.oauth_attempt_id = old.oauth_attempt_id AND a.connection_id = old.connection_id
        AND a.phase = 'credential-adopted'
        AND a.staged_credential_reference = new.credential_reference
        AND a.adoption_operation_id = new.adoption_operation_id
        AND a.adoption_receipt = new.adoption_receipt AND a.credential_lineage = new.lineage))
  OR (old.status = 'active' AND new.status = 'active' AND new.lineage = old.lineage + 1
    AND old.credential_reference IS new.credential_reference
    AND EXISTS (SELECT 1 FROM plugin_oauth_refresh_operations refresh
      WHERE refresh.connection_id = old.connection_id
        AND refresh.expected_lineage = old.lineage AND refresh.resulting_lineage = new.lineage
        AND refresh.phase = 'credential-adopted'
        AND refresh.staged_credential_reference = new.credential_reference
        AND refresh.adoption_operation_id = new.adoption_operation_id
        AND refresh.adoption_receipt = new.adoption_receipt))
  OR (old.status = 'active' AND new.status = 'revoked' AND new.lineage = old.lineage
    AND new.credential_reference IS old.credential_reference
    AND new.adoption_operation_id IS old.adoption_operation_id
    AND new.adoption_receipt IS old.adoption_receipt
    AND EXISTS (SELECT 1 FROM plugin_oauth_revocation_operations revocation
      WHERE revocation.connection_id = old.connection_id
        AND revocation.credential_lineage = old.lineage AND revocation.phase = 'cleaned'
        AND revocation.cleanup_receipt = new.cleanup_receipt)))
)
BEGIN SELECT RAISE(ABORT, 'OAuth Connection credential transition is invalid'); END;

CREATE TRIGGER plugin_oauth_connection_ready_insert
BEFORE INSERT ON plugin_connections
WHEN new.status = 'ready'
  AND EXISTS (
    SELECT 1
    FROM provider_registrations registration
    JOIN workspace_plugin_activations activation ON activation.activation_id = new.activation_id
    JOIN plugin_installations installation
      ON installation.installation_id = activation.installation_id
    JOIN plugin_versions version ON version.plugin_version_id = installation.plugin_version_id
    WHERE registration.provider_registration_id = new.provider_registration_id
      AND registration.oauth_provider_definition_digest IS NOT NULL
      AND (version.auth_profile IS NULL OR version.auth_profile IN ('workspace-oauth', 'mcp-oauth'))
  )
BEGIN
  SELECT RAISE(ABORT, 'OAuth Connection requires an exact adopted credential')
  WHERE NOT EXISTS (
    SELECT 1
    FROM plugin_oauth_connection_credentials credential
    JOIN plugin_oauth_runtime_attempts attempt
      ON attempt.oauth_attempt_id = credential.oauth_attempt_id
    WHERE credential.connection_id = new.connection_id
      AND credential.credential_reference = new.credential_reference
      AND credential.status = 'active' AND credential.lineage >= 1
      AND attempt.connection_id = new.connection_id
      AND attempt.phase IN ('credential-adopted', 'ready')
      AND attempt.adoption_operation_id = credential.adoption_operation_id
      AND attempt.adoption_receipt = credential.adoption_receipt
      AND attempt.credential_lineage = credential.lineage
  );
END;

CREATE TRIGGER plugin_oauth_connection_ready_update
BEFORE UPDATE OF status ON plugin_connections
WHEN new.status = 'ready' AND old.status <> 'ready'
  AND EXISTS (
    SELECT 1
    FROM provider_registrations registration
    JOIN workspace_plugin_activations activation ON activation.activation_id = new.activation_id
    JOIN plugin_installations installation
      ON installation.installation_id = activation.installation_id
    JOIN plugin_versions version ON version.plugin_version_id = installation.plugin_version_id
    WHERE registration.provider_registration_id = new.provider_registration_id
      AND registration.oauth_provider_definition_digest IS NOT NULL
      AND (version.auth_profile IS NULL OR version.auth_profile IN ('workspace-oauth', 'mcp-oauth'))
  )
BEGIN
  SELECT RAISE(ABORT, 'OAuth Connection requires an exact adopted credential')
  WHERE NOT EXISTS (
    SELECT 1
    FROM plugin_oauth_connection_credentials credential
    JOIN plugin_oauth_runtime_attempts attempt
      ON attempt.oauth_attempt_id = credential.oauth_attempt_id
    WHERE credential.connection_id = new.connection_id
      AND credential.credential_reference = new.credential_reference
      AND credential.status = 'active' AND credential.lineage >= 1
      AND attempt.connection_id = new.connection_id
      AND attempt.phase IN ('credential-adopted', 'ready')
      AND attempt.adoption_operation_id = credential.adoption_operation_id
      AND attempt.adoption_receipt = credential.adoption_receipt
      AND attempt.credential_lineage = credential.lineage
  );
END;

CREATE TRIGGER plugin_oauth_definition_immutable
BEFORE UPDATE ON plugin_oauth_provider_definitions
WHEN
  old.provider_definition_digest IS NOT new.provider_definition_digest
  OR old.schema_version IS NOT new.schema_version
  OR old.canonical_definition_json IS NOT new.canonical_definition_json
  OR old.scopes_json IS NOT new.scopes_json
  OR old.provider IS NOT new.provider
  OR old.resource_identity IS NOT new.resource_identity
  OR old.display_label_path_present IS NOT new.display_label_path_present
  OR old.admission_operation_id IS NOT new.admission_operation_id
  OR old.admitted_by IS NOT new.admitted_by
  OR old.source_kind IS NOT new.source_kind
  OR old.source_repository IS NOT new.source_repository
  OR old.source_revision IS NOT new.source_revision
  OR old.source_path IS NOT new.source_path
  OR old.source_content_digest IS NOT new.source_content_digest
  OR old.reviewed_at IS NOT new.reviewed_at
  OR old.created_at IS NOT new.created_at
BEGIN
  SELECT RAISE(ABORT, 'OAuth provider definition identity is immutable');
END;

CREATE TRIGGER plugin_oauth_definition_lifecycle
BEFORE UPDATE ON plugin_oauth_provider_definitions
WHEN NOT (
  old.status = 'active'
  AND new.status = 'revoked'
  AND new.revision = old.revision + 1
  AND new.updated_at >= old.updated_at
  AND new.revoked_at IS NOT NULL
  AND new.revocation_operation_id IS NOT NULL
  AND new.revoked_by IS NOT NULL
  AND new.revocation_reason IS NOT NULL
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth provider definition lifecycle transition is invalid');
END;

CREATE TRIGGER plugin_oauth_definition_retained
BEFORE DELETE ON plugin_oauth_provider_definitions
BEGIN
  SELECT RAISE(ABORT, 'OAuth provider definitions are retained');
END;

CREATE TRIGGER plugin_oauth_definition_terminalizes_material_sources
AFTER UPDATE OF status ON plugin_oauth_provider_definitions
WHEN old.status = 'active' AND new.status = 'revoked'
BEGIN
  UPDATE plugin_oauth_registration_material_sources
  SET status = 'retired', updated_at = new.updated_at, retired_at = new.updated_at,
      retirement_reason = 'provider-definition-revoked'
  WHERE provider_definition_digest = new.provider_definition_digest AND status = 'active';
END;

CREATE TRIGGER plugin_oauth_material_source_admission
BEFORE INSERT ON plugin_oauth_registration_material_sources
BEGIN
  SELECT RAISE(ABORT, 'OAuth material source revision is stale')
  WHERE new.source_revision <> COALESCE((
    SELECT MAX(s.source_revision) + 1
    FROM plugin_oauth_registration_material_sources s
    WHERE s.provider_registration_id = new.provider_registration_id
  ), 1);

  SELECT RAISE(ABORT, 'OAuth material source authority is invalid')
  WHERE NOT EXISTS (
    SELECT 1
    FROM provider_registrations r
    JOIN plugin_oauth_provider_definitions d
      ON d.provider_definition_digest = r.oauth_provider_definition_digest
     AND d.revision = r.oauth_provider_definition_revision
    WHERE r.provider_registration_id = new.provider_registration_id
      AND r.status = 'active'
      AND r.source = 'platform'
      AND r.oauth_authority_revision = new.oauth_authority_revision
      AND r.oauth_provider_definition_digest = new.provider_definition_digest
      AND r.oauth_provider_definition_revision = new.provider_definition_revision
      AND d.status = 'active'
      AND d.provider = r.provider
      AND d.resource_identity = r.resource_identity
      AND d.scopes_json = r.approved_scopes_json
      AND d.display_label_path_present = 1
      AND json_extract(d.canonical_definition_json, '$.tokenEndpointAuthMethod')
            = new.token_endpoint_auth_method
      AND (
        (new.material_origin = 'deployment-environment'
          AND r.registration_mode = 'platform-pre-registered'
          AND r.client_credential_reference IS NULL)
        OR
        (new.material_origin = 'dynamic-registration'
          AND r.registration_mode = 'dynamic'
          AND r.client_credential_reference IS NOT NULL)
        OR
        (new.material_origin = 'client-id-metadata-document'
          AND r.registration_mode = 'dynamic'
          AND r.client_credential_reference IS NOT NULL
          AND new.token_endpoint_auth_method = 'none')
      )
  );
END;

CREATE TRIGGER plugin_oauth_material_source_lifecycle
BEFORE UPDATE ON plugin_oauth_registration_material_sources
WHEN NOT (
  old.provider_registration_id IS new.provider_registration_id
  AND old.source_revision IS new.source_revision
  AND old.oauth_authority_revision IS new.oauth_authority_revision
  AND old.provider_definition_digest IS new.provider_definition_digest
  AND old.provider_definition_revision IS new.provider_definition_revision
  AND old.source_kind IS new.source_kind
  AND old.material_origin IS new.material_origin
  AND old.material_version IS new.material_version
  AND old.declaration_id IS new.declaration_id
  AND old.token_endpoint_auth_method IS new.token_endpoint_auth_method
  AND old.deployment_revision IS new.deployment_revision
  AND old.attestation_operation_id IS new.attestation_operation_id
  AND old.attested_by IS new.attested_by
  AND old.attested_at IS new.attested_at
  AND old.created_at IS new.created_at
  AND old.status = 'active'
  AND new.status = 'retired'
  AND new.updated_at >= old.updated_at
  AND new.retired_at IS NOT NULL
  AND new.retirement_reason IS NOT NULL
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth material source lifecycle is invalid');
END;

CREATE TRIGGER plugin_oauth_material_source_retained
BEFORE DELETE ON plugin_oauth_registration_material_sources
BEGIN SELECT RAISE(ABORT, 'OAuth material sources are retained'); END;

CREATE TRIGGER plugin_oauth_refresh_operation_retained
BEFORE DELETE ON plugin_oauth_refresh_operations
BEGIN
  SELECT RAISE(ABORT, 'OAuth refresh operations are retained');
END;

CREATE TRIGGER plugin_oauth_refresh_operation_transition
BEFORE UPDATE ON plugin_oauth_refresh_operations
WHEN NOT (
  old.refresh_operation_id IS new.refresh_operation_id
  AND old.connection_id IS new.connection_id
  AND old.expected_lineage IS new.expected_lineage
  AND old.resulting_lineage IS new.resulting_lineage
  AND old.claimed_at IS new.claimed_at
  AND old.created_at IS new.created_at
  AND new.updated_at >= old.updated_at
  AND (
    (old.phase = 'dispatching'
      AND new.phase IN ('possibly-dispatched', 'response-received', 'invalid-grant', 'failed'))
    OR (old.phase = 'response-received' AND new.phase IN ('credential-staged', 'failed'))
    OR (old.phase = 'credential-staged' AND new.phase IN ('credential-adopted', 'failed'))
    OR (old.phase = 'credential-adopted' AND new.phase IN ('committed', 'failed'))
  )
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth refresh transition is invalid');
END;

CREATE TRIGGER plugin_oauth_revocation_admission
BEFORE INSERT ON plugin_oauth_revocation_operations
BEGIN
  SELECT RAISE(ABORT, 'OAuth revocation requires local disconnect')
  WHERE NOT EXISTS (
    SELECT 1 FROM plugin_connections c
    WHERE c.connection_id = new.connection_id
      AND c.status = 'disconnected'
      AND c.revision = new.expected_connection_revision + 1
      AND c.disconnected_at = new.locally_disconnected_at
  );
END;

CREATE TRIGGER plugin_oauth_revocation_retained
BEFORE DELETE ON plugin_oauth_revocation_operations
BEGIN
  SELECT RAISE(ABORT, 'OAuth revocation operations are retained');
END;

CREATE TRIGGER plugin_oauth_revocation_transition
BEFORE UPDATE ON plugin_oauth_revocation_operations
WHEN NOT (
  old.revocation_operation_id IS new.revocation_operation_id
  AND old.connection_id IS new.connection_id
  AND old.expected_connection_revision IS new.expected_connection_revision
  AND old.credential_lineage IS new.credential_lineage
  AND old.selected_token IS new.selected_token
  AND old.locally_disconnected_at IS new.locally_disconnected_at
  AND old.created_at IS new.created_at
  AND new.updated_at >= old.updated_at
  AND (
    (old.phase = 'local-disconnected'
      AND new.phase IN ('dispatching', 'accepted', 'failed', 'cleaned'))
    OR (old.phase = 'dispatching'
      AND new.phase IN ('possibly-dispatched', 'accepted', 'failed'))
    OR (old.phase IN ('possibly-dispatched', 'accepted', 'failed') AND new.phase = 'cleaned')
  )
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth revocation transition is invalid');
END;

CREATE TRIGGER plugin_oauth_runtime_attempt_authority_immutable
BEFORE UPDATE ON plugin_oauth_runtime_attempts
WHEN old.oauth_attempt_id IS NOT new.oauth_attempt_id
  OR old.session_binding_digest IS NOT new.session_binding_digest
  OR old.provider_registration_id IS NOT new.provider_registration_id
  OR old.provider_definition_digest IS NOT new.provider_definition_digest
  OR old.provider_definition_revision IS NOT new.provider_definition_revision
  OR old.provider_registration_authority_revision IS NOT new.provider_registration_authority_revision
  OR old.material_source_revision IS NOT new.material_source_revision
  OR old.material_version IS NOT new.material_version
  OR old.declaration_id IS NOT new.declaration_id
  OR old.deployment_revision IS NOT new.deployment_revision
  OR old.token_endpoint_auth_method IS NOT new.token_endpoint_auth_method
  OR old.requested_scopes_json IS NOT new.requested_scopes_json
  OR old.callback_url IS NOT new.callback_url OR old.oauth_app_id IS NOT new.oauth_app_id
  OR old.oauth_app_revision IS NOT new.oauth_app_revision
  OR old.oauth_app_credential_reference IS NOT new.oauth_app_credential_reference
  OR old.dynamic_client_credential_reference IS NOT new.dynamic_client_credential_reference
  OR old.created_at IS NOT new.created_at
BEGIN SELECT RAISE(ABORT, 'OAuth runtime attempt authority is immutable'); END;

CREATE TRIGGER plugin_oauth_runtime_attempt_retained
BEFORE DELETE ON plugin_oauth_runtime_attempts
BEGIN SELECT RAISE(ABORT, 'OAuth runtime attempts are retained'); END;

CREATE TRIGGER plugin_oauth_runtime_attempt_transition
BEFORE UPDATE ON plugin_oauth_runtime_attempts
WHEN NOT (new.updated_at >= old.updated_at AND (
  (old.phase = 'pending' AND new.phase IN ('exchange-dispatching', 'expired', 'failed'))
  OR (old.phase = 'exchange-dispatching'
    AND new.phase IN ('exchange-possibly-dispatched', 'exchange-succeeded', 'failed'))
  OR (old.phase = 'exchange-possibly-dispatched' AND new.phase = 'failed')
  OR (old.phase = 'exchange-succeeded' AND new.phase IN ('credential-staged', 'failed'))
  OR (old.phase = 'credential-staged' AND new.phase IN ('projection-dispatching', 'failed'))
  OR (old.phase = 'projection-dispatching'
    AND new.phase IN ('projection-possibly-dispatched', 'projection-succeeded', 'failed'))
  OR (old.phase = 'projection-possibly-dispatched' AND new.phase = 'failed')
  OR (old.phase = 'projection-succeeded' AND new.phase IN ('validating', 'failed'))
  OR (old.phase = 'validating' AND new.phase IN ('credential-adopted', 'failed'))
  OR (old.phase = 'credential-adopted' AND new.phase IN ('ready', 'failed'))
))
BEGIN SELECT RAISE(ABORT, 'OAuth runtime attempt transition is invalid'); END;

CREATE TRIGGER plugin_openapi_version_auth_identity_insert
BEFORE INSERT ON plugin_versions
WHEN new.runtime_kind = 'managed-openapi'
BEGIN
  SELECT RAISE(ABORT, 'OpenAPI Plugin authentication provider is incompatible')
  WHERE NOT EXISTS (
    SELECT 1 FROM plugin_auth_strategy_definitions definition
    JOIN provider_registrations registration
      ON registration.provider_registration_id = new.provider_registration_id
    WHERE definition.auth_definition_digest = new.auth_definition_digest
      AND definition.revision = new.auth_definition_revision
      AND definition.profile = 'api-key' AND definition.status = 'active'
      AND json_extract(definition.canonical_definition_json, '$.providerRegistrationId') = new.provider_registration_id
      AND registration.status = 'active'
  );
END;

CREATE TRIGGER plugin_openapi_version_authority_immutable
BEFORE UPDATE ON plugin_versions
WHEN old.runtime_kind = 'managed-openapi' AND old.status IN ('published', 'revoked') AND (
  old.manifest_digest IS NOT new.manifest_digest
  OR old.artifact_digest IS NOT new.artifact_digest
  OR old.catalog_snapshot_id IS NOT new.catalog_snapshot_id
  OR old.config_schema_id IS NOT new.config_schema_id
  OR old.provider_registration_id IS NOT new.provider_registration_id
  OR old.auth_definition_digest IS NOT new.auth_definition_digest
  OR old.auth_definition_revision IS NOT new.auth_definition_revision
  OR old.allowed_hosts_json IS NOT new.allowed_hosts_json
  OR old.provenance_json IS NOT new.provenance_json
  OR old.requested_scopes_json IS NOT new.requested_scopes_json
)
BEGIN SELECT RAISE(ABORT, 'Published OpenAPI Plugin authority is immutable'); END;

CREATE TRIGGER plugin_openapi_version_publish_guard
BEFORE UPDATE OF status ON plugin_versions
WHEN old.runtime_kind = 'managed-openapi'
  AND old.status = 'publishing' AND new.status = 'published'
BEGIN
  SELECT RAISE(ABORT, 'OpenAPI Plugin publication authority is unavailable')
  WHERE NOT (
    new.auth_profile IS 'api-key'
    AND new.auth_definition_digest IS NOT NULL AND new.auth_definition_revision IS NOT NULL
    AND new.artifact_digest IS NOT NULL AND new.manifest_digest IS new.artifact_digest
    AND new.provider_registration_id IS NOT NULL
    AND EXISTS (
      SELECT 1 FROM plugin_auth_strategy_definitions definition
      JOIN provider_registrations registration
        ON registration.provider_registration_id = new.provider_registration_id
      JOIN plugin_artifacts artifact ON artifact.artifact_digest = new.artifact_digest
      JOIN plugin_publication_intents intent
        ON intent.plugin_version_id = new.plugin_version_id
       AND intent.artifact_digest = new.artifact_digest
      WHERE definition.auth_definition_digest = new.auth_definition_digest
        AND definition.revision = new.auth_definition_revision
        AND definition.profile = 'api-key' AND definition.status = 'active'
        AND json_extract(definition.canonical_definition_json, '$.providerRegistrationId') = new.provider_registration_id
        AND registration.status = 'active' AND artifact.status = 'available'
        AND artifact.verified_at IS NOT NULL AND intent.status = 'artifact-verified'
    )
  );
END;

CREATE TRIGGER plugin_openapi_version_requires_staging
BEFORE INSERT ON plugin_versions
WHEN new.runtime_kind = 'managed-openapi' AND new.status <> 'publishing'
BEGIN SELECT RAISE(ABORT, 'OpenAPI Plugin version must be staged before publication'); END;

CREATE TRIGGER plugin_publication_intent_oauth_source_insert
BEFORE INSERT ON plugin_publication_intents
BEGIN
  SELECT RAISE(ABORT, 'Plugin publication intent OAuth source shape is invalid') WHERE NOT (
    (new.provider_registration_material_source_revision IS NULL AND EXISTS (
      SELECT 1 FROM plugin_versions v LEFT JOIN provider_registrations r
        ON r.provider_registration_id = v.provider_registration_id
      WHERE v.plugin_version_id = new.plugin_version_id
        AND (v.authentication_kind <> 'oauth'
          OR r.registration_mode IN ('workspace-oauth-app', 'dynamic'))))
    OR (new.provider_registration_material_source_revision IS NOT NULL AND EXISTS (
      SELECT 1 FROM plugin_versions v JOIN provider_registrations r
        ON r.provider_registration_id = v.provider_registration_id
      JOIN plugin_oauth_registration_material_sources s
        ON s.provider_registration_id = r.provider_registration_id
      WHERE v.plugin_version_id = new.plugin_version_id AND v.authentication_kind = 'oauth'
        AND r.registration_mode = 'platform-pre-registered' AND r.status = 'active'
        AND s.source_revision = new.provider_registration_material_source_revision
        AND s.status = 'active'))
  );
END;

CREATE TRIGGER plugin_records_retained_no_delete_connection
BEFORE DELETE ON plugin_connections
BEGIN
  SELECT RAISE(ABORT, 'Plugin Connections are retained in v0');
END;

CREATE TRIGGER plugin_records_retained_no_delete_installation
BEFORE DELETE ON plugin_installations
BEGIN
  SELECT RAISE(ABORT, 'Plugin installations are retained in v0');
END;

CREATE TRIGGER plugin_records_retained_no_delete_invocation
BEFORE DELETE ON plugin_invocations
BEGIN
  SELECT RAISE(ABORT, 'Plugin invocations are retained in v0');
END;

CREATE TRIGGER plugin_service_event_subscription_operations_no_delete BEFORE DELETE ON plugin_service_event_subscription_operations
BEGIN SELECT RAISE(ABORT, 'Plugin Service subscription operations are retained'); END;

CREATE TRIGGER plugin_service_event_subscription_operations_no_update BEFORE UPDATE ON plugin_service_event_subscription_operations
BEGIN SELECT RAISE(ABORT, 'Plugin Service subscription operations are immutable'); END;

CREATE TRIGGER plugin_service_event_subscription_versions_no_delete BEFORE DELETE ON plugin_service_event_subscription_versions
BEGIN SELECT RAISE(ABORT, 'Plugin Service subscription history is retained'); END;

CREATE TRIGGER plugin_service_event_subscription_versions_no_update BEFORE UPDATE ON plugin_service_event_subscription_versions
BEGIN SELECT RAISE(ABORT, 'Plugin Service subscription history is immutable'); END;

CREATE TRIGGER plugin_service_usage_event_scope BEFORE INSERT ON plugin_usage_events
WHEN NEW.service_tool_call_id IS NOT NULL AND (
 NEW.agent_id IS NOT NULL OR NEW.invocation_id IS NOT NULL OR NOT EXISTS (
 SELECT 1 FROM plugin_service_tool_calls call WHERE call.tool_call_id=NEW.service_tool_call_id
 AND call.workspace_id=NEW.workspace_id AND call.plugin_version_id=NEW.plugin_version_id AND call.connection_id=NEW.connection_id))
BEGIN SELECT RAISE(ABORT,'invalid Service Plugin usage scope'); END;

CREATE TRIGGER plugin_service_usage_interval_scope BEFORE INSERT ON plugin_usage_intervals
WHEN NEW.service_tool_call_id IS NOT NULL AND (NEW.agent_id IS NOT NULL OR NOT EXISTS (
 SELECT 1 FROM plugin_service_tool_calls call WHERE call.tool_call_id=NEW.service_tool_call_id
 AND call.workspace_id=NEW.workspace_id AND call.plugin_version_id=NEW.plugin_version_id))
BEGIN SELECT RAISE(ABORT,'invalid Service Plugin interval scope'); END;

CREATE TRIGGER plugin_setup_guides_immutable_delete
BEFORE DELETE ON plugin_setup_guides
BEGIN
  SELECT RAISE(ABORT, 'plugin setup guide revisions are immutable');
END;

CREATE TRIGGER plugin_setup_guides_immutable_update
BEFORE UPDATE ON plugin_setup_guides
BEGIN
  SELECT RAISE(ABORT, 'plugin setup guide revisions are immutable');
END;

CREATE TRIGGER plugin_terminal_turn_cancel_approvals
AFTER INSERT ON plugin_terminal_turns
BEGIN
  UPDATE plugin_approvals SET status = 'cancelled', decided_at = NEW.completed_at
  WHERE status = 'pending' AND NOT EXISTS (
    SELECT 1 FROM plugin_work_approvals work
    WHERE work.approval_id = plugin_approvals.approval_id
  ) AND invocation_id IN (
    SELECT invocation_id FROM plugin_invocations
    WHERE agent_id = NEW.agent_id AND conversation_id = NEW.conversation_id
      AND turn_id = NEW.turn_id
  );
  UPDATE plugin_tool_calls SET dispatch_status = 'cancelled', updated_at = NEW.completed_at
  WHERE dispatch_status IN ('approval-required', 'reserved') AND NOT EXISTS (
    SELECT 1 FROM plugin_approvals approval
    JOIN plugin_work_approvals work ON work.approval_id = approval.approval_id
    WHERE approval.tool_call_id = plugin_tool_calls.tool_call_id
  ) AND invocation_id IN (
    SELECT invocation_id FROM plugin_invocations
    WHERE agent_id = NEW.agent_id AND conversation_id = NEW.conversation_id
      AND turn_id = NEW.turn_id
  );
  UPDATE plugin_invocations SET status = 'cancelled', completed_at = NEW.completed_at
  WHERE status IN ('admitted', 'running', 'awaiting-approval')
    AND agent_id = NEW.agent_id AND conversation_id = NEW.conversation_id
    AND turn_id = NEW.turn_id
    AND NOT EXISTS (
      SELECT 1 FROM plugin_approvals approval
      JOIN plugin_work_approvals work ON work.approval_id = approval.approval_id
      WHERE approval.invocation_id = plugin_invocations.invocation_id
    );
END;

CREATE TRIGGER plugin_tool_call_runtime_definition_immutable
BEFORE UPDATE OF runtime_tool_definition_json ON plugin_tool_calls
WHEN OLD.runtime_tool_definition_json IS NOT NEW.runtime_tool_definition_json
BEGIN
  SELECT RAISE(ABORT, 'Plugin runtime tool definition is immutable');
END;

CREATE TRIGGER plugin_tool_policies_authority_delete
AFTER DELETE ON plugin_tool_policies
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM agent_plugin_grants WHERE grant_id = OLD.grant_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER plugin_tool_policies_authority_insert
AFTER INSERT ON plugin_tool_policies
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM agent_plugin_grants WHERE grant_id = NEW.grant_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER plugin_tool_policies_authority_update
AFTER UPDATE ON plugin_tool_policies
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision)
  SELECT workspace_id, 1 FROM agent_plugin_grants WHERE grant_id = NEW.grant_id
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER plugin_usage_rollup_interval_settled_delete
AFTER DELETE ON plugin_usage_intervals
WHEN old.outcome <> 'active'
BEGIN
  UPDATE plugin_usage_rollups SET
    sandbox_duration_millis = sandbox_duration_millis - COALESCE(old.sandbox_duration_millis, 0),
    executor_duration_millis = executor_duration_millis
      - (CASE WHEN old.sandbox_kind = 'executor' THEN COALESCE(old.sandbox_duration_millis, 0) ELSE 0 END),
    plugin_host_duration_millis = plugin_host_duration_millis
      - (CASE WHEN old.sandbox_kind = 'plugin-host' THEN COALESCE(old.sandbox_duration_millis, 0) ELSE 0 END),
    attempt_count = attempt_count - 1,
    completed_count = completed_count - (old.outcome = 'completed'),
    failed_count = failed_count - (old.outcome = 'failed'),
    cancelled_count = cancelled_count - (old.outcome = 'cancelled'),
    uncertain_interval_count = uncertain_interval_count
      - (old.measurement_quality IN ('uncertain', 'upper-bound'))
  WHERE workspace_id = old.workspace_id;
END;

CREATE TRIGGER plugin_usage_rollup_interval_settled_insert
AFTER INSERT ON plugin_usage_intervals
WHEN new.outcome <> 'active'
BEGIN
  INSERT INTO plugin_usage_rollups (
    workspace_id, sandbox_duration_millis, executor_duration_millis,
    plugin_host_duration_millis, attempt_count, completed_count, failed_count,
    cancelled_count, uncertain_interval_count
  )
  VALUES (
    new.workspace_id,
    COALESCE(new.sandbox_duration_millis, 0),
    CASE WHEN new.sandbox_kind = 'executor' THEN COALESCE(new.sandbox_duration_millis, 0) ELSE 0 END,
    CASE WHEN new.sandbox_kind = 'plugin-host' THEN COALESCE(new.sandbox_duration_millis, 0) ELSE 0 END,
    1,
    new.outcome = 'completed',
    new.outcome = 'failed',
    new.outcome = 'cancelled',
    new.measurement_quality IN ('uncertain', 'upper-bound')
  )
  ON CONFLICT (workspace_id) DO UPDATE SET
    sandbox_duration_millis = plugin_usage_rollups.sandbox_duration_millis + excluded.sandbox_duration_millis,
    executor_duration_millis = plugin_usage_rollups.executor_duration_millis + excluded.executor_duration_millis,
    plugin_host_duration_millis = plugin_usage_rollups.plugin_host_duration_millis + excluded.plugin_host_duration_millis,
    attempt_count = plugin_usage_rollups.attempt_count + excluded.attempt_count,
    completed_count = plugin_usage_rollups.completed_count + excluded.completed_count,
    failed_count = plugin_usage_rollups.failed_count + excluded.failed_count,
    cancelled_count = plugin_usage_rollups.cancelled_count + excluded.cancelled_count,
    uncertain_interval_count = plugin_usage_rollups.uncertain_interval_count + excluded.uncertain_interval_count;
END;

CREATE TRIGGER plugin_usage_rollup_interval_settled_update
AFTER UPDATE ON plugin_usage_intervals
WHEN new.outcome <> 'active'
BEGIN
  INSERT INTO plugin_usage_rollups (
    workspace_id, sandbox_duration_millis, executor_duration_millis,
    plugin_host_duration_millis, attempt_count, completed_count, failed_count,
    cancelled_count, uncertain_interval_count
  )
  VALUES (
    new.workspace_id,
    COALESCE(new.sandbox_duration_millis, 0),
    CASE WHEN new.sandbox_kind = 'executor' THEN COALESCE(new.sandbox_duration_millis, 0) ELSE 0 END,
    CASE WHEN new.sandbox_kind = 'plugin-host' THEN COALESCE(new.sandbox_duration_millis, 0) ELSE 0 END,
    1,
    new.outcome = 'completed',
    new.outcome = 'failed',
    new.outcome = 'cancelled',
    new.measurement_quality IN ('uncertain', 'upper-bound')
  )
  ON CONFLICT (workspace_id) DO UPDATE SET
    sandbox_duration_millis = plugin_usage_rollups.sandbox_duration_millis + excluded.sandbox_duration_millis,
    executor_duration_millis = plugin_usage_rollups.executor_duration_millis + excluded.executor_duration_millis,
    plugin_host_duration_millis = plugin_usage_rollups.plugin_host_duration_millis + excluded.plugin_host_duration_millis,
    attempt_count = plugin_usage_rollups.attempt_count + excluded.attempt_count,
    completed_count = plugin_usage_rollups.completed_count + excluded.completed_count,
    failed_count = plugin_usage_rollups.failed_count + excluded.failed_count,
    cancelled_count = plugin_usage_rollups.cancelled_count + excluded.cancelled_count,
    uncertain_interval_count = plugin_usage_rollups.uncertain_interval_count + excluded.uncertain_interval_count;
END;

CREATE TRIGGER plugin_usage_rollup_interval_unsettled_update
AFTER UPDATE ON plugin_usage_intervals
WHEN old.outcome <> 'active'
BEGIN
  INSERT INTO plugin_usage_rollups (
    workspace_id, sandbox_duration_millis, executor_duration_millis,
    plugin_host_duration_millis, attempt_count, completed_count, failed_count,
    cancelled_count, uncertain_interval_count
  )
  VALUES (
    old.workspace_id,
    -COALESCE(old.sandbox_duration_millis, 0),
    -(CASE WHEN old.sandbox_kind = 'executor' THEN COALESCE(old.sandbox_duration_millis, 0) ELSE 0 END),
    -(CASE WHEN old.sandbox_kind = 'plugin-host' THEN COALESCE(old.sandbox_duration_millis, 0) ELSE 0 END),
    -1,
    -(old.outcome = 'completed'),
    -(old.outcome = 'failed'),
    -(old.outcome = 'cancelled'),
    -(old.measurement_quality IN ('uncertain', 'upper-bound'))
  )
  ON CONFLICT (workspace_id) DO UPDATE SET
    sandbox_duration_millis = plugin_usage_rollups.sandbox_duration_millis + excluded.sandbox_duration_millis,
    executor_duration_millis = plugin_usage_rollups.executor_duration_millis + excluded.executor_duration_millis,
    plugin_host_duration_millis = plugin_usage_rollups.plugin_host_duration_millis + excluded.plugin_host_duration_millis,
    attempt_count = plugin_usage_rollups.attempt_count + excluded.attempt_count,
    completed_count = plugin_usage_rollups.completed_count + excluded.completed_count,
    failed_count = plugin_usage_rollups.failed_count + excluded.failed_count,
    cancelled_count = plugin_usage_rollups.cancelled_count + excluded.cancelled_count,
    uncertain_interval_count = plugin_usage_rollups.uncertain_interval_count + excluded.uncertain_interval_count;
END;

CREATE TRIGGER plugin_usage_rollup_machine_remote_invocation_insert
AFTER INSERT ON plugin_machine_remote_invocation_facts
BEGIN
  INSERT INTO plugin_usage_rollups (workspace_id, remote_invocation_count)
  SELECT workspace_id, 1 FROM plugin_machine_tool_calls WHERE tool_call_id = new.tool_call_id
  ON CONFLICT (workspace_id) DO UPDATE SET
    remote_invocation_count = plugin_usage_rollups.remote_invocation_count + 1;
END;

CREATE TRIGGER plugin_usage_rollup_remote_invocation_delete
AFTER DELETE ON plugin_remote_invocation_facts
BEGIN
  UPDATE plugin_usage_rollups SET remote_invocation_count = remote_invocation_count - 1
  WHERE workspace_id = (
    SELECT v.workspace_id FROM plugin_invocations v WHERE v.invocation_id = old.invocation_id
  );
END;

CREATE TRIGGER plugin_usage_rollup_remote_invocation_insert
AFTER INSERT ON plugin_remote_invocation_facts
BEGIN
  INSERT INTO plugin_usage_rollups (workspace_id, remote_invocation_count)
  SELECT v.workspace_id, 1 FROM plugin_invocations v
  WHERE v.invocation_id = new.invocation_id
  ON CONFLICT (workspace_id) DO UPDATE SET
    remote_invocation_count = plugin_usage_rollups.remote_invocation_count + 1;
END;

CREATE TRIGGER plugin_usage_rollup_service_remote_invocation_delete
AFTER DELETE ON plugin_service_remote_invocation_facts
BEGIN
  UPDATE plugin_usage_rollups SET remote_invocation_count = remote_invocation_count - 1
  WHERE workspace_id = (
    SELECT c.workspace_id FROM plugin_service_tool_calls c WHERE c.tool_call_id = old.tool_call_id
  );
END;

CREATE TRIGGER plugin_usage_rollup_service_remote_invocation_insert
AFTER INSERT ON plugin_service_remote_invocation_facts
BEGIN
  INSERT INTO plugin_usage_rollups (workspace_id, remote_invocation_count)
  SELECT c.workspace_id, 1 FROM plugin_service_tool_calls c
  WHERE c.tool_call_id = new.tool_call_id
  ON CONFLICT (workspace_id) DO UPDATE SET
    remote_invocation_count = plugin_usage_rollups.remote_invocation_count + 1;
END;

CREATE TRIGGER plugin_user_event_activation_after_change
AFTER UPDATE ON workspace_plugin_activations
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, i.user_id, 'activation' FROM plugin_installations i
  WHERE i.installation_id = new.installation_id;
END;

CREATE TRIGGER plugin_user_event_activation_after_insert
AFTER INSERT ON workspace_plugin_activations
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, i.user_id, 'activation' FROM plugin_installations i
  WHERE i.installation_id = new.installation_id;
END;

CREATE TRIGGER plugin_user_event_approval_after_insert
AFTER INSERT ON plugin_approvals
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, user_id, 'approval' FROM workspace_memberships
  WHERE workspace_id = new.workspace_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_user_event_approval_after_update
AFTER UPDATE ON plugin_approvals
WHEN new.status <> old.status OR new.resumed_at IS NOT old.resumed_at
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, user_id, 'approval' FROM workspace_memberships
  WHERE workspace_id = new.workspace_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_user_event_connection_after_insert
AFTER INSERT ON plugin_connections
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT a.workspace_id, i.user_id, 'connection'
  FROM workspace_plugin_activations a
  JOIN plugin_installations i ON i.installation_id = a.installation_id
  WHERE a.activation_id = new.activation_id;
END;

CREATE TRIGGER plugin_user_event_connection_after_update
AFTER UPDATE ON plugin_connections
WHEN new.revision <> old.revision OR new.status <> old.status
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT a.workspace_id, i.user_id, 'connection'
  FROM workspace_plugin_activations a
  JOIN plugin_installations i ON i.installation_id = a.installation_id
  WHERE a.activation_id = new.activation_id;
END;

CREATE TRIGGER plugin_user_event_grant_after_insert
AFTER INSERT ON agent_plugin_grants
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, user_id, 'grant' FROM workspace_memberships
  WHERE workspace_id = new.workspace_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_user_event_grant_after_update
AFTER UPDATE ON agent_plugin_grants
WHEN new.revision <> old.revision OR new.status <> old.status
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, user_id, 'grant' FROM workspace_memberships
  WHERE workspace_id = new.workspace_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_user_event_installation_after_insert
AFTER INSERT ON plugin_installations
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT workspace_id, user_id, 'installation' FROM workspace_memberships
  WHERE user_id = new.user_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_user_event_installation_after_update
AFTER UPDATE ON plugin_installations
WHEN new.revision <> old.revision OR new.status <> old.status
BEGIN
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT workspace_id, user_id, 'installation' FROM workspace_memberships
  WHERE user_id = new.user_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_user_event_usage_after_insert
AFTER INSERT ON plugin_usage_events
BEGIN
  DELETE FROM plugin_user_event_outbox
  WHERE change_kind = 'usage' AND workspace_id = new.workspace_id
    AND user_id IN (
      SELECT user_id FROM workspace_memberships
      WHERE workspace_id = new.workspace_id AND role = 'owner' AND status = 'active'
    );
  INSERT INTO plugin_user_event_outbox (workspace_id, user_id, change_kind)
  SELECT new.workspace_id, user_id, 'usage' FROM workspace_memberships
  WHERE workspace_id = new.workspace_id AND role = 'owner' AND status = 'active';
END;

CREATE TRIGGER plugin_version_auth_authority_immutable
BEFORE UPDATE ON plugin_versions
WHEN old.runtime_kind IS NOT new.runtime_kind
  OR old.authentication_kind IS NOT new.authentication_kind
  OR old.provider_registration_id IS NOT new.provider_registration_id
  OR old.requested_scopes_json IS NOT new.requested_scopes_json
  OR old.provider_registration_authority_revision IS NOT new.provider_registration_authority_revision
  OR old.provider_definition_digest IS NOT new.provider_definition_digest
  OR old.provider_definition_revision IS NOT new.provider_definition_revision
BEGIN SELECT RAISE(ABORT, 'Plugin version authentication authority is immutable'); END;

CREATE TRIGGER plugin_version_auth_strategy_immutable
BEFORE UPDATE ON plugin_versions
WHEN old.status IN ('published', 'revoked') AND (
  old.auth_profile IS NOT new.auth_profile
  OR old.auth_definition_digest IS NOT new.auth_definition_digest
  OR old.auth_definition_revision IS NOT new.auth_definition_revision)
BEGIN SELECT RAISE(ABORT, 'Published Plugin authentication strategy is immutable'); END;

CREATE TRIGGER plugin_version_auth_strategy_shape_insert
BEFORE INSERT ON plugin_versions
WHEN new.auth_profile IS NOT NULL
BEGIN
  SELECT RAISE(ABORT, 'Plugin version authentication strategy authority is invalid')
  WHERE new.auth_definition_digest IS NULL OR new.auth_definition_revision IS NULL
    OR NOT EXISTS (SELECT 1 FROM plugin_auth_strategy_definitions definition
      WHERE definition.auth_definition_digest = new.auth_definition_digest
        AND definition.revision = new.auth_definition_revision
        AND definition.profile = new.auth_profile AND definition.status = 'active');
  SELECT RAISE(ABORT, 'Plugin version authentication profile is incompatible')
  WHERE NOT ((new.auth_profile IN ('workspace-oauth', 'mcp-oauth', 'device-oauth')
    AND new.authentication_kind = 'oauth')
    OR (new.auth_profile = 'api-key' AND new.authentication_kind = 'none'));
END;

CREATE TRIGGER plugin_version_event_catalogs_no_delete
BEFORE DELETE ON plugin_version_event_catalogs
BEGIN
  SELECT RAISE(ABORT, 'Plugin event catalogs are retained');
END;

CREATE TRIGGER plugin_version_event_catalogs_no_update
BEFORE UPDATE ON plugin_version_event_catalogs
BEGIN
  SELECT RAISE(ABORT, 'Plugin event catalogs are immutable');
END;

CREATE TRIGGER plugin_version_immutable_after_publication
BEFORE UPDATE ON plugin_versions
WHEN old.status IN ('published', 'revoked') AND (
  old.plugin_definition_id <> new.plugin_definition_id OR old.semantic_version <> new.semantic_version
  OR old.manifest_digest <> new.manifest_digest OR old.catalog_snapshot_id <> new.catalog_snapshot_id
  OR old.config_schema_id <> new.config_schema_id OR old.runtime_kind <> new.runtime_kind
  OR COALESCE(old.artifact_digest, '') <> COALESCE(new.artifact_digest, '')
  OR COALESCE(old.endpoint_registration_id, '') <> COALESCE(new.endpoint_registration_id, '')
)
BEGIN SELECT RAISE(ABORT, 'published Plugin version authority is immutable'); END;

CREATE TRIGGER plugin_version_oauth_publish_guard
BEFORE UPDATE OF status ON plugin_versions
WHEN old.provider_definition_digest IS NOT NULL AND old.status = 'publishing' AND new.status = 'published'
BEGIN
  SELECT RAISE(ABORT, 'Plugin version OAuth publication authority is unavailable')
  WHERE NOT EXISTS (
    SELECT 1 FROM provider_registrations r
    JOIN plugin_oauth_provider_definitions d
      ON d.provider_definition_digest = old.provider_definition_digest
     AND d.revision = old.provider_definition_revision
    JOIN plugin_publication_intents i ON i.plugin_version_id = old.plugin_version_id
    WHERE r.provider_registration_id = old.provider_registration_id AND r.status = 'active'
      AND r.source = 'platform' AND r.provider = d.provider AND r.resource_identity = d.resource_identity
      AND r.approved_scopes_json = old.requested_scopes_json AND d.scopes_json = old.requested_scopes_json
      AND d.status = 'active' AND d.display_label_path_present = 1
      AND ((r.registration_mode = 'workspace-oauth-app'
          AND r.oauth_authority_revision = old.provider_registration_authority_revision
          AND i.provider_registration_material_source_revision IS NULL)
        OR (r.registration_mode = 'dynamic' AND old.provider_registration_authority_revision IS NULL
          AND i.provider_registration_material_source_revision IS NULL)
        OR (r.registration_mode = 'platform-pre-registered'
          AND r.oauth_authority_revision = old.provider_registration_authority_revision
          AND EXISTS (SELECT 1 FROM plugin_oauth_registration_material_sources s
            WHERE s.provider_registration_id = r.provider_registration_id
              AND s.source_revision = i.provider_registration_material_source_revision
              AND s.status = 'active')))
  );
END;

CREATE TRIGGER plugin_version_oauth_shape_insert
BEFORE INSERT ON plugin_versions
BEGIN
  SELECT RAISE(ABORT, 'Plugin version OAuth authority shape is invalid') WHERE NOT (
    (new.auth_profile = 'device-oauth' AND new.authentication_kind = 'oauth'
      AND new.provider_registration_id IS NOT NULL
      AND new.provider_registration_authority_revision IS NOT NULL
      AND new.provider_definition_digest IS NOT NULL AND new.provider_definition_revision IS NOT NULL)
    OR (new.runtime_kind = 'managed-remote-mcp' AND new.auth_profile = 'mcp-oauth'
      AND new.authentication_kind = 'oauth' AND new.provider_registration_id IS NOT NULL
      AND new.provider_registration_authority_revision IS NOT NULL
      AND new.provider_definition_digest IS NOT NULL AND new.provider_definition_revision IS NOT NULL
      AND (new.requested_scopes_json <> '[]' OR (
        new.requested_scopes_json = '[]' AND EXISTS (
          SELECT 1 FROM provider_registrations scope_registration
          JOIN plugin_oauth_provider_definitions scope_definition
            ON scope_definition.provider_definition_digest = new.provider_definition_digest
           AND scope_definition.revision = new.provider_definition_revision
          WHERE scope_registration.provider_registration_id = new.provider_registration_id
            AND scope_registration.registration_mode = 'platform-pre-registered'
            AND scope_registration.oauth_provider_definition_digest = scope_definition.provider_definition_digest
            AND scope_registration.oauth_provider_definition_revision = scope_definition.revision
            AND json_extract(scope_definition.canonical_definition_json, '$.scopeAuthority') = 'registered-app-permissions'))))
    OR (new.runtime_kind = 'managed-remote-mcp' AND new.auth_profile = 'mcp-oauth'
      AND new.authentication_kind = 'oauth' AND new.provider_registration_id IS NOT NULL
      AND new.provider_registration_authority_revision IS NULL
      AND new.provider_definition_digest IS NOT NULL AND new.provider_definition_revision IS NOT NULL
      AND new.requested_scopes_json = '[]' AND EXISTS (
        SELECT 1 FROM provider_registrations scope_registration
        JOIN plugin_oauth_provider_definitions scope_definition
          ON scope_definition.provider_definition_digest = new.provider_definition_digest
         AND scope_definition.revision = new.provider_definition_revision
        JOIN plugin_auth_strategy_definitions scope_auth
          ON scope_auth.auth_definition_digest = new.auth_definition_digest
         AND scope_auth.revision = new.auth_definition_revision
        WHERE scope_registration.provider_registration_id = new.provider_registration_id
          AND scope_registration.registration_mode = 'dynamic'
          AND scope_registration.approved_scopes_json = '[]'
          AND scope_definition.scopes_json = '[]'
          AND json_extract(scope_definition.canonical_definition_json, '$.scopeAuthority') = 'registered-app-permissions'
          AND scope_auth.profile = 'mcp-oauth'
          AND json_extract(scope_auth.canonical_definition_json, '$.clientRegistration.kind') = 'dynamic'
          AND json_extract(scope_auth.canonical_definition_json, '$.providerRegistrationId') = new.provider_registration_id
          AND json_extract(scope_auth.canonical_definition_json, '$.providerDefinitionDigest') = new.provider_definition_digest))
    OR (new.authentication_kind = 'oauth' AND new.provider_registration_id IS NOT NULL
      AND new.provider_definition_digest IS NOT NULL AND new.provider_definition_revision IS NOT NULL
      AND new.requested_scopes_json <> '[]'
      AND ((new.runtime_kind = 'managed-package' AND new.provider_registration_authority_revision IS NOT NULL)
        OR (new.runtime_kind = 'managed-remote-mcp' AND new.provider_registration_authority_revision IS NULL)))
    OR (new.runtime_kind = 'managed-remote-mcp' AND new.authentication_kind = 'oauth'
      AND new.provider_registration_id IS NOT NULL
      AND new.provider_registration_authority_revision IS NULL
      AND new.provider_definition_digest IS NULL AND new.provider_definition_revision IS NULL)
    OR (NOT (new.runtime_kind IN ('managed-package', 'managed-remote-mcp')
      AND new.authentication_kind = 'oauth')
      AND new.provider_registration_authority_revision IS NULL
      AND new.provider_definition_digest IS NULL AND new.provider_definition_revision IS NULL)
  );
  SELECT RAISE(ABORT, 'Plugin version OAuth publication authority is invalid')
  WHERE new.provider_definition_digest IS NOT NULL AND new.auth_profile <> 'device-oauth'
    AND NOT EXISTS (
    SELECT 1 FROM provider_registrations r
    JOIN plugin_oauth_provider_definitions d
      ON d.provider_definition_digest = new.provider_definition_digest
     AND d.revision = new.provider_definition_revision
    WHERE r.provider_registration_id = new.provider_registration_id AND r.status = 'active'
      AND r.source = 'platform' AND r.provider = d.provider AND r.resource_identity = d.resource_identity
      AND r.approved_scopes_json = new.requested_scopes_json AND d.scopes_json = new.requested_scopes_json
      AND d.status = 'active' AND d.display_label_path_present = 1
      AND ((new.runtime_kind = 'managed-package'
          AND r.registration_mode IN ('workspace-oauth-app', 'platform-pre-registered')
          AND r.oauth_authority_revision = new.provider_registration_authority_revision)
        OR (new.runtime_kind = 'managed-remote-mcp' AND r.registration_mode = 'dynamic'
          AND new.provider_registration_authority_revision IS NULL)
        OR (new.runtime_kind = 'managed-remote-mcp' AND new.auth_profile = 'mcp-oauth'
          AND r.registration_mode = 'platform-pre-registered'
          AND r.client_credential_reference IS NULL
          AND r.oauth_authority_revision = new.provider_registration_authority_revision
          AND r.oauth_provider_definition_digest = d.provider_definition_digest
          AND r.oauth_provider_definition_revision = d.revision
          AND EXISTS (SELECT 1 FROM plugin_auth_strategy_definitions auth
            WHERE auth.auth_definition_digest = new.auth_definition_digest
              AND auth.revision = new.auth_definition_revision
              AND auth.profile = 'mcp-oauth' AND auth.status = 'active'
              AND json_extract(auth.canonical_definition_json, '$.clientRegistration.kind') = 'pre-registered'
              AND json_extract(auth.canonical_definition_json, '$.providerRegistrationId') = r.provider_registration_id
              AND json_extract(auth.canonical_definition_json, '$.providerDefinitionDigest') = d.provider_definition_digest)
          AND EXISTS (SELECT 1 FROM plugin_oauth_registration_material_sources material
            WHERE material.provider_registration_id = r.provider_registration_id
              AND material.oauth_authority_revision = r.oauth_authority_revision
              AND material.provider_definition_digest = d.provider_definition_digest
              AND material.provider_definition_revision = d.revision
              AND material.source_kind = 'deployment-environment'
              AND material.material_origin = 'deployment-environment'
              AND material.token_endpoint_auth_method = json_extract(d.canonical_definition_json, '$.tokenEndpointAuthMethod')
              AND material.status = 'active')))
  );
END;

CREATE TRIGGER portal_identity_immutable
BEFORE UPDATE OF portal_id, workspace_id, owner_user_id, revision_id, created_at ON portals
BEGIN SELECT RAISE(ABORT, 'Portal snapshot identity is immutable'); END;

CREATE TRIGGER portal_no_delete BEFORE DELETE ON portals
BEGIN SELECT RAISE(ABORT, 'Portals are soft deleted'); END;

CREATE TRIGGER portal_policy_transition
BEFORE UPDATE OF visibility, policy_version, status, updated_at ON portals
WHEN OLD.status <> 'active' OR NEW.policy_version <> OLD.policy_version + 1 OR NEW.updated_at < OLD.updated_at
BEGIN SELECT RAISE(ABORT, 'Portal policy must advance monotonically from active state'); END;

CREATE TRIGGER provider_registration_oauth_admission_insert
BEFORE INSERT ON provider_registrations
WHEN new.oauth_provider_definition_digest IS NOT NULL
BEGIN
  SELECT RAISE(ABORT, 'OAuth Provider Registration admission is invalid')
  WHERE new.source <> 'platform' OR new.status <> 'active' OR new.oauth_authority_revision <> 1
    OR new.client_credential_reference IS NOT NULL
    OR new.registration_mode NOT IN ('workspace-oauth-app', 'platform-pre-registered')
    OR (new.registration_mode = 'workspace-oauth-app' AND (
      new.authorization_metadata_url IS NOT NULL OR new.authorization_endpoint IS NOT NULL
      OR new.token_endpoint IS NOT NULL OR new.registration_endpoint IS NOT NULL
      OR new.userinfo_endpoint IS NOT NULL OR new.revocation_endpoint IS NOT NULL
      OR new.metadata_digest IS NOT NULL OR new.dynamic_registration_claim IS NOT NULL
      OR new.dynamic_registration_claimed_at IS NOT NULL))
    OR NOT EXISTS (
      SELECT 1 FROM plugin_oauth_provider_definitions d
      WHERE d.provider_definition_digest = new.oauth_provider_definition_digest
        AND d.revision = new.oauth_provider_definition_revision AND d.status = 'active'
        AND d.provider = new.provider AND d.resource_identity = new.resource_identity
        AND d.scopes_json = new.approved_scopes_json AND d.display_label_path_present = 1
        AND (new.registration_mode <> 'workspace-oauth-app'
          OR json_extract(d.canonical_definition_json, '$.tokenEndpointAuthMethod')
            IN ('client_secret_post', 'client_secret_basic'))
    );
END;

CREATE TRIGGER provider_registration_oauth_no_upgrade
BEFORE UPDATE ON provider_registrations
WHEN old.oauth_provider_definition_digest IS NULL
  AND (
    new.oauth_provider_definition_digest IS NOT NULL
    OR new.oauth_provider_definition_revision IS NOT NULL
    OR new.oauth_authority_revision IS NOT NULL
  )
BEGIN
  SELECT RAISE(ABORT, 'Legacy Provider Registration cannot become generic OAuth')
  WHERE NOT (
    old.registration_mode = 'dynamic'
    AND old.source = 'platform'
    AND old.status = 'active'
    AND old.oauth_provider_definition_digest IS NULL
    AND old.oauth_provider_definition_revision IS NULL
    AND old.oauth_authority_revision IS NULL
    AND old.client_credential_reference IS NULL
    AND new.registration_mode = 'dynamic'
    AND new.source = 'platform'
    AND new.status = 'active'
    AND new.oauth_provider_definition_digest IS NOT NULL
    AND new.oauth_provider_definition_revision IS NOT NULL
    AND new.oauth_authority_revision = 1
    AND new.client_credential_reference IS NOT NULL
    AND new.authorization_endpoint IS NOT NULL
    AND new.token_endpoint IS NOT NULL
    AND (
      new.registration_endpoint IS NOT NULL
      OR EXISTS (
        SELECT 1
        FROM plugin_oauth_provider_definitions public_client_definition
        WHERE public_client_definition.provider_definition_digest =
              new.oauth_provider_definition_digest
          AND public_client_definition.revision = new.oauth_provider_definition_revision
          AND json_extract(
            public_client_definition.canonical_definition_json,
            '$.tokenEndpointAuthMethod'
          ) = 'none'
      )
    )
    AND new.metadata_digest IS NOT NULL
    AND new.dynamic_registration_claim IS NULL
    AND new.dynamic_registration_claimed_at IS NULL
    AND EXISTS (
      SELECT 1
      FROM plugin_oauth_provider_definitions d
      WHERE d.provider_definition_digest = new.oauth_provider_definition_digest
        AND d.revision = new.oauth_provider_definition_revision
        AND d.status = 'active'
        AND d.provider = new.provider
        AND d.resource_identity = new.resource_identity
        AND d.scopes_json = new.approved_scopes_json
        AND d.display_label_path_present = 1
    )
  );
END;

CREATE TRIGGER provider_registration_oauth_retained
BEFORE DELETE ON provider_registrations
WHEN old.oauth_provider_definition_digest IS NOT NULL
BEGIN
  SELECT RAISE(ABORT, 'OAuth Provider Registrations are retained');
END;

CREATE TRIGGER provider_registration_oauth_semantic_lifecycle
BEFORE UPDATE ON provider_registrations
WHEN old.oauth_provider_definition_digest IS NOT NULL AND NOT (
  old.provider IS new.provider AND old.resource_identity IS new.resource_identity
  AND old.registration_mode IS new.registration_mode
  AND old.authorization_metadata_url IS new.authorization_metadata_url
  AND old.authorization_endpoint IS new.authorization_endpoint
  AND old.token_endpoint IS new.token_endpoint AND old.registration_endpoint IS new.registration_endpoint
  AND old.userinfo_endpoint IS new.userinfo_endpoint AND old.revocation_endpoint IS new.revocation_endpoint
  AND old.metadata_digest IS new.metadata_digest AND old.callback_url IS new.callback_url
  AND old.approved_scopes_json IS new.approved_scopes_json
  AND old.client_credential_reference IS new.client_credential_reference
  AND old.dynamic_registration_claim IS new.dynamic_registration_claim
  AND old.dynamic_registration_claimed_at IS new.dynamic_registration_claimed_at
  AND old.source IS new.source
  AND old.oauth_provider_definition_digest IS new.oauth_provider_definition_digest
  AND old.oauth_provider_definition_revision IS new.oauth_provider_definition_revision
  AND ((new.status IS old.status AND new.oauth_authority_revision IS old.oauth_authority_revision)
    OR (old.status = 'active' AND new.status IN ('reauthorization-required', 'revoked')
      AND new.oauth_authority_revision IS old.oauth_authority_revision + 1)
    OR (old.status = 'reauthorization-required' AND new.status = 'revoked'
      AND new.oauth_authority_revision IS old.oauth_authority_revision + 1))
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth Provider Registration semantic authority is immutable');
END;

CREATE TRIGGER provider_registration_oauth_shape_insert
BEFORE INSERT ON provider_registrations
WHEN NOT (
  (new.oauth_provider_definition_digest IS NULL
    AND new.oauth_provider_definition_revision IS NULL
    AND new.oauth_authority_revision IS NULL)
  OR (new.oauth_provider_definition_digest IS NOT NULL
    AND new.oauth_provider_definition_revision IS NOT NULL
    AND new.oauth_authority_revision IS NOT NULL)
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth Provider Registration binding is partial');
END;

CREATE TRIGGER provider_registration_oauth_shape_update
BEFORE UPDATE ON provider_registrations
WHEN NOT (
  (new.oauth_provider_definition_digest IS NULL
    AND new.oauth_provider_definition_revision IS NULL
    AND new.oauth_authority_revision IS NULL)
  OR (new.oauth_provider_definition_digest IS NOT NULL
    AND new.oauth_provider_definition_revision IS NOT NULL
    AND new.oauth_authority_revision IS NOT NULL)
)
BEGIN
  SELECT RAISE(ABORT, 'OAuth Provider Registration binding is partial');
END;

CREATE TRIGGER provider_registration_oauth_terminalizes_material_sources
AFTER UPDATE OF status ON provider_registrations
WHEN old.oauth_provider_definition_digest IS NOT NULL AND old.status = 'active'
  AND new.status IN ('reauthorization-required', 'revoked')
BEGIN
  UPDATE plugin_oauth_registration_material_sources
  SET status = 'retired', updated_at = new.updated_at, retired_at = new.updated_at,
      retirement_reason = 'parent-authority-terminalized'
  WHERE provider_registration_id = new.provider_registration_id AND status = 'active';
END;

CREATE TRIGGER publication_grant_no_delete BEFORE DELETE ON workspace_file_publication_grants
BEGIN SELECT RAISE(ABORT, 'Publication grants are retained under parent policy'); END;

CREATE TRIGGER publication_grant_no_update BEFORE UPDATE ON workspace_file_publication_grants
BEGIN SELECT RAISE(ABORT, 'Publication grant bindings are immutable'); END;

CREATE TRIGGER push_subscriptions_after_account_soft_delete_insert
AFTER INSERT ON owner_preferences
WHEN new.status = 'soft-deleted'
BEGIN
  UPDATE push_subscriptions
  SET status = 'revoked', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER push_subscriptions_after_account_soft_delete_update
AFTER UPDATE OF status ON owner_preferences
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  UPDATE push_subscriptions
  SET status = 'revoked', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER resource_ancestors_link
AFTER INSERT ON resource_edges
BEGIN
  INSERT OR IGNORE INTO resource_ancestors (workspace_id, kind, id, ancestor_kind, ancestor_id)
  SELECT new.workspace_id, below.kind, below.id, above.kind, above.id
  FROM (
    SELECT new.child_kind AS kind, new.child_id AS id
    UNION SELECT kind, id FROM resource_ancestors
      WHERE workspace_id = new.workspace_id AND ancestor_kind = new.child_kind
        AND ancestor_id = new.child_id
  ) below, (
    SELECT new.parent_kind AS kind, new.parent_id AS id
    UNION SELECT ancestor_kind, ancestor_id FROM resource_ancestors
      WHERE workspace_id = new.workspace_id AND kind = new.parent_kind AND id = new.parent_id
  ) above;
END;

CREATE TRIGGER resource_ancestors_unlink
AFTER DELETE ON resource_edges
BEGIN
  DELETE FROM resource_ancestors
  WHERE workspace_id = old.workspace_id
    AND (kind, id) IN (
      SELECT old.child_kind, old.child_id
      UNION SELECT kind, id FROM resource_ancestors
        WHERE workspace_id = old.workspace_id AND ancestor_kind = old.child_kind
          AND ancestor_id = old.child_id
    )
    AND (ancestor_kind, ancestor_id) IN (
      SELECT old.parent_kind, old.parent_id
      UNION SELECT ancestor_kind, ancestor_id FROM resource_ancestors
        WHERE workspace_id = old.workspace_id AND kind = old.parent_kind AND id = old.parent_id
    );

  INSERT OR IGNORE INTO resource_ancestors (workspace_id, kind, id, ancestor_kind, ancestor_id)
  SELECT old.workspace_id, below.kind, below.id, e1.parent_kind, e1.parent_id
  FROM (
    SELECT old.child_kind AS kind, old.child_id AS id
    UNION SELECT kind, id FROM resource_ancestors
      WHERE workspace_id = old.workspace_id AND ancestor_kind = old.child_kind
        AND ancestor_id = old.child_id
  ) below
  JOIN resource_edges e1 ON e1.workspace_id = old.workspace_id
    AND e1.child_kind = below.kind AND e1.child_id = below.id
  UNION
  SELECT old.workspace_id, below.kind, below.id, e2.parent_kind, e2.parent_id
  FROM (
    SELECT old.child_kind AS kind, old.child_id AS id
    UNION SELECT kind, id FROM resource_ancestors
      WHERE workspace_id = old.workspace_id AND ancestor_kind = old.child_kind
        AND ancestor_id = old.child_id
  ) below
  JOIN resource_edges e1 ON e1.workspace_id = old.workspace_id
    AND e1.child_kind = below.kind AND e1.child_id = below.id
  JOIN resource_edges e2 ON e2.workspace_id = old.workspace_id
    AND e2.child_kind = e1.parent_kind AND e2.child_id = e1.parent_id
  UNION
  SELECT old.workspace_id, below.kind, below.id, e3.parent_kind, e3.parent_id
  FROM (
    SELECT old.child_kind AS kind, old.child_id AS id
    UNION SELECT kind, id FROM resource_ancestors
      WHERE workspace_id = old.workspace_id AND ancestor_kind = old.child_kind
        AND ancestor_id = old.child_id
  ) below
  JOIN resource_edges e1 ON e1.workspace_id = old.workspace_id
    AND e1.child_kind = below.kind AND e1.child_id = below.id
  JOIN resource_edges e2 ON e2.workspace_id = old.workspace_id
    AND e2.child_kind = e1.parent_kind AND e2.child_id = e1.parent_id
  JOIN resource_edges e3 ON e3.workspace_id = old.workspace_id
    AND e3.child_kind = e2.parent_kind AND e3.child_id = e2.parent_id;
END;

CREATE TRIGGER resource_edges_dashboard_update
AFTER UPDATE OF current_version, archived_at ON workspace_dashboards
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'dashboard' AND parent_id = new.dashboard_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT d.workspace_id, 'dashboard', d.dashboard_id, '', 'database', db.value
  FROM workspace_dashboards d
  JOIN workspace_dashboard_versions v ON v.dashboard_id = d.dashboard_id AND v.version = d.current_version
  JOIN json_each(COALESCE(json_extract(v.manifest_json, '$.databases'), '[]')) db
  WHERE d.dashboard_id = new.dashboard_id AND d.archived_at IS NULL AND db.type = 'text'
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = d.workspace_id);
END;

CREATE TRIGGER resource_edges_dashboard_version
AFTER INSERT ON workspace_dashboard_versions
WHEN new.version = (SELECT current_version FROM workspace_dashboards WHERE dashboard_id = new.dashboard_id)
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = (SELECT workspace_id FROM workspace_dashboards WHERE dashboard_id = new.dashboard_id) AND parent_kind = 'dashboard' AND parent_id = new.dashboard_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT d.workspace_id, 'dashboard', d.dashboard_id, '', 'database', db.value
  FROM workspace_dashboards d
  JOIN workspace_dashboard_versions v ON v.dashboard_id = d.dashboard_id AND v.version = d.current_version
  JOIN json_each(COALESCE(json_extract(v.manifest_json, '$.databases'), '[]')) db
  WHERE d.dashboard_id = new.dashboard_id AND d.archived_at IS NULL AND db.type = 'text'
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = d.workspace_id);
END;

CREATE TRIGGER resource_edges_database_archive
AFTER UPDATE OF archived_at ON workspace_databases
WHEN new.archived_at IS NOT NULL
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'database' AND parent_id = new.database_id;
END;

CREATE TRIGGER resource_edges_design_revision
AFTER INSERT ON carousel_revisions
WHEN new.revision = (SELECT revision FROM carousels WHERE carousel_id = new.carousel_id)
BEGIN
  DELETE FROM resource_edges WHERE parent_kind = 'design' AND parent_id = new.carousel_id
    AND workspace_id = (SELECT workspace_id FROM carousels WHERE carousel_id = new.carousel_id);
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT c.workspace_id, 'design', c.carousel_id, '', 'file', ref.value
  FROM carousels c
  JOIN carousel_revisions r ON r.carousel_id = c.carousel_id AND r.revision = c.revision,
    json_tree(r.deck_json) ref
  WHERE c.carousel_id = new.carousel_id AND c.deleted_at IS NULL AND c.workspace_id IS NOT NULL
    AND ref.key = 'fileId' AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = c.workspace_id);
END;

CREATE TRIGGER resource_edges_design_revision_rewrite
AFTER UPDATE OF deck_json ON carousel_revisions
WHEN new.revision = (SELECT revision FROM carousels WHERE carousel_id = new.carousel_id)
BEGIN
  DELETE FROM resource_edges WHERE parent_kind = 'design' AND parent_id = new.carousel_id
    AND workspace_id = (SELECT workspace_id FROM carousels WHERE carousel_id = new.carousel_id);
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT c.workspace_id, 'design', c.carousel_id, '', 'file', ref.value
  FROM carousels c
  JOIN carousel_revisions r ON r.carousel_id = c.carousel_id AND r.revision = c.revision,
    json_tree(r.deck_json) ref
  WHERE c.carousel_id = new.carousel_id AND c.deleted_at IS NULL AND c.workspace_id IS NOT NULL
    AND ref.key = 'fileId' AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = c.workspace_id);
END;

CREATE TRIGGER resource_edges_design_update
AFTER UPDATE OF revision, deleted_at ON carousels
WHEN new.workspace_id IS NOT NULL
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'design' AND parent_id = new.carousel_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT c.workspace_id, 'design', c.carousel_id, '', 'file', ref.value
  FROM carousels c
  JOIN carousel_revisions r ON r.carousel_id = c.carousel_id AND r.revision = c.revision,
    json_tree(r.deck_json) ref
  WHERE c.carousel_id = new.carousel_id AND c.deleted_at IS NULL AND c.workspace_id IS NOT NULL
    AND ref.key = 'fileId' AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = c.workspace_id);
END;

CREATE TRIGGER resource_edges_document_insert
AFTER INSERT ON workspace_documents
BEGIN
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT new.workspace_id, 'document', new.document_id, '', 'file', ref.value
  FROM json_tree(new.content_json) ref
  WHERE 1 AND new.status = 'active' AND ref.key = 'fileId' AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = new.workspace_id);
END;

CREATE TRIGGER resource_edges_document_update
AFTER UPDATE OF content_json, status ON workspace_documents
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'document' AND parent_id = new.document_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT new.workspace_id, 'document', new.document_id, '', 'file', ref.value
  FROM json_tree(new.content_json) ref
  WHERE 1 AND new.status = 'active' AND ref.key = 'fileId' AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = new.workspace_id);
END;

CREATE TRIGGER resource_edges_form_insert
AFTER INSERT ON workspace_forms
BEGIN
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT new.workspace_id, 'form', new.form_id, '', 'database', new.database_id
  WHERE 1 AND new.status <> 'archived' AND new.database_id IS NOT NULL
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = new.workspace_id);
END;

CREATE TRIGGER resource_edges_form_update
AFTER UPDATE OF database_id, status ON workspace_forms
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'form' AND parent_id = new.form_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT new.workspace_id, 'form', new.form_id, '', 'database', new.database_id
  WHERE 1 AND new.status <> 'archived' AND new.database_id IS NOT NULL
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = new.workspace_id);
END;

CREATE TRIGGER resource_edges_record_insert
AFTER INSERT ON database_records
WHEN new.archived_at IS NULL
BEGIN
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT w.workspace_id, 'database', w.database_id, new.record_id,
    CASE ref.key WHEN 'documentId' THEN 'document' ELSE 'file' END, ref.value
  FROM workspace_databases w, json_tree(new.record_json) ref
  WHERE 1 AND w.database_id = new.database_id AND w.archived_at IS NULL
    AND ref.key IN ('documentId', 'fileId') AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = w.workspace_id);
END;

CREATE TRIGGER resource_edges_record_update
AFTER UPDATE OF record_json, archived_at ON database_records
BEGIN
  DELETE FROM resource_edges
  WHERE parent_kind = 'database' AND parent_id = new.database_id AND via = new.record_id
    AND workspace_id = (SELECT workspace_id FROM workspace_databases WHERE database_id = new.database_id);
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT w.workspace_id, 'database', w.database_id, new.record_id,
    CASE ref.key WHEN 'documentId' THEN 'document' ELSE 'file' END, ref.value
  FROM workspace_databases w, json_tree(new.record_json) ref
  WHERE new.archived_at IS NULL AND w.database_id = new.database_id AND w.archived_at IS NULL
    AND ref.key IN ('documentId', 'fileId') AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = w.workspace_id);
END;

CREATE TRIGGER resource_edges_site_delete
AFTER UPDATE OF status ON workspace_sites
WHEN new.status <> 'active'
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'site' AND parent_id = new.site_id;
END;

CREATE TRIGGER resource_edges_site_design_insert
AFTER INSERT ON site_designs
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'site' AND parent_id = new.site_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT s.workspace_id, 'site', s.site_id, '',
    CASE ref.key WHEN 'databaseId' THEN 'database' ELSE 'file' END, ref.value
  FROM site_designs s
  JOIN workspace_sites ws ON ws.site_id = s.site_id AND ws.status = 'active'
  JOIN site_design_revisions r ON r.site_id = s.site_id AND r.revision = s.revision,
    json_tree(r.design_json) ref
  WHERE s.site_id = new.site_id AND ref.key IN ('fileId', 'databaseId') AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = s.workspace_id);
END;

CREATE TRIGGER resource_edges_site_design_update
AFTER UPDATE OF revision ON site_designs
BEGIN
  DELETE FROM resource_edges WHERE workspace_id = new.workspace_id AND parent_kind = 'site' AND parent_id = new.site_id;
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT s.workspace_id, 'site', s.site_id, '',
    CASE ref.key WHEN 'databaseId' THEN 'database' ELSE 'file' END, ref.value
  FROM site_designs s
  JOIN workspace_sites ws ON ws.site_id = s.site_id AND ws.status = 'active'
  JOIN site_design_revisions r ON r.site_id = s.site_id AND r.revision = s.revision,
    json_tree(r.design_json) ref
  WHERE s.site_id = new.site_id AND ref.key IN ('fileId', 'databaseId') AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = s.workspace_id);
END;

CREATE TRIGGER resource_edges_site_revision
AFTER INSERT ON site_design_revisions
WHEN new.revision = (SELECT revision FROM site_designs WHERE site_id = new.site_id)
BEGIN
  DELETE FROM resource_edges WHERE parent_kind = 'site' AND parent_id = new.site_id
    AND workspace_id = (SELECT workspace_id FROM site_designs WHERE site_id = new.site_id);
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT s.workspace_id, 'site', s.site_id, '',
    CASE ref.key WHEN 'databaseId' THEN 'database' ELSE 'file' END, ref.value
  FROM site_designs s
  JOIN workspace_sites ws ON ws.site_id = s.site_id AND ws.status = 'active'
  JOIN site_design_revisions r ON r.site_id = s.site_id AND r.revision = s.revision,
    json_tree(r.design_json) ref
  WHERE s.site_id = new.site_id AND ref.key IN ('fileId', 'databaseId') AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = s.workspace_id);
END;

CREATE TRIGGER resource_edges_site_revision_rewrite
AFTER UPDATE OF design_json ON site_design_revisions
WHEN new.revision = (SELECT revision FROM site_designs WHERE site_id = new.site_id)
BEGIN
  DELETE FROM resource_edges WHERE parent_kind = 'site' AND parent_id = new.site_id
    AND workspace_id = (SELECT workspace_id FROM site_designs WHERE site_id = new.site_id);
  INSERT OR IGNORE INTO resource_edges (workspace_id, parent_kind, parent_id, via, child_kind, child_id)
  SELECT s.workspace_id, 'site', s.site_id, '',
    CASE ref.key WHEN 'databaseId' THEN 'database' ELSE 'file' END, ref.value
  FROM site_designs s
  JOIN workspace_sites ws ON ws.site_id = s.site_id AND ws.status = 'active'
  JOIN site_design_revisions r ON r.site_id = s.site_id AND r.revision = s.revision,
    json_tree(r.design_json) ref
  WHERE s.site_id = new.site_id AND ref.key IN ('fileId', 'databaseId') AND ref.type = 'text' AND ref.value <> ''
    AND EXISTS (SELECT 1 FROM team_workspaces t WHERE t.workspace_id = s.workspace_id);
END;

CREATE TRIGGER service_flow_draft_after_insert
AFTER INSERT ON workspace_service_flow_drafts
BEGIN
  INSERT INTO workspace_service_flow_user_event_outbox (workspace_id, user_id, service_id, scope)
  VALUES (new.workspace_id, new.owner_user_id, new.service_id, 'draft');
END;

CREATE TRIGGER service_flow_draft_after_update
AFTER UPDATE ON workspace_service_flow_drafts
WHEN new.revision <> old.revision OR new.archived_at IS NOT old.archived_at
BEGIN
  INSERT INTO workspace_service_flow_user_event_outbox (workspace_id, user_id, service_id, scope)
  VALUES (new.workspace_id, new.owner_user_id, new.service_id, 'draft');
END;

CREATE TRIGGER service_flow_run_after_insert
AFTER INSERT ON workspace_service_flow_runs
BEGIN
  INSERT INTO workspace_service_flow_user_event_outbox
    (workspace_id, user_id, service_id, scope, run_id)
  SELECT new.workspace_id, w.created_by_user_id, new.service_id, 'runs', new.run_id
    FROM workspaces w WHERE w.workspace_id = new.workspace_id;
END;

CREATE TRIGGER service_flow_run_after_update
AFTER UPDATE ON workspace_service_flow_runs
WHEN new.updated_at <> old.updated_at
BEGIN
  INSERT INTO workspace_service_flow_user_event_outbox
    (workspace_id, user_id, service_id, scope, run_id)
  SELECT new.workspace_id, w.created_by_user_id, new.service_id, 'runs', new.run_id
    FROM workspaces w WHERE w.workspace_id = new.workspace_id;
END;

CREATE TRIGGER service_inbox_after_insert
AFTER INSERT ON workspace_service_inbox_items
BEGIN
  INSERT INTO workspace_service_flow_user_event_outbox
    (workspace_id, user_id, service_id, scope, run_id)
  VALUES (new.workspace_id, new.owner_user_id, new.service_id, 'inbox', new.run_id);
END;

CREATE TRIGGER service_inbox_after_update
AFTER UPDATE ON workspace_service_inbox_items
WHEN new.state <> old.state
BEGIN
  INSERT INTO workspace_service_flow_user_event_outbox
    (workspace_id, user_id, service_id, scope, run_id)
  VALUES (new.workspace_id, new.owner_user_id, new.service_id, 'inbox', new.run_id);
END;

CREATE TRIGGER service_trigger_record_after_insert
AFTER INSERT ON database_records
WHEN EXISTS (
  SELECT 1 FROM workspace_service_trigger_subscriptions subscription
   WHERE subscription.target_id = new.database_id AND subscription.kind IN ('database', 'form')
)
BEGIN
  INSERT INTO workspace_service_trigger_outbox
    (database_id, record_id, event, before_json, after_json, created_at)
  VALUES (
    new.database_id,
    new.record_id,
    'added',
    NULL,
    new.record_json,
    CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER)
  );
END;

CREATE TRIGGER service_trigger_record_after_update
AFTER UPDATE ON database_records
WHEN (new.record_json <> old.record_json OR new.archived_at IS NOT old.archived_at)
  AND EXISTS (
    SELECT 1 FROM workspace_service_trigger_subscriptions subscription
     WHERE subscription.target_id = new.database_id AND subscription.kind = 'database'
  )
BEGIN
  INSERT INTO workspace_service_trigger_outbox
    (database_id, record_id, event, before_json, after_json, created_at)
  VALUES (
    new.database_id,
    new.record_id,
    CASE
      WHEN new.archived_at IS NOT NULL AND old.archived_at IS NULL THEN 'deleted'
      ELSE 'changed'
    END,
    old.record_json,
    new.record_json,
    CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER)
  );
END;

CREATE TRIGGER site_authoring_immutable BEFORE UPDATE ON site_authoring_sessions
WHEN new.session_id IS NOT old.session_id OR new.editor_workspace_id IS NOT old.editor_workspace_id
  OR new.editor_agent_id IS NOT old.editor_agent_id OR new.editor_work_id IS NOT old.editor_work_id
  OR new.session_json IS NOT old.session_json OR new.file_count IS NOT old.file_count
  OR new.next_file < old.next_file OR (old.state='ready' AND new.state != 'ready')
BEGIN
  SELECT RAISE(ABORT, 'site authoring selection is immutable');
END;

CREATE TRIGGER site_authoring_retain BEFORE DELETE ON site_authoring_sessions
BEGIN
  SELECT RAISE(ABORT, 'site authoring session is retained');
END;

CREATE TRIGGER site_capture_abandonment_before_delete
BEFORE DELETE ON site_capture_abandonments
BEGIN
  SELECT RAISE(ABORT, 'site capture abandonment is retained');
END;

CREATE TRIGGER site_capture_abandonment_before_insert
BEFORE INSERT ON site_capture_abandonments
BEGIN
  SELECT RAISE(ABORT, 'site capture is referenced') WHERE EXISTS (
    SELECT 1 FROM site_revisions WHERE workspace_id = new.workspace_id AND site_id = new.site_id
      AND json_extract(revision_json, '$.source.captureId') = new.capture_id
  );
  SELECT RAISE(ABORT, 'site operation is committed') WHERE EXISTS (
    SELECT 1 FROM site_operation_receipts WHERE workspace_id = new.workspace_id AND operation_id = new.client_operation_id
  );
  SELECT RAISE(ABORT, 'site capture provenance is unverified') WHERE EXISTS (
    SELECT 1 FROM site_revisions WHERE workspace_id = new.workspace_id AND site_id = new.site_id
      AND (json_extract(revision_json, '$.source.kind') IS NULL
        OR json_extract(revision_json, '$.source.kind') NOT IN ('computer', 'html-artifact')
        OR (json_extract(revision_json, '$.source.kind') = 'computer'
          AND (json_type(revision_json, '$.source.captureId') IS NOT 'text'
            OR length(json_extract(revision_json, '$.source.captureId')) <> 64
            OR json_extract(revision_json, '$.source.captureId') GLOB '*[^0-9a-f]*')))
  );
  SELECT RAISE(ABORT, 'site capture has canonical recovery') WHERE EXISTS (
    SELECT 1 FROM site_capture_canonical_claims claim
    LEFT JOIN portal_canonical_mutation_intents intent ON intent.home_workspace_id = claim.home_workspace_id AND intent.operation_id = claim.operation_id
    WHERE claim.home_workspace_id = new.workspace_id AND claim.site_id = new.site_id AND claim.capture_id = new.capture_id
      AND (intent.status IS NULL OR intent.status <> 'fenced')
  );
END;

CREATE TRIGGER site_capture_abandonment_identity_before_update
BEFORE UPDATE ON site_capture_abandonments
WHEN old.workspace_id <> new.workspace_id OR old.site_id <> new.site_id OR old.capture_id <> new.capture_id
  OR old.client_operation_id <> new.client_operation_id OR old.capture_prefix <> new.capture_prefix OR old.completion_key <> new.completion_key
  OR old.initiated_by_user_id <> new.initiated_by_user_id OR old.created_at <> new.created_at
  OR (old.targets_json IS NOT NULL AND old.targets_json IS NOT new.targets_json)
  OR new.target_cursor < old.target_cursor
  OR NOT (old.state = new.state OR (old.state = 'fenced' AND new.state = 'planned') OR (old.state = 'planned' AND new.state = 'complete'))
BEGIN
  SELECT RAISE(ABORT, 'site capture abandonment is permanent');
END;

CREATE TRIGGER site_capture_claim_before_delete
BEFORE DELETE ON site_capture_canonical_claims
BEGIN
  SELECT RAISE(ABORT, 'site capture claim is retained');
END;

CREATE TRIGGER site_capture_claim_before_insert
BEFORE INSERT ON site_capture_canonical_claims
WHEN EXISTS (SELECT 1 FROM site_capture_abandonments WHERE workspace_id = new.home_workspace_id AND site_id = new.site_id AND capture_id = new.capture_id)
BEGIN
  SELECT RAISE(ABORT, 'site capture is abandoned');
END;

CREATE TRIGGER site_capture_claim_identity_before_update
BEFORE UPDATE ON site_capture_canonical_claims
BEGIN
  SELECT RAISE(ABORT, 'site capture claim is immutable');
END;

CREATE TRIGGER site_capture_private_receipt_before_insert
BEFORE INSERT ON site_operation_receipts
WHEN EXISTS (SELECT 1 FROM site_capture_abandonments WHERE workspace_id=new.workspace_id AND site_id=new.site_id AND client_operation_id=new.operation_id)
BEGIN
  SELECT RAISE(ABORT, 'site capture is abandoned');
END;

CREATE TRIGGER site_capture_revision_before_insert
BEFORE INSERT ON site_revisions
WHEN EXISTS (SELECT 1 FROM site_capture_abandonments abandonment WHERE abandonment.workspace_id = new.workspace_id
  AND abandonment.site_id = new.site_id AND abandonment.capture_id = json_extract(new.revision_json, '$.source.captureId'))
BEGIN
  SELECT RAISE(ABORT, 'site capture is abandoned');
END;

CREATE TRIGGER site_data_refresh_database_after_update
AFTER UPDATE ON workspace_databases
WHEN new.version <> old.version OR new.archived_at IS NOT old.archived_at
BEGIN
  INSERT INTO site_data_refreshes
    (site_id, workspace_id, first_change_at, last_change_at, due_at)
  SELECT source.site_id, site.workspace_id,
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER) + 180000
    FROM site_data_sources source
    JOIN workspace_sites site ON site.site_id = source.site_id
   WHERE source.source_kind = 'database' AND source.source_id = new.database_id
     AND site.status = 'active'
  ON CONFLICT (site_id) DO UPDATE SET
    last_change_at = excluded.last_change_at,
    due_at = MIN(excluded.last_change_at + 180000, site_data_refreshes.first_change_at + 900000);
END;

CREATE TRIGGER site_data_refresh_document_after_update
AFTER UPDATE ON workspace_documents
WHEN new.version <> old.version OR new.status <> old.status
BEGIN
  INSERT INTO site_data_refreshes
    (site_id, workspace_id, first_change_at, last_change_at, due_at)
  SELECT source.site_id, site.workspace_id,
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER) + 180000
    FROM site_data_sources source
    JOIN workspace_sites site ON site.site_id = source.site_id
   WHERE source.source_kind = 'document' AND source.source_id = new.document_id
     AND site.status = 'active'
  ON CONFLICT (site_id) DO UPDATE SET
    last_change_at = excluded.last_change_at,
    due_at = MIN(excluded.last_change_at + 180000, site_data_refreshes.first_change_at + 900000);
END;

CREATE TRIGGER site_data_refresh_record_after_insert
AFTER INSERT ON database_records
BEGIN
  INSERT INTO site_data_refreshes
    (site_id, workspace_id, first_change_at, last_change_at, due_at)
  SELECT source.site_id, site.workspace_id,
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER) + 180000
    FROM site_data_sources source
    JOIN workspace_sites site ON site.site_id = source.site_id
   WHERE source.source_kind = 'database' AND source.source_id = new.database_id
     AND site.status = 'active'
  ON CONFLICT (site_id) DO UPDATE SET
    last_change_at = excluded.last_change_at,
    due_at = MIN(excluded.last_change_at + 180000, site_data_refreshes.first_change_at + 900000);
END;

CREATE TRIGGER site_data_refresh_record_after_update
AFTER UPDATE ON database_records
WHEN new.record_json <> old.record_json OR new.archived_at IS NOT old.archived_at
BEGIN
  INSERT INTO site_data_refreshes
    (site_id, workspace_id, first_change_at, last_change_at, due_at)
  SELECT source.site_id, site.workspace_id,
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER),
         CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER) + 180000
    FROM site_data_sources source
    JOIN workspace_sites site ON site.site_id = source.site_id
   WHERE source.source_kind = 'database' AND source.source_id = new.database_id
     AND site.status = 'active'
  ON CONFLICT (site_id) DO UPDATE SET
    last_change_at = excluded.last_change_at,
    due_at = MIN(excluded.last_change_at + 180000, site_data_refreshes.first_change_at + 900000);
END;

CREATE TRIGGER site_storage_abandoned_after_update
AFTER UPDATE OF abandoned_at ON site_storage_objects
WHEN old.abandoned_at IS NULL AND new.abandoned_at IS NOT NULL AND old.released_at IS NULL
BEGIN
  UPDATE workspace_file_usage SET
    accepted_bytes = accepted_bytes - CASE WHEN old.status = 'retained' THEN old.byte_size ELSE 0 END,
    reserved_bytes = reserved_bytes - CASE WHEN old.status = 'reserved' THEN old.byte_size ELSE 0 END,
    updated_at = new.updated_at
  WHERE workspace_id = old.workspace_id;
END;

CREATE TRIGGER site_storage_abandoned_before_insert
BEFORE INSERT ON site_storage_objects
WHEN EXISTS (SELECT 1 FROM site_capture_abandonments abandonment WHERE abandonment.workspace_id = new.workspace_id AND abandonment.site_id = new.site_id
  AND ((new.bucket_kind = 'capture' AND new.object_key >= abandonment.capture_prefix || '/' AND new.object_key < abandonment.capture_prefix || '0')
    OR (new.bucket_kind = 'delivery' AND new.object_key = abandonment.completion_key)))
BEGIN
  SELECT RAISE(ABORT, 'site capture is abandoned');
END;

CREATE TRIGGER site_storage_abandoned_before_update
BEFORE UPDATE ON site_storage_objects
WHEN (old.abandoned_at IS NOT NULL AND (new.abandoned_at IS NOT old.abandoned_at OR new.status <> old.status))
  OR (old.abandoned_at IS NULL AND new.abandoned_at IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM site_capture_abandonments abandonment WHERE abandonment.workspace_id = old.workspace_id AND abandonment.site_id = old.site_id
      AND abandonment.state IN ('planned', 'complete')
      AND ((old.bucket_kind = 'capture' AND old.object_key >= abandonment.capture_prefix || '/' AND old.object_key < abandonment.capture_prefix || '0')
        OR (old.bucket_kind = 'delivery' AND old.object_key = abandonment.completion_key))
  ))
BEGIN
  SELECT RAISE(ABORT, 'site storage abandonment requires a permanent operation fence');
END;

CREATE TRIGGER site_storage_admit_before_insert
BEFORE INSERT ON site_storage_objects
WHEN NOT EXISTS (SELECT 1 FROM site_storage_objects WHERE bucket_kind = new.bucket_kind AND object_key = new.object_key)
BEGIN
  SELECT RAISE(ABORT, 'site storage requires an active workspace')
  WHERE NOT EXISTS (SELECT 1 FROM workspaces WHERE workspace_id = new.workspace_id AND status = 'active');
  SELECT RAISE(ABORT, 'site storage quota exceeded')
  WHERE NOT EXISTS (
    SELECT 1 FROM workspace_file_usage WHERE workspace_id = new.workspace_id
      AND new.byte_size <= limit_bytes - accepted_bytes - reserved_bytes
  );
END;

CREATE TRIGGER site_storage_deleted_site_before_insert
BEFORE INSERT ON site_storage_objects
WHEN EXISTS (SELECT 1 FROM workspace_sites WHERE site_id = new.site_id AND status = 'deleted')
BEGIN
  SELECT RAISE(ABORT, 'site is deleted');
END;

CREATE TRIGGER site_storage_identity_before_update
BEFORE UPDATE ON site_storage_objects
WHEN old.bucket_kind <> new.bucket_kind OR old.object_key <> new.object_key
  OR old.workspace_id <> new.workspace_id OR old.site_id <> new.site_id
  OR old.byte_size <> new.byte_size OR old.content_sha256 <> new.content_sha256
  OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'site storage identity is immutable');
END;

CREATE TRIGGER site_storage_no_delete
BEFORE DELETE ON site_storage_objects
BEGIN
  SELECT RAISE(ABORT, 'site storage requires explicit reference-checked abandonment');
END;

CREATE TRIGGER site_storage_release_after_update
AFTER UPDATE OF released_at ON site_storage_objects
WHEN old.released_at IS NULL AND new.released_at IS NOT NULL AND old.abandoned_at IS NULL
BEGIN
  UPDATE workspace_file_usage SET
    accepted_bytes = MAX(0, accepted_bytes - CASE WHEN old.status = 'retained' THEN old.byte_size ELSE 0 END),
    reserved_bytes = MAX(0, reserved_bytes - CASE WHEN old.status = 'reserved' THEN old.byte_size ELSE 0 END),
    updated_at = new.updated_at
  WHERE workspace_id = old.workspace_id;
END;

CREATE TRIGGER site_storage_released_before_update
BEFORE UPDATE OF status ON site_storage_objects
WHEN old.released_at IS NOT NULL AND new.status <> old.status
BEGIN
  SELECT RAISE(ABORT, 'site storage was released with its deleted site');
END;

CREATE TRIGGER site_storage_reserve_after_insert
AFTER INSERT ON site_storage_objects
BEGIN
  UPDATE workspace_file_usage SET reserved_bytes = reserved_bytes + new.byte_size, updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER site_storage_retain_after_update
AFTER UPDATE OF status ON site_storage_objects
WHEN old.status = 'reserved' AND new.status = 'retained'
BEGIN
  UPDATE workspace_file_usage
  SET accepted_bytes = accepted_bytes + new.byte_size, reserved_bytes = reserved_bytes - new.byte_size, updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER site_storage_state_before_update
BEFORE UPDATE OF status ON site_storage_objects
WHEN old.status <> new.status AND NOT (old.status = 'reserved' AND new.status = 'retained')
BEGIN
  SELECT RAISE(ABORT, 'invalid site storage transition');
END;

CREATE TRIGGER success_billing_no_historical_operation BEFORE INSERT ON success_billing_operations
WHEN EXISTS (SELECT 1 FROM paid_work_operations WHERE operation_id=NEW.operation_id)
BEGIN SELECT RAISE(ABORT, 'success_billing_historical_operation_conflict'); END;

CREATE TRIGGER team_workspace_members_authority_insert
AFTER INSERT ON team_workspace_members
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER team_workspace_members_authority_update
AFTER UPDATE ON team_workspace_members
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER team_workspaces_slug_claim_insert
AFTER INSERT ON team_workspaces
WHEN new.slug IS NOT NULL
BEGIN
  DELETE FROM workspace_former_slugs WHERE slug = new.slug;
END;

CREATE TRIGGER team_workspaces_slug_claim_update
AFTER UPDATE OF slug ON team_workspaces
WHEN new.slug IS NOT NULL
BEGIN
  DELETE FROM workspace_former_slugs WHERE slug = new.slug;
END;

CREATE TRIGGER team_workspaces_slug_insert
BEFORE INSERT ON team_workspaces
WHEN new.slug IS NOT NULL AND EXISTS (SELECT 1 FROM user_profiles WHERE username = new.slug)
BEGIN
  SELECT RAISE(ABORT, 'workspace slug is taken');
END;

CREATE TRIGGER team_workspaces_slug_retire
AFTER UPDATE OF slug ON team_workspaces
WHEN old.slug IS NOT NULL AND old.slug IS NOT new.slug
BEGIN
  INSERT INTO workspace_former_slugs (slug, workspace_id, retired_at)
  VALUES (old.slug, old.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000)
  ON CONFLICT (slug) DO UPDATE SET
    workspace_id = excluded.workspace_id, retired_at = excluded.retired_at;
END;

CREATE TRIGGER team_workspaces_slug_update
BEFORE UPDATE OF slug ON team_workspaces
WHEN new.slug IS NOT NULL AND EXISTS (SELECT 1 FROM user_profiles WHERE username = new.slug)
BEGIN
  SELECT RAISE(ABORT, 'workspace slug is taken');
END;

CREATE TRIGGER user_event_account_preferences_after_insert
AFTER INSERT ON owner_preferences
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'account-preferences');
END;

CREATE TRIGGER user_event_account_preferences_after_update
AFTER UPDATE ON owner_preferences
WHEN new.timezone <> old.timezone
  OR new.automatic_time_zone <> old.automatic_time_zone
  OR new.language <> old.language
  OR new.reply_language <> old.reply_language
  OR new.status <> old.status
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'account-preferences');
END;

CREATE TRIGGER user_event_agent_profile_after_insert
AFTER INSERT ON agent_profiles
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'agent-profiles');
END;

CREATE TRIGGER user_event_agent_profile_after_update
AFTER UPDATE ON agent_profiles
WHEN new.version <> old.version
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'agent-profiles');
END;

CREATE TRIGGER user_event_calendar_event_after_insert AFTER INSERT ON calendar_events
BEGIN
  INSERT INTO calendar_event_user_event_outbox(workspace_id, user_id) VALUES (new.owner_id, new.owner_id);
END;

CREATE TRIGGER user_event_calendar_event_after_update AFTER UPDATE ON calendar_events WHEN new.version <> old.version
BEGIN
  INSERT INTO calendar_event_user_event_outbox(workspace_id, user_id) VALUES (new.owner_id, new.owner_id);
END;

CREATE TRIGGER user_event_calendar_integration_after_delete
AFTER DELETE ON calendar_integrations
BEGIN
  INSERT INTO calendar_event_user_event_outbox (workspace_id, user_id)
  VALUES (old.owner_id, old.owner_id);
END;

CREATE TRIGGER user_event_calendar_integration_after_insert
AFTER INSERT ON calendar_integrations
BEGIN
  INSERT INTO calendar_event_user_event_outbox (workspace_id, user_id)
  VALUES (new.owner_id, new.owner_id);
END;

CREATE TRIGGER user_event_calendar_integration_after_update
AFTER UPDATE ON calendar_integrations
WHEN new.status <> old.status
  OR new.synced_at IS NOT old.synced_at
  OR new.default_for_new_events <> old.default_for_new_events
BEGIN
  INSERT INTO calendar_event_user_event_outbox (workspace_id, user_id)
  VALUES (new.owner_id, new.owner_id);
END;

CREATE TRIGGER user_event_dashboard_after_insert
AFTER INSERT ON workspace_dashboards
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'dashboard', new.dashboard_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_dashboard_after_update
AFTER UPDATE ON workspace_dashboards
WHEN new.current_version <> old.current_version OR new.archived_at IS NOT old.archived_at
  OR new.title <> old.title
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'dashboard', new.dashboard_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_database_after_insert
AFTER INSERT ON workspace_databases
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'database', new.database_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_database_after_update
AFTER UPDATE ON workspace_databases
WHEN new.version <> old.version OR new.archived_at IS NOT old.archived_at
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'database', new.database_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_database_record_after_insert
AFTER INSERT ON database_records
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT database.workspace_id, membership.user_id, 'database', new.database_id
    FROM workspace_databases database
    JOIN workspace_memberships membership
      ON membership.workspace_id = database.workspace_id AND membership.status = 'active'
   WHERE database.database_id = new.database_id;
END;

CREATE TRIGGER user_event_database_record_after_update
AFTER UPDATE ON database_records
WHEN new.record_json <> old.record_json OR new.archived_at IS NOT old.archived_at
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT database.workspace_id, membership.user_id, 'database', new.database_id
    FROM workspace_databases database
    JOIN workspace_memberships membership
      ON membership.workspace_id = database.workspace_id AND membership.status = 'active'
   WHERE database.database_id = new.database_id;
END;

CREATE TRIGGER user_event_design_after_insert
AFTER INSERT ON carousels
WHEN new.workspace_id IS NOT NULL
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  VALUES (new.workspace_id, new.owner_id, 'design', new.carousel_id);
END;

CREATE TRIGGER user_event_design_after_update
AFTER UPDATE ON carousels
WHEN new.workspace_id IS NOT NULL
  AND (new.revision <> old.revision OR new.updated_at <> old.updated_at
       OR new.deleted_at IS NOT old.deleted_at)
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  VALUES (new.workspace_id, new.owner_id, 'design', new.carousel_id);
END;

CREATE TRIGGER user_event_document_after_insert
AFTER INSERT ON workspace_documents
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'document', new.document_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_document_after_update
AFTER UPDATE ON workspace_documents
WHEN new.version <> old.version OR new.status <> old.status
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'document', new.document_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_form_after_insert
AFTER INSERT ON workspace_forms
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'form', new.form_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_form_after_update
AFTER UPDATE ON workspace_forms
WHEN new.version <> old.version OR new.status <> old.status
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'form', new.form_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_memory_after_insert
AFTER INSERT ON memory_records
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'memories');
END;

CREATE TRIGGER user_event_memory_after_update
AFTER UPDATE ON memory_records
WHEN new.version <> old.version
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'memories');
END;

CREATE TRIGGER user_event_memory_node_after_insert
AFTER INSERT ON memory_nodes
WHEN new.origin != 'import'
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'memories');
END;

CREATE TRIGGER user_event_memory_node_after_update
AFTER UPDATE ON memory_nodes
WHEN new.version <> old.version OR coalesce(new.valid_to, 0) <> coalesce(old.valid_to, 0)
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'memories');
END;

CREATE TRIGGER user_event_memory_proposal_after_insert
AFTER INSERT ON memory_mutation_proposals
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'memories');
END;

CREATE TRIGGER user_event_memory_proposal_after_resolution
AFTER UPDATE OF status ON memory_mutation_proposals
WHEN new.status <> old.status
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.owner_id, new.owner_id, 'memories');
END;

CREATE TRIGGER user_event_site_after_insert
AFTER INSERT ON workspace_sites
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'site', new.site_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_site_after_update
AFTER UPDATE ON workspace_sites
WHEN new.version <> old.version
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'site', new.site_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_tracker_after_insert
AFTER INSERT ON database_trackers
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'tracker', new.tracker_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_tracker_after_update
AFTER UPDATE ON database_trackers
WHEN new.revision <> old.revision OR new.archived_at IS NOT old.archived_at
BEGIN
  INSERT INTO workspace_resource_user_event_outbox
    (workspace_id, user_id, resource_kind, resource_id)
  SELECT new.workspace_id, membership.user_id, 'tracker', new.tracker_id
    FROM workspace_memberships membership
   WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_workspace_file_after_insert
AFTER INSERT ON workspace_files
BEGIN
  INSERT INTO workspace_file_user_event_outbox (workspace_id, user_id, conversation_id)
  SELECT new.workspace_id, membership.user_id, NULL
  FROM workspace_memberships membership
  WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_workspace_file_after_update
AFTER UPDATE ON workspace_files
WHEN new.status <> old.status
  OR new.updated_at <> old.updated_at
BEGIN
  INSERT INTO workspace_file_user_event_outbox (workspace_id, user_id, conversation_id)
  SELECT new.workspace_id, membership.user_id, NULL
  FROM workspace_memberships membership
  WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_workspace_file_grant_after_insert
AFTER INSERT ON workspace_file_grants
WHEN new.scope_kind = 'conversation'
BEGIN
  INSERT INTO workspace_file_user_event_outbox (workspace_id, user_id, conversation_id)
  SELECT new.workspace_id, membership.user_id, new.conversation_id
  FROM workspace_memberships membership
  WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_workspace_file_grant_after_update
AFTER UPDATE ON workspace_file_grants
WHEN new.scope_kind = 'conversation'
  AND (new.status <> old.status OR new.version <> old.version)
BEGIN
  INSERT INTO workspace_file_user_event_outbox (workspace_id, user_id, conversation_id)
  SELECT new.workspace_id, membership.user_id, new.conversation_id
  FROM workspace_memberships membership
  WHERE membership.workspace_id = new.workspace_id AND membership.status = 'active';
END;

CREATE TRIGGER user_event_workspace_membership_after_insert
AFTER INSERT ON workspace_memberships
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.workspace_id, new.user_id, 'workspace-membership');
END;

CREATE TRIGGER user_event_workspace_membership_after_update
AFTER UPDATE ON workspace_memberships
WHEN new.version <> old.version
BEGIN
  INSERT INTO application_user_event_outbox (workspace_id, user_id, payload_kind)
  VALUES (new.workspace_id, new.user_id, 'workspace-membership');
END;

CREATE TRIGGER user_personal_workspace_after_insert
AFTER INSERT ON "user"
BEGIN
  INSERT INTO workspaces
    (workspace_id, kind, status, created_by_user_id, created_at, updated_at)
  VALUES
    (
      new.id,
      'personal',
      'active',
      new.id,
      CASE
        WHEN typeof(new."createdAt") IN ('integer', 'real') THEN CAST(new."createdAt" AS INTEGER)
        ELSE CAST(strftime('%s', new."createdAt") AS INTEGER) * 1000
          + CAST(substr(strftime('%f', new."createdAt"), 4, 3) AS INTEGER)
      END,
      CASE
        WHEN typeof(new."updatedAt") IN ('integer', 'real') THEN CAST(new."updatedAt" AS INTEGER)
        ELSE CAST(strftime('%s', new."updatedAt") AS INTEGER) * 1000
          + CAST(substr(strftime('%f', new."updatedAt"), 4, 3) AS INTEGER)
      END
    );

  INSERT INTO workspace_memberships
    (workspace_id, user_id, role, status, version, joined_at, updated_at)
  VALUES
    (
      new.id,
      new.id,
      'owner',
      'active',
      1,
      CASE
        WHEN typeof(new."createdAt") IN ('integer', 'real') THEN CAST(new."createdAt" AS INTEGER)
        ELSE CAST(strftime('%s', new."createdAt") AS INTEGER) * 1000
          + CAST(substr(strftime('%f', new."createdAt"), 4, 3) AS INTEGER)
      END,
      CASE
        WHEN typeof(new."updatedAt") IN ('integer', 'real') THEN CAST(new."updatedAt" AS INTEGER)
        ELSE CAST(strftime('%s', new."updatedAt") AS INTEGER) * 1000
          + CAST(substr(strftime('%f', new."updatedAt"), 4, 3) AS INTEGER)
      END
    );
END;

CREATE TRIGGER user_profiles_username_claim_insert
AFTER INSERT ON user_profiles
BEGIN
  DELETE FROM workspace_former_slugs WHERE slug = new.username;
END;

CREATE TRIGGER user_profiles_username_claim_update
AFTER UPDATE OF username ON user_profiles
BEGIN
  DELETE FROM workspace_former_slugs WHERE slug = new.username;
END;

CREATE TRIGGER user_profiles_username_namespace_insert
BEFORE INSERT ON user_profiles
WHEN EXISTS (
  SELECT 1 FROM marketplace_authors
  WHERE handle = new.username AND owner_user_id <> new.user_id
) OR EXISTS (
  SELECT 1 FROM marketplace_skill_definitions
  WHERE publisher_namespace = new.username AND trust_class = 'supernala-curated'
)
BEGIN
  SELECT RAISE(ABORT, 'username is taken');
END;

CREATE TRIGGER user_profiles_username_namespace_update
BEFORE UPDATE OF username ON user_profiles
WHEN EXISTS (
  SELECT 1 FROM marketplace_authors
  WHERE handle = new.username AND owner_user_id <> new.user_id
) OR EXISTS (
  SELECT 1 FROM marketplace_skill_definitions
  WHERE publisher_namespace = new.username AND trust_class = 'supernala-curated'
)
BEGIN
  SELECT RAISE(ABORT, 'username is taken');
END;

CREATE TRIGGER user_profiles_username_retire
AFTER UPDATE OF username ON user_profiles
WHEN old.username IS NOT new.username
BEGIN
  INSERT INTO workspace_former_slugs (slug, workspace_id, retired_at)
  VALUES (old.username, old.user_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000)
  ON CONFLICT (slug) DO UPDATE SET
    workspace_id = excluded.workspace_id, retired_at = excluded.retired_at;
END;

CREATE TRIGGER user_profiles_username_workspace_slug_insert
BEFORE INSERT ON user_profiles
WHEN EXISTS (SELECT 1 FROM team_workspaces WHERE slug = new.username)
BEGIN
  SELECT RAISE(ABORT, 'username is taken');
END;

CREATE TRIGGER user_profiles_username_workspace_slug_update
BEFORE UPDATE OF username ON user_profiles
WHEN EXISTS (SELECT 1 FROM team_workspaces WHERE slug = new.username)
BEGIN
  SELECT RAISE(ABORT, 'username is taken');
END;

CREATE TRIGGER watch_profile_drop_on_disconnect
AFTER UPDATE OF status ON plugin_connections
WHEN new.status = 'disconnected' AND old.status <> 'disconnected'
BEGIN
  DELETE FROM watch_profile_queue WHERE connection_id = new.connection_id;
END;

CREATE TRIGGER watch_profile_on_connection_ready_insert
AFTER INSERT ON plugin_connections
WHEN new.status = 'ready'
BEGIN
  INSERT INTO watch_profile_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  SELECT new.connection_id, a.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM workspace_plugin_activations a WHERE a.activation_id = new.activation_id
  ON CONFLICT (connection_id) DO UPDATE SET attempts = 0, next_attempt_at = excluded.next_attempt_at;
END;

CREATE TRIGGER watch_profile_on_connection_ready_update
AFTER UPDATE OF status ON plugin_connections
WHEN new.status = 'ready' AND old.status <> 'ready'
BEGIN
  INSERT INTO watch_profile_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  SELECT new.connection_id, a.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM workspace_plugin_activations a WHERE a.activation_id = new.activation_id
  ON CONFLICT (connection_id) DO UPDATE SET attempts = 0, next_attempt_at = excluded.next_attempt_at;
END;

CREATE TRIGGER watch_profile_on_declaration_published
AFTER INSERT ON plugin_behavior_declarations
BEGIN
  INSERT INTO watch_profile_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  SELECT c.connection_id, a.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM plugin_connections c
  JOIN workspace_plugin_activations a ON a.activation_id = c.activation_id
  JOIN plugin_installations i ON i.installation_id = a.installation_id
  JOIN plugin_versions v ON v.plugin_version_id = i.plugin_version_id
  WHERE v.plugin_definition_id = new.plugin_definition_id
    AND c.status = 'ready' AND a.status = 'active' AND i.status = 'active'
  ON CONFLICT (connection_id) DO UPDATE SET attempts = 0, next_attempt_at = excluded.next_attempt_at;
END;

CREATE TRIGGER watch_profile_on_poll_reactivated
AFTER UPDATE OF status ON plugin_behavior_source_registrations
WHEN new.kind = 'poll' AND new.status = 'active' AND old.status <> 'active'
BEGIN
  INSERT INTO watch_profile_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  VALUES (new.connection_id, new.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000)
  ON CONFLICT (connection_id) DO UPDATE SET attempts = 0, next_attempt_at = excluded.next_attempt_at;
END;

CREATE TRIGGER watch_profile_on_poll_registered
AFTER INSERT ON plugin_behavior_source_registrations
WHEN new.kind = 'poll' AND new.status = 'active'
BEGIN
  INSERT INTO watch_profile_queue (connection_id, workspace_id, queued_at, attempts, next_attempt_at)
  VALUES (new.connection_id, new.workspace_id, CAST(strftime('%s', 'now') AS INTEGER) * 1000, 0,
    CAST(strftime('%s', 'now') AS INTEGER) * 1000)
  ON CONFLICT (connection_id) DO UPDATE SET attempts = 0, next_attempt_at = excluded.next_attempt_at;
END;

CREATE TRIGGER work_memory_search_insert AFTER INSERT ON work_memory_search_records
WHEN new.status = 'active' BEGIN
  INSERT INTO work_memory_fts(memory_id, owner_id, workspace_id, agent_id, content)
    VALUES(new.memory_id, new.owner_id, new.workspace_id, new.agent_id, new.content);
END;

CREATE TRIGGER work_memory_search_update AFTER UPDATE OF content, status, revision ON work_memory_search_records BEGIN
  DELETE FROM work_memory_fts WHERE memory_id = old.memory_id;
  INSERT INTO work_memory_fts(memory_id, owner_id, workspace_id, agent_id, content)
    SELECT new.memory_id, new.owner_id, new.workspace_id, new.agent_id, new.content WHERE new.status = 'active';
END;

CREATE TRIGGER workspace_agent_profiles_fts_profile_delete
AFTER DELETE ON agent_profiles
BEGIN
  DELETE FROM workspace_agent_profiles_fts WHERE agent_id = old.agent_id;
END;

CREATE TRIGGER workspace_agent_profiles_fts_profile_insert
AFTER INSERT ON agent_profiles
WHEN new.status = 'active'
BEGIN
  DELETE FROM workspace_agent_profiles_fts WHERE agent_id = new.agent_id;
  INSERT INTO workspace_agent_profiles_fts
    (agent_id, workspace_id, name, label, description)
  SELECT new.agent_id, workspace_agent.workspace_id, new.name,
    COALESCE(new.label, ''), new.description
  FROM workspace_agents workspace_agent
  WHERE workspace_agent.agent_id = new.agent_id;
END;

CREATE TRIGGER workspace_agent_profiles_fts_profile_update
AFTER UPDATE ON agent_profiles
BEGIN
  DELETE FROM workspace_agent_profiles_fts WHERE agent_id = old.agent_id;
  INSERT INTO workspace_agent_profiles_fts
    (agent_id, workspace_id, name, label, description)
  SELECT new.agent_id, workspace_agent.workspace_id, new.name,
    COALESCE(new.label, ''), new.description
  FROM workspace_agents workspace_agent
  WHERE workspace_agent.agent_id = new.agent_id AND new.status = 'active';
END;

CREATE TRIGGER workspace_agent_profiles_fts_workspace_delete
AFTER DELETE ON workspace_agents
BEGIN
  DELETE FROM workspace_agent_profiles_fts WHERE agent_id = old.agent_id;
END;

CREATE TRIGGER workspace_agent_profiles_fts_workspace_insert
AFTER INSERT ON workspace_agents
BEGIN
  DELETE FROM workspace_agent_profiles_fts WHERE agent_id = new.agent_id;
  INSERT INTO workspace_agent_profiles_fts
    (agent_id, workspace_id, name, label, description)
  SELECT profile.agent_id, new.workspace_id, profile.name,
    COALESCE(profile.label, ''), profile.description
  FROM agent_profiles profile
  WHERE profile.agent_id = new.agent_id AND profile.status = 'active';
END;

CREATE TRIGGER workspace_agents_authority_delete
AFTER DELETE ON workspace_agents
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_agents_authority_insert
AFTER INSERT ON workspace_agents
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_agents_authority_update
AFTER UPDATE ON workspace_agents
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_billing_account_after_workspace_insert
AFTER INSERT ON workspaces
BEGIN
  INSERT INTO workspace_billing_accounts
    (workspace_id, external_customer_id, updated_at)
  VALUES
    (new.workspace_id, 'workspace:' || new.workspace_id, new.created_at);
END;

CREATE TRIGGER workspace_billing_account_storage_limit_after_update
AFTER UPDATE OF plan, plan_status ON workspace_billing_accounts
BEGIN
  UPDATE workspace_file_usage
  SET limit_bytes = CASE
        WHEN new.plan_status <> 'active' THEN 2000000000
        WHEN new.plan IN ('plus', 'team') THEN 20000000000
        WHEN new.plan = 'standard' THEN 10000000000
        ELSE 2000000000
      END,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_billing_customer_provisioning_before_delete
BEFORE DELETE ON workspace_billing_customer_provisioning
BEGIN
  SELECT RAISE(ABORT, 'Workspace billing Customer provisioning receipt is retained');
END;

CREATE TRIGGER workspace_billing_customer_provisioning_immutable_request_before_update
BEFORE UPDATE ON workspace_billing_customer_provisioning
WHEN old.workspace_id <> new.workspace_id
  OR old.operation_id <> new.operation_id
  OR old.external_customer_id <> new.external_customer_id
  OR old.contact_email <> new.contact_email
  OR old.contact_name <> new.contact_name
  OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'Workspace billing Customer provisioning request is immutable');
END;

CREATE TRIGGER workspace_computer_dispatch_reservations_no_delete
BEFORE DELETE ON workspace_computer_dispatch_reservations
BEGIN
  SELECT RAISE(ABORT, 'workspace computer dispatch reservations are retained in v0');
END;

CREATE TRIGGER workspace_computer_file_grants_no_delete
BEFORE DELETE ON workspace_computer_file_grants
BEGIN
  SELECT RAISE(ABORT, 'Workspace Computer file grants are retained in v0');
END;

CREATE TRIGGER workspace_computer_financial_stop_receipt_before_delete
BEFORE DELETE ON workspace_computer_financial_stop_receipts
BEGIN
  SELECT RAISE(ABORT, 'Workspace Computer financial stop receipt is retained');
END;

CREATE TRIGGER workspace_computer_financial_stop_receipt_identity_before_update
BEFORE UPDATE ON workspace_computer_financial_stop_receipts
WHEN old.operation_id <> new.operation_id
  OR old.workspace_id <> new.workspace_id
  OR old.runtime_session_id <> new.runtime_session_id
  OR old.runtime_generation <> new.runtime_generation
  OR old.stop_intent_id <> new.stop_intent_id
  OR old.stop_context_json <> new.stop_context_json
  OR (old.interval_stopped_at IS NOT NULL
    AND old.interval_stopped_at IS NOT new.interval_stopped_at)
  OR (old.provenance IS NOT NULL AND old.provenance IS NOT new.provenance)
  OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'Workspace Computer financial stop receipt identity cannot change');
END;

CREATE TRIGGER workspace_computer_fresh_output_fence_artifact_commit
BEFORE UPDATE OF status ON artifact_references
WHEN new.status = 'committed' AND old.status <> 'committed'
  AND EXISTS (
    SELECT 1 FROM workspace_computer_fresh_output_fences fence
    JOIN workspace_computer_output_exports export
      ON export.workspace_id = new.workspace_id AND export.file_id = new.file_id
    JOIN workspace_files file
      ON file.workspace_id = new.workspace_id AND file.file_id = new.file_id
    WHERE fence.workspace_id = new.workspace_id
      AND substr(file.upload_operation_id, 1,
        length('workspace-computer-output:fresh:' || fence.operation_id || ':')) <>
        'workspace-computer-output:fresh:' || fence.operation_id || ':'
  )
BEGIN
  SELECT RAISE(ABORT, 'legacy computer output is fenced');
END;

CREATE TRIGGER workspace_computer_fresh_output_fence_export_accept
BEFORE UPDATE OF status ON workspace_computer_output_exports
WHEN new.status IN ('accepted', 'attached') AND new.status <> old.status
  AND EXISTS (
    SELECT 1 FROM workspace_computer_fresh_output_fences fence
    WHERE fence.workspace_id = new.workspace_id
      AND NOT EXISTS (
        SELECT 1 FROM workspace_files file
        WHERE file.workspace_id = new.workspace_id AND file.file_id = new.file_id
          AND file.upload_operation_id =
            'workspace-computer-output:fresh:' || fence.operation_id || ':' || new.job_id || ':' || new.output_index
      )
  )
BEGIN
  SELECT RAISE(ABORT, 'legacy computer output is fenced');
END;

CREATE TRIGGER workspace_computer_fresh_output_fence_file_accept
BEFORE UPDATE OF status ON workspace_files
WHEN new.source_provenance = 'computer-export'
  AND old.status = 'uploading' AND new.status IN ('processing', 'readable')
  AND EXISTS (
    SELECT 1 FROM workspace_computer_fresh_output_fences fence
    WHERE fence.workspace_id = new.workspace_id
      AND substr(new.upload_operation_id, 1,
        length('workspace-computer-output:fresh:' || fence.operation_id || ':')) <>
        'workspace-computer-output:fresh:' || fence.operation_id || ':'
  )
BEGIN
  SELECT RAISE(ABORT, 'legacy computer output is fenced');
END;

CREATE TRIGGER workspace_computer_fresh_output_fence_file_insert
BEFORE INSERT ON workspace_files
WHEN new.source_provenance = 'computer-export'
  AND EXISTS (
    SELECT 1 FROM workspace_computer_fresh_output_fences fence
    WHERE fence.workspace_id = new.workspace_id
      AND substr(new.upload_operation_id, 1,
        length('workspace-computer-output:fresh:' || fence.operation_id || ':')) <>
        'workspace-computer-output:fresh:' || fence.operation_id || ':'
  )
BEGIN
  SELECT RAISE(ABORT, 'legacy computer output is fenced');
END;

CREATE TRIGGER workspace_computer_funding_segment_no_overlap_before_start
BEFORE UPDATE OF interval_started_at, funded_until ON workspace_computer_funding_segments
WHEN new.interval_started_at IS NOT NULL AND new.funded_until IS NOT NULL
BEGIN
  SELECT RAISE(ABORT, 'Workspace Computer funded runtime intervals cannot overlap')
  WHERE EXISTS (
    SELECT 1 FROM workspace_computer_funding_segments retained
    WHERE retained.workspace_id = new.workspace_id
      AND retained.runtime_session_id = new.runtime_session_id
      AND retained.runtime_generation = new.runtime_generation
      AND retained.operation_id <> new.operation_id
      AND retained.interval_started_at IS NOT NULL
      AND retained.funded_until IS NOT NULL
      AND new.interval_started_at < retained.funded_until
      AND retained.interval_started_at < new.funded_until
  );
END;

CREATE TRIGGER workspace_computer_output_artifact_publications_before_delete
BEFORE DELETE ON workspace_computer_output_artifact_publications
BEGIN
  SELECT RAISE(ABORT, 'workspace computer output Artifact publications are retained in v0');
END;

CREATE TRIGGER workspace_computer_output_exports_before_delete
BEFORE DELETE ON workspace_computer_output_exports
BEGIN
  SELECT RAISE(ABORT, 'workspace computer output exports are retained in v0');
END;

CREATE TRIGGER workspace_computer_snapshot_file_imports_no_delete
BEFORE DELETE ON workspace_computer_snapshot_file_imports
BEGIN
  SELECT RAISE(ABORT, 'workspace computer snapshot file imports are retained in v0');
END;

CREATE TRIGGER workspace_computer_snapshot_reference_mappings_no_delete
BEFORE DELETE ON workspace_computer_snapshot_reference_mappings
BEGIN
  SELECT RAISE(ABORT, 'workspace computer snapshot reference mapping cannot be deleted');
END;

CREATE TRIGGER workspace_computer_snapshot_reference_mappings_no_update
BEFORE UPDATE ON workspace_computer_snapshot_reference_mappings
BEGIN
  SELECT RAISE(ABORT, 'workspace computer snapshot reference mapping is immutable');
END;

CREATE TRIGGER workspace_computer_snapshot_search_results_no_delete
BEFORE DELETE ON workspace_computer_snapshot_search_results
BEGIN
  SELECT RAISE(ABORT, 'workspace computer snapshot search results are retained in v0');
END;

CREATE TRIGGER workspace_computer_snapshot_searches_no_delete
BEFORE DELETE ON workspace_computer_snapshot_searches
BEGIN
  SELECT RAISE(ABORT, 'workspace computer snapshot searches are retained in v0');
END;

CREATE TRIGGER workspace_conversation_kinds_authority_delete
AFTER DELETE ON workspace_conversation_kinds
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_conversation_kinds_authority_insert
AFTER INSERT ON workspace_conversation_kinds
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_conversation_kinds_authority_update
AFTER UPDATE ON workspace_conversation_kinds
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_file_grant_no_tombstone_insert
BEFORE INSERT ON workspace_file_grants
WHEN EXISTS (
  SELECT 1 FROM workspace_file_tombstones tombstone
  WHERE tombstone.workspace_id = new.workspace_id AND tombstone.file_id = new.file_id
)
BEGIN
  SELECT RAISE(ABORT, 'deleted workspace file cannot gain a grant');
END;

CREATE TRIGGER workspace_file_grant_no_tombstone_reactivation
BEFORE UPDATE OF status ON workspace_file_grants
WHEN new.status = 'active' AND EXISTS (
  SELECT 1 FROM workspace_file_tombstones tombstone
  WHERE tombstone.workspace_id = new.workspace_id AND tombstone.file_id = new.file_id
)
BEGIN
  SELECT RAISE(ABORT, 'deleted workspace file cannot reactivate a grant');
END;

CREATE TRIGGER workspace_file_immutable_fields_before_update
BEFORE UPDATE ON workspace_files
WHEN old.file_id <> new.file_id
  OR old.workspace_id <> new.workspace_id
  OR old.upload_operation_id <> new.upload_operation_id
  OR old.original_name <> new.original_name
  OR ((old.media_type <> new.media_type OR old.media_kind <> new.media_kind)
    AND NOT (
      old.source_provenance = 'computer-export'
      AND old.status = 'uploading'
      AND old.accepted_at IS NULL
      AND old.accepted_byte_size IS NULL
      AND old.storage_key IS NULL
      AND new.status = 'processing'
      AND new.accepted_at IS NOT NULL
      AND new.accepted_byte_size = old.declared_byte_size
      AND new.storage_key IS NOT NULL
      AND new.media_type = 'application/octet-stream'
      AND new.media_kind = 'file'
    ))
  OR old.declared_byte_size <> new.declared_byte_size
  OR old.created_by_user_id <> new.created_by_user_id
  OR old.source_provenance <> new.source_provenance
  OR old.operational_limit_bytes IS NOT new.operational_limit_bytes
  OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'workspace file immutable fields cannot change');
END;

CREATE TRIGGER workspace_file_no_delete
BEFORE DELETE ON workspace_files
BEGIN
  SELECT RAISE(ABORT, 'workspace files are retained in v0');
END;

CREATE TRIGGER workspace_file_operational_usage_after_accept
AFTER UPDATE OF status ON workspace_files
WHEN old.status = 'uploading' AND new.status = 'processing'
  AND new.source_provenance <> 'user-upload'
BEGIN
  UPDATE workspace_file_operational_usage
  SET reserved_bytes = reserved_bytes - old.declared_byte_size,
      accepted_bytes = accepted_bytes + new.accepted_byte_size,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_operational_usage_after_upload_failure
AFTER UPDATE OF status ON workspace_files
WHEN old.status = 'uploading' AND new.status = 'upload-failed'
  AND new.source_provenance <> 'user-upload'
BEGIN
  UPDATE workspace_file_operational_usage
  SET reserved_bytes = reserved_bytes - old.declared_byte_size,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_operational_usage_after_workspace_insert
AFTER INSERT ON workspaces
BEGIN
  INSERT INTO workspace_file_operational_usage
    (workspace_id, accepted_bytes, reserved_bytes, updated_at)
  VALUES (new.workspace_id, 0, 0, new.updated_at);

  INSERT INTO workspace_file_representation_usage
    (workspace_id, accepted_bytes, reserved_bytes, updated_at)
  VALUES (new.workspace_id, 0, 0, new.updated_at);
END;

CREATE TRIGGER workspace_file_processing_job_after_accept
AFTER UPDATE OF status ON workspace_files
WHEN old.status <> 'processing' AND new.status = 'processing'
BEGIN
  INSERT INTO workspace_file_processing_jobs
    (file_id, workspace_id, status, attempts, available_at, claimed_at,
     failure_code, created_at, updated_at)
  VALUES
    (new.file_id, new.workspace_id, 'pending', 0, new.updated_at, NULL,
     NULL, new.updated_at, new.updated_at)
  ON CONFLICT (file_id) DO UPDATE SET
    status = 'pending',
    available_at = excluded.available_at,
    claimed_at = NULL,
    failure_code = NULL,
    updated_at = excluded.updated_at;
END;

CREATE TRIGGER workspace_file_representation_after_insert
AFTER INSERT ON workspace_file_representations
BEGIN
  UPDATE workspace_file_representation_reservations
  SET status = 'accepted', updated_at = new.created_at
  WHERE file_id = new.file_id AND version = new.version AND status = 'reserved';

  UPDATE workspace_file_representation_usage
  SET reserved_bytes = reserved_bytes - (
        SELECT byte_size FROM workspace_file_representation_reservations
        WHERE file_id = new.file_id AND version = new.version
      ),
      accepted_bytes = accepted_bytes + (
        SELECT byte_size FROM workspace_file_representation_reservations
        WHERE file_id = new.file_id AND version = new.version
      ),
      updated_at = new.created_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_representation_before_insert
BEFORE INSERT ON workspace_file_representations
WHEN NOT EXISTS (
  SELECT 1 FROM workspace_file_representations existing
  WHERE existing.file_id = new.file_id AND existing.version = new.version
)
BEGIN
  SELECT RAISE(ABORT, 'workspace file representation requires reserved aggregate growth')
  WHERE NOT EXISTS (
    SELECT 1 FROM workspace_file_representation_reservations reservation
    WHERE reservation.file_id = new.file_id
      AND reservation.workspace_id = new.workspace_id
      AND reservation.version = new.version
      AND reservation.status = 'reserved'
       AND reservation.byte_size = new.accounted_byte_size
  );
END;

CREATE TRIGGER workspace_file_representation_reservation_after_insert
AFTER INSERT ON workspace_file_representation_reservations
BEGIN
  UPDATE workspace_file_representation_usage
  SET reserved_bytes = reserved_bytes + new.byte_size,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_representation_reservation_before_insert
BEFORE INSERT ON workspace_file_representation_reservations
BEGIN
  SELECT RAISE(ABORT, 'workspace file representation aggregate limit exceeded')
  WHERE NOT EXISTS (
      SELECT 1 FROM workspace_file_representation_reservations existing
      WHERE existing.file_id = new.file_id AND existing.version = new.version
    )
    AND COALESCE((
      SELECT accepted_bytes + reserved_bytes + new.byte_size > new.configured_limit_bytes
      FROM workspace_file_representation_usage
      WHERE workspace_id = new.workspace_id
    ), new.byte_size > new.configured_limit_bytes);
END;

CREATE TRIGGER workspace_file_representation_reservation_immutable_before_update
BEFORE UPDATE ON workspace_file_representation_reservations
WHEN old.file_id <> new.file_id
  OR old.workspace_id <> new.workspace_id
  OR old.version <> new.version
  OR old.byte_size <> new.byte_size
  OR old.configured_limit_bytes <> new.configured_limit_bytes
  OR old.created_at <> new.created_at
  OR (old.status = 'accepted' AND new.status <> 'accepted')
BEGIN
  SELECT RAISE(ABORT, 'workspace file representation reservation is immutable');
END;

CREATE TRIGGER workspace_file_reservation_after_insert
AFTER INSERT ON workspace_files
BEGIN
  UPDATE workspace_file_usage
  SET reserved_bytes = reserved_bytes + new.declared_byte_size,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
  INSERT INTO workspace_file_operational_usage
    (workspace_id, accepted_bytes, reserved_bytes, updated_at)
  VALUES (new.workspace_id, 0, 0, new.updated_at)
  ON CONFLICT (workspace_id) DO NOTHING;
  UPDATE workspace_file_operational_usage
  SET reserved_bytes = reserved_bytes + CASE
        WHEN new.source_provenance <> 'user-upload' THEN new.declared_byte_size ELSE 0 END,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_reservation_before_insert
BEFORE INSERT ON workspace_files
BEGIN
  SELECT RAISE(ABORT, 'workspace files must begin as upload reservations')
  WHERE new.status <> 'uploading';
  SELECT RAISE(ABORT, 'workspace file reservation requires an active workspace')
  WHERE NOT EXISTS (
    SELECT 1 FROM workspaces
    WHERE workspace_id = new.workspace_id AND status = 'active'
  );
  SELECT RAISE(ABORT, 'workspace file reservation requires current paid access')
  WHERE NOT EXISTS (
    SELECT 1 FROM workspace_billing_accounts billing
    WHERE billing.workspace_id = new.workspace_id
      AND billing.plan_status = 'active' AND billing.plan IS NOT NULL
      AND billing.period_started_at IS NOT NULL
      AND billing.period_started_at <= new.created_at
      AND (billing.period_ends_at IS NULL OR billing.period_ends_at > new.created_at)
  );
  SELECT RAISE(ABORT, 'workspace file quota exceeded')
  WHERE COALESCE((
    SELECT accepted_bytes + reserved_bytes + new.declared_byte_size > limit_bytes
    FROM workspace_file_usage WHERE workspace_id = new.workspace_id
  ), 1);
END;

CREATE TRIGGER workspace_file_service_creator_immutable
BEFORE UPDATE OF created_by_service_id, service_upload_sha256 ON workspace_files
WHEN old.created_by_service_id IS NOT new.created_by_service_id OR old.service_upload_sha256 IS NOT new.service_upload_sha256
BEGIN
  SELECT RAISE(ABORT, 'Immutable Service File creator');
END;

CREATE TRIGGER workspace_file_service_creator_insert
BEFORE INSERT ON workspace_files
WHEN new.created_by_service_id IS NOT NULL AND (new.source_provenance <> 'system-generated' OR new.service_upload_sha256 IS NULL OR length(new.service_upload_sha256) <> 64 OR new.service_upload_sha256 GLOB '*[^0-9a-f]*')
BEGIN
  SELECT RAISE(ABORT, 'Service File requires system-generated provenance');
END;

CREATE TRIGGER workspace_file_share_intents_before_delete
BEFORE DELETE ON workspace_file_share_intents
BEGIN
  SELECT RAISE(ABORT, 'workspace file share intents are retained in v0');
END;

CREATE TRIGGER workspace_file_spreadsheet_representations_before_delete
BEFORE DELETE ON workspace_file_spreadsheet_representations
BEGIN
  SELECT RAISE(ABORT, 'Nori spreadsheet representations are retained in v0');
END;

CREATE TRIGGER workspace_file_spreadsheet_representations_before_update
BEFORE UPDATE ON workspace_file_spreadsheet_representations
BEGIN
  SELECT RAISE(ABORT, 'Nori spreadsheet representations are immutable');
END;

CREATE TRIGGER workspace_file_status_transition_before_update
BEFORE UPDATE OF status ON workspace_files
WHEN old.status <> new.status AND NOT (
  (old.status = 'uploading' AND new.status IN ('processing', 'upload-failed'))
  OR (old.status = 'processing' AND new.status IN ('readable', 'processing-failed'))
  OR (old.status = 'processing-failed' AND new.status = 'processing')
)
BEGIN
  SELECT RAISE(ABORT, 'invalid workspace file status transition');
END;

CREATE TRIGGER workspace_file_text_chunks_delete AFTER DELETE ON workspace_file_text_chunks BEGIN
  INSERT INTO workspace_file_text_fts(workspace_file_text_fts, rowid, scope_key, search_text)
  VALUES('delete', old.id, old.scope_key, old.search_text);
END;

CREATE TRIGGER workspace_file_text_chunks_insert AFTER INSERT ON workspace_file_text_chunks BEGIN
  INSERT INTO workspace_file_text_fts(rowid, scope_key, search_text) VALUES(new.id, new.scope_key, new.search_text);
END;

CREATE TRIGGER workspace_file_text_chunks_update AFTER UPDATE ON workspace_file_text_chunks BEGIN
  INSERT INTO workspace_file_text_fts(workspace_file_text_fts, rowid, scope_key, search_text)
  VALUES('delete', old.id, old.scope_key, old.search_text);
  INSERT INTO workspace_file_text_fts(rowid, scope_key, search_text) VALUES(new.id, new.scope_key, new.search_text);
END;

CREATE TRIGGER workspace_file_usage_after_accept
AFTER UPDATE OF status ON workspace_files
WHEN old.status = 'uploading' AND new.status = 'processing'
BEGIN
  UPDATE workspace_file_usage
  SET reserved_bytes = reserved_bytes - old.declared_byte_size,
      accepted_bytes = accepted_bytes + new.accepted_byte_size,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_usage_after_upload_failure
AFTER UPDATE OF status ON workspace_files
WHEN old.status = 'uploading' AND new.status = 'upload-failed'
BEGIN
  UPDATE workspace_file_usage
  SET reserved_bytes = reserved_bytes - old.declared_byte_size,
      updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_file_usage_after_workspace_insert
AFTER INSERT ON workspaces
BEGIN
  INSERT INTO workspace_file_usage
    (workspace_id, accepted_bytes, reserved_bytes, limit_bytes, updated_at)
  VALUES
    (new.workspace_id, 0, 0, 2000000000, new.updated_at);
END;

CREATE TRIGGER workspace_memberships_authority_delete
AFTER DELETE ON workspace_memberships
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_memberships_authority_insert
AFTER INSERT ON workspace_memberships
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_memberships_authority_update
AFTER UPDATE OF status, role, version, workspace_id, user_id ON workspace_memberships
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_message_search_fts_delete
AFTER DELETE ON workspace_message_search_records
BEGIN
  DELETE FROM workspace_message_search_fts WHERE message_id = old.message_id;
END;

CREATE TRIGGER workspace_message_search_fts_insert
AFTER INSERT ON workspace_message_search_records
BEGIN
  INSERT INTO workspace_message_search_fts
    (message_id, conversation_id, owner_id, visible_content)
  VALUES
    (new.message_id, new.conversation_id, new.owner_id, new.visible_content);
END;

CREATE TRIGGER workspace_message_search_fts_update
AFTER UPDATE ON workspace_message_search_records
BEGIN
  DELETE FROM workspace_message_search_fts WHERE message_id = old.message_id;
  INSERT INTO workspace_message_search_fts
    (message_id, conversation_id, owner_id, visible_content)
  VALUES
    (new.message_id, new.conversation_id, new.owner_id, new.visible_content);
END;

CREATE TRIGGER workspace_observation_erase_on_calendar_forget
AFTER DELETE ON calendar_integrations
BEGIN
  INSERT INTO workspace_observation_erasures (workspace_id, connection_id, reason, queued_at)
  VALUES (old.owner_id, 'calendar:' || old.integration_id, 'disconnected',
    CAST(strftime('%s', 'now') AS INTEGER) * 1000);
END;

CREATE TRIGGER workspace_observation_erase_on_deactivation
AFTER UPDATE OF status ON workspace_plugin_activations
WHEN new.status = 'deactivated' AND old.status <> 'deactivated'
BEGIN
  INSERT INTO workspace_observation_erasures (workspace_id, connection_id, reason, queued_at)
  SELECT new.workspace_id, c.connection_id, 'uninstalled', CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM plugin_connections c WHERE c.activation_id = new.activation_id;
END;

CREATE TRIGGER workspace_observation_erase_on_disconnect
AFTER UPDATE OF status ON plugin_connections
WHEN new.status = 'disconnected' AND old.status <> 'disconnected'
BEGIN
  INSERT INTO workspace_observation_erasures (workspace_id, connection_id, reason, queued_at)
  SELECT a.workspace_id, new.connection_id, 'disconnected', CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM workspace_plugin_activations a WHERE a.activation_id = new.activation_id;
END;

CREATE TRIGGER workspace_observation_erase_on_last_grant
AFTER UPDATE OF status ON agent_plugin_grants
WHEN new.status = 'revoked' AND old.status = 'active'
  AND NOT EXISTS (
    SELECT 1 FROM agent_plugin_grants other
    WHERE other.connection_id = new.connection_id AND other.status = 'active'
  )
BEGIN
  INSERT INTO workspace_observation_erasures (workspace_id, connection_id, reason, queued_at)
  VALUES (new.workspace_id, new.connection_id, 'last-grant-revoked',
    CAST(strftime('%s', 'now') AS INTEGER) * 1000);
END;

CREATE TRIGGER workspace_observation_erase_on_uninstall
AFTER UPDATE OF status ON plugin_installations
WHEN new.status <> 'active' AND old.status = 'active'
BEGIN
  INSERT INTO workspace_observation_erasures (workspace_id, connection_id, reason, queued_at)
  SELECT a.workspace_id, c.connection_id, 'uninstalled', CAST(strftime('%s', 'now') AS INTEGER) * 1000
  FROM workspace_plugin_activations a
  JOIN plugin_connections c ON c.activation_id = a.activation_id
  WHERE a.installation_id = new.installation_id;
END;

CREATE TRIGGER workspace_observation_erase_on_workspace_delete
AFTER UPDATE OF status ON workspaces
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  INSERT INTO workspace_observation_erasures (workspace_id, connection_id, reason, queued_at)
  VALUES (new.workspace_id, NULL, 'workspace-deleted', CAST(strftime('%s', 'now') AS INTEGER) * 1000);
END;

CREATE TRIGGER workspace_plugin_activations_authority_delete
AFTER DELETE ON workspace_plugin_activations
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_plugin_activations_authority_insert
AFTER INSERT ON workspace_plugin_activations
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_plugin_activations_authority_update
AFTER UPDATE OF status, revision, workspace_id ON workspace_plugin_activations
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (OLD.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER workspace_reference_directory_agent_delete
AFTER DELETE ON workspace_agents
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id = old.workspace_id;
END;

CREATE TRIGGER workspace_reference_directory_agent_insert
AFTER INSERT ON workspace_agents
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_reference_directory_agent_move
AFTER UPDATE ON workspace_agents
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id IN (old.workspace_id, new.workspace_id);
END;

CREATE TRIGGER workspace_reference_directory_conversation_update
AFTER UPDATE OF title, purpose, version, kind, status ON conversation_projections
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id IN (
    SELECT workspace_id FROM workspace_conversations WHERE conversation_id = new.conversation_id
  );
END;

CREATE TRIGGER workspace_reference_directory_group_delete
AFTER DELETE ON workspace_conversations
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id = old.workspace_id;
END;

CREATE TRIGGER workspace_reference_directory_group_insert
AFTER INSERT ON workspace_conversations
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_reference_directory_group_move
AFTER UPDATE ON workspace_conversations
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id IN (old.workspace_id, new.workspace_id);
END;

CREATE TRIGGER workspace_reference_directory_profile_update
AFTER UPDATE OF name, label, description, version, status ON agent_profiles
BEGIN
  UPDATE workspace_reference_directory_revisions SET revision = revision + 1
  WHERE workspace_id IN (SELECT workspace_id FROM workspace_agents WHERE agent_id = new.agent_id);
END;

CREATE TRIGGER workspace_reference_directory_workspace_insert
AFTER INSERT ON workspaces
BEGIN
  INSERT INTO workspace_reference_directory_revisions (workspace_id, revision)
  VALUES (new.workspace_id, 1);
END;

CREATE TRIGGER workspace_secrets_kind_one_way
BEFORE UPDATE OF kind ON workspace_secrets
WHEN OLD.kind = 'secret' AND NEW.kind <> 'secret'
BEGIN
  SELECT RAISE(ABORT, 'A Vault Secret cannot become a Variable');
END;

CREATE TRIGGER workspace_secrets_personal_owner_insert
BEFORE INSERT ON workspace_secrets
WHEN NEW.visibility = 'personal' AND NEW.owner_user_id IS NULL
BEGIN
  SELECT RAISE(ABORT, 'A personal Vault entry needs an owner');
END;

CREATE TRIGGER workspace_secrets_personal_owner_update
BEFORE UPDATE OF visibility, owner_user_id ON workspace_secrets
WHEN NEW.visibility = 'personal' AND NEW.owner_user_id IS NULL
BEGIN
  SELECT RAISE(ABORT, 'A personal Vault entry needs an owner');
END;

CREATE TRIGGER workspace_secrets_vault_version_insert
AFTER INSERT ON workspace_secrets
BEGIN
  INSERT INTO workspace_vault_versions (workspace_id, version, ever_maskable)
  VALUES (NEW.workspace_id, 1, NEW.kind = 'variable' AND COALESCE(NEW.sensitive, 0) = 1)
  ON CONFLICT (workspace_id) DO UPDATE SET
    version = version + 1,
    ever_maskable = MAX(ever_maskable, excluded.ever_maskable);
END;

CREATE TRIGGER workspace_secrets_vault_version_update
AFTER UPDATE ON workspace_secrets
BEGIN
  INSERT INTO workspace_vault_versions (workspace_id, version, ever_maskable)
  VALUES (NEW.workspace_id, 1, NEW.kind = 'variable' AND COALESCE(NEW.sensitive, 0) = 1)
  ON CONFLICT (workspace_id) DO UPDATE SET
    version = version + 1,
    ever_maskable = MAX(ever_maskable, excluded.ever_maskable);
END;

CREATE TRIGGER workspace_site_deleted_after_update
AFTER UPDATE OF status ON workspace_sites
WHEN old.status = 'active' AND new.status = 'deleted'
BEGIN
  UPDATE workspace_sites SET deleted_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000
  WHERE site_id = new.site_id;
  UPDATE site_storage_objects
  SET released_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000,
      updated_at = CAST(strftime('%s', 'now') AS INTEGER) * 1000
  WHERE workspace_id = new.workspace_id AND site_id = new.site_id AND released_at IS NULL;
END;

CREATE TRIGGER workspace_skill_content_requires_version
BEFORE UPDATE OF name, description, instructions_markdown, files_json ON workspace_skills
WHEN new.version = old.version AND (new.name <> old.name OR new.description <> old.description
  OR new.instructions_markdown <> old.instructions_markdown OR new.files_json <> old.files_json)
BEGIN
  SELECT RAISE(ABORT, 'workspace skill content changes require a new version');
END;

CREATE TRIGGER workspace_skill_objects_admit_before_insert
BEFORE INSERT ON workspace_skill_objects
WHEN NOT EXISTS (SELECT 1 FROM workspace_skill_objects WHERE workspace_id = new.workspace_id AND content_sha256 = new.content_sha256)
BEGIN
  SELECT RAISE(ABORT, 'workspace skill storage requires an active workspace')
  WHERE NOT EXISTS (SELECT 1 FROM workspaces WHERE workspace_id = new.workspace_id AND status = 'active');
  SELECT RAISE(ABORT, 'workspace skill storage quota exceeded')
  WHERE NOT EXISTS (
    SELECT 1 FROM workspace_file_usage WHERE workspace_id = new.workspace_id
      AND new.byte_size <= limit_bytes - accepted_bytes - reserved_bytes
  );
END;

CREATE TRIGGER workspace_skill_objects_identity_before_update
BEFORE UPDATE ON workspace_skill_objects
WHEN old.workspace_id <> new.workspace_id OR old.content_sha256 <> new.content_sha256
  OR old.byte_size <> new.byte_size OR old.created_at <> new.created_at
BEGIN
  SELECT RAISE(ABORT, 'workspace skill storage identity is immutable');
END;

CREATE TRIGGER workspace_skill_objects_no_delete
BEFORE DELETE ON workspace_skill_objects
BEGIN
  SELECT RAISE(ABORT, 'workspace skill storage requires explicit reference-checked purge');
END;

CREATE TRIGGER workspace_skill_objects_reserve_after_insert
AFTER INSERT ON workspace_skill_objects
BEGIN
  UPDATE workspace_file_usage SET reserved_bytes = reserved_bytes + new.byte_size, updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_skill_objects_retain_after_update
AFTER UPDATE OF status ON workspace_skill_objects
WHEN old.status = 'reserved' AND new.status = 'retained'
BEGIN
  UPDATE workspace_file_usage
  SET accepted_bytes = accepted_bytes + new.byte_size, reserved_bytes = reserved_bytes - new.byte_size, updated_at = new.updated_at
  WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspace_skill_objects_state_before_update
BEFORE UPDATE OF status ON workspace_skill_objects
WHEN old.status <> new.status AND NOT (old.status = 'reserved' AND new.status = 'retained')
BEGIN
  SELECT RAISE(ABORT, 'invalid workspace skill storage transition');
END;

CREATE TRIGGER workspace_skill_version_after_insert
AFTER INSERT ON workspace_skills
BEGIN
  INSERT INTO workspace_skill_versions
    (workspace_id, skill_id, version, name, description, instructions_markdown, files_json, file_count, author_user_id, author_agent_id, created_at)
  VALUES (new.workspace_id, new.skill_id, new.version, new.name, new.description, new.instructions_markdown,
    new.files_json, json_array_length(new.files_json), new.created_by_user_id, new.created_by_agent_id, new.updated_at);
END;

CREATE TRIGGER workspace_skill_version_after_update
AFTER UPDATE OF version ON workspace_skills
WHEN new.version <> old.version
BEGIN
  INSERT INTO workspace_skill_versions
    (workspace_id, skill_id, version, name, description, instructions_markdown, files_json, file_count, author_user_id, author_agent_id, created_at)
  VALUES (new.workspace_id, new.skill_id, new.version, new.name, new.description, new.instructions_markdown,
    new.files_json, json_array_length(new.files_json), coalesce(new.updated_by_user_id, new.created_by_user_id),
    new.updated_by_agent_id, new.updated_at);
END;

CREATE TRIGGER workspace_skill_versions_immutable
BEFORE UPDATE ON workspace_skill_versions
BEGIN
  SELECT RAISE(ABORT, 'workspace skill versions are immutable');
END;

CREATE TRIGGER workspace_skill_versions_no_delete
BEFORE DELETE ON workspace_skill_versions
BEGIN
  SELECT RAISE(ABORT, 'workspace skill versions are retained');
END;

CREATE TRIGGER workspace_storage_limit_version_after_update
AFTER UPDATE OF limit_bytes ON workspace_file_usage
WHEN old.limit_bytes <> new.limit_bytes
BEGIN
  UPDATE workspace_file_usage SET limit_version = old.limit_version + 1 WHERE workspace_id = new.workspace_id;
END;

CREATE TRIGGER workspaces_authority_update
AFTER UPDATE OF status ON workspaces
BEGIN
  INSERT INTO workspace_authority_revisions (workspace_id, revision) VALUES (NEW.workspace_id, 1)
  ON CONFLICT (workspace_id) DO UPDATE SET revision = revision + 1;
END;

CREATE TRIGGER x_connections_after_account_soft_delete_insert
AFTER INSERT ON owner_preferences
WHEN new.status = 'soft-deleted'
BEGIN
  UPDATE x_connections
  SET status = 'revoked', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE user_id = new.owner_id AND status = 'active';
END;

CREATE TRIGGER x_connections_after_account_soft_delete_update
AFTER UPDATE OF status ON owner_preferences
WHEN new.status = 'soft-deleted' AND old.status <> 'soft-deleted'
BEGIN
  UPDATE x_connections
  SET status = 'revoked', updated_at = COALESCE(new.deactivated_at, updated_at)
  WHERE user_id = new.owner_id AND status = 'active';
END;
