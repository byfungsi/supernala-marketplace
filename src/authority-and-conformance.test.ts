import { readFile } from "node:fs/promises";
import { describe, expect, it } from "@effect/vitest";
import { Result, Schema } from "effect";
import {
  derivePluginAuthoritySnapshot,
  diffPluginAuthority,
  PluginAuthoritySnapshot,
} from "./authority-diff.js";
import { validatePluginSource } from "./authoring-validation.js";
import { inspectMcpJsonLines, inspectMcpStreamableHttpBody } from "./mcp-conformance.js";
import { digestPluginOAuthProviderDefinition } from "./oauth-provider-definition.js";
import { canonicalPluginJson, digestPluginBytes } from "./plugin-contract.js";
import { validateManagedRemotePluginRelease } from "./remote-release.js";

describe("authority and protocol gates", () => {
  it("detects no authority expansion for an exact reviewed snapshot", async () => {
    const source = await validatePluginSource("plugins/offline-fixture");
    expect(Result.isSuccess(source)).toBe(true);
    if (Result.isFailure(source)) return;
    const snapshot = derivePluginAuthoritySnapshot(source.success);
    const diff = await diffPluginAuthority(snapshot, snapshot);
    expect(diff.expandsAuthority).toBe(false);
    expect(diff.addedTools).toEqual([]);
    expect(diff.changedTools).toEqual([]);
  });

  it("detects tool/schema/network expansion for exact approval", async () => {
    const source = await validatePluginSource("plugins/offline-fixture");
    expect(Result.isSuccess(source)).toBe(true);
    if (Result.isFailure(source)) return;
    const before = derivePluginAuthoritySnapshot(source.success);
    const after = PluginAuthoritySnapshot.make({
      runtimeKind: before.runtimeKind,
      authenticationKind: before.authenticationKind,
      requestedScopes: before.requestedScopes,
      endpoint: before.endpoint,
      endpointRegistrationId: before.endpointRegistrationId,
      providerRegistrationId: before.providerRegistrationId,
      providerDefinitionDigest: before.providerDefinitionDigest,
      allowedHosts: ["api.example.invalid"],
      tools: [
        ...before.tools,
        {
          id: "synthetic.write",
          classification: "write",
          defaultPolicy: "require-approval",
          inputSchema: { type: "object", properties: {}, additionalProperties: false },
        },
      ],
      config: before.config,
    });
    const diff = await diffPluginAuthority(before, after);
    expect(diff.expandsAuthority).toBe(true);
    expect(diff.addedTools).toEqual(["synthetic.write"]);
    expect(diff.addedHosts).toEqual(["api.example.invalid"]);
    expect(diff.diffDigest).toMatch(/^[a-f0-9]{64}$/u);
  });

  it("treats runtime, provider, OAuth, endpoint and complete Config changes as authority changes", async () => {
    const source = await validatePluginSource("plugins/offline-fixture");
    expect(Result.isSuccess(source)).toBe(true);
    if (Result.isFailure(source)) return;
    const before = derivePluginAuthoritySnapshot(source.success);
    const field = before.config[0] ?? {
      key: "synthetic",
      type: "string",
      scope: "connection",
      required: false,
      atomicGroup: null,
      sensitivity: "non-secret",
      sourcePolicy: "platform-only",
      delivery: "control-plane-only",
      affects: [],
      runtimeName: null,
    };
    const after = PluginAuthoritySnapshot.make({
      runtimeKind: "managed-remote-mcp",
      authenticationKind: "oauth",
      requestedScopes: ["synthetic.read"],
      endpoint: "https://mcp.example.invalid/mcp",
      endpointRegistrationId: "synthetic-endpoint-v1",
      providerRegistrationId: "synthetic-provider-v1",
      providerDefinitionDigest: "a".repeat(64),
      tools: before.tools,
      allowedHosts: before.allowedHosts,
      config: [
        {
          key: field.key,
          type: "url",
          scope: field.scope,
          required: true,
          atomicGroup: "oauth",
          sensitivity: field.sensitivity,
          sourcePolicy: field.sourcePolicy,
          delivery: field.delivery,
          affects: field.affects,
          runtimeName: field.runtimeName,
        },
      ],
    });
    const diff = await diffPluginAuthority(before, after);
    expect(diff.changedRuntimeAuthority).toBe(true);
    expect(diff.changedConfig).toEqual([field.key]);
    expect(diff.expandsAuthority).toBe(true);
  });

  it("treats an OAuth provider-definition digest change as reviewed authority expansion", async () => {
    const source = await validatePluginSource("plugins/offline-fixture");
    expect(Result.isSuccess(source)).toBe(true);
    if (Result.isFailure(source)) return;
    const before = derivePluginAuthoritySnapshot(source.success);
    const after = PluginAuthoritySnapshot.make({
      runtimeKind: before.runtimeKind,
      authenticationKind: "oauth",
      requestedScopes: ["synthetic.mail.read"],
      endpoint: before.endpoint,
      endpointRegistrationId: before.endpointRegistrationId,
      providerRegistrationId: "synthetic-mail-rest-v1",
      providerDefinitionDigest: "a".repeat(64),
      tools: before.tools,
      allowedHosts: before.allowedHosts,
      config: before.config,
    });
    const changedDigest = PluginAuthoritySnapshot.make({
      runtimeKind: after.runtimeKind,
      authenticationKind: after.authenticationKind,
      requestedScopes: after.requestedScopes,
      endpoint: after.endpoint,
      endpointRegistrationId: after.endpointRegistrationId,
      providerRegistrationId: after.providerRegistrationId,
      providerDefinitionDigest: "b".repeat(64),
      tools: after.tools,
      allowedHosts: after.allowedHosts,
      config: after.config,
    });
    expect((await diffPluginAuthority(before, after)).changedRuntimeAuthority).toBe(true);
    expect((await diffPluginAuthority(after, changedDigest)).changedRuntimeAuthority).toBe(true);
  });

  it("requires exact bounded response IDs for both standard transports", async () => {
    const stdio = new Uint8Array(await readFile("fixtures/mcp/stdio.jsonl"));
    expect(inspectMcpJsonLines({ bytes: stdio, expectedIds: [1, 2, "call-1"] })).toMatchObject({
      _tag: "Success",
    });
    expect(inspectMcpJsonLines({ bytes: stdio, expectedIds: [1, 2, "wrong"] })).toEqual(
      Result.fail("mcp-response-id-mismatch"),
    );
    const http = new Uint8Array(await readFile("fixtures/mcp/streamable-http.json"));
    expect(
      inspectMcpStreamableHttpBody({
        contentType: "application/json; charset=utf-8",
        bytes: http,
        expectedId: "http-1",
      }),
    ).toMatchObject({ _tag: "Success" });
  });

  it("enforces each remote candidate's reviewed publication status and exact endpoint host", async () => {
    for (const [name, publicationEligible] of [
      ["linear", true],
      ["maple", true],
      ["cloudflare", true],
      ["posthog", true],
      ["notion", true],
      ["atlassian", true],
      ["canva", true],
      ["buffer", true],
      ["repliz", true],
      ["tebar", true],
      ["supernala-social", true],
      ["elevenlabs", true],
      ["google-maps", true],
      ["mayar", true],
      ["gmail", false],
      ["resend", true],
    ] as const) {
      const value: unknown = JSON.parse(await readFile(`plugins/remotes/${name}.json`, "utf8"));
      const authoring = validateManagedRemotePluginRelease(value, "authoring");
      expect(Result.isSuccess(authoring)).toBe(true);
      if (Result.isFailure(authoring)) continue;
      if (name === "atlassian") {
        expect(authoring.success.authStrategy).toMatchObject({
          profile: "mcp-oauth",
          identity: { kind: "mcp-tool", subjectPath: ["data", "accountId"] },
          resources: {
            kind: "mcp-tool",
            selection: "owner-select",
            resourcesPath: ["data", "resources"],
            idPath: ["cloudId"],
            displayLabelPath: ["url"],
          },
        });
      }
      const publication = validateManagedRemotePluginRelease(authoring.success, "publication");
      if (publicationEligible) expect(Result.isSuccess(publication)).toBe(true);
      else expect(publication).toEqual(Result.fail("remote-release-not-reviewed"));
    }
  });

  it("keeps Linear bound to its captured dynamic OAuth authority and reviewed catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/linear.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.status).toBe("reviewed-publishable");
    expect(decoded.success.endpoint).toBe("https://mcp.linear.app/mcp");
    expect(decoded.success.oauthRegistrationMode).toBe("dynamic");
    expect(decoded.success.scopes).toEqual(["read", "write"]);
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "linear-oauth-v1",
      requestedScopes: ["read", "write"],
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://mcp.linear.app/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://mcp.linear.app/.well-known/oauth-protected-resource/mcp",
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://mcp.linear.app",
      authorizationEndpoint: "https://mcp.linear.app/authorize",
      tokenEndpoint: "https://mcp.linear.app/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "required",
      pkce: { method: "S256" },
      scopes: ["read", "write"],
    });
    expect(decoded.success.catalog.tools).toHaveLength(65);
    expect(
      decoded.success.catalog.tools.find((tool) => tool.mcpName === "merge_diff"),
    ).toMatchObject({
      classification: "destructive",
      defaultPolicy: "require-approval",
    });
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps Maple bound to its captured dynamic OAuth authority and read-only catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/maple.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.status).toBe("reviewed-publishable");
    expect(decoded.success.endpoint).toBe("https://api.maple.dev/mcp");
    expect(decoded.success.oauthRegistrationMode).toBe("dynamic");
    expect(decoded.success.scopes).toEqual(["mcp:tools"]);
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "maple-oauth-v1",
      requestedScopes: ["mcp:tools"],
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://api.maple.dev/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://api.maple.dev/.well-known/oauth-protected-resource/mcp",
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://api.maple.dev",
      authorizationEndpoint: "https://api.maple.dev/oauth/authorize",
      tokenEndpoint: "https://api.maple.dev/oauth/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "not-supported",
      pkce: { method: "S256" },
      scopes: ["mcp:tools"],
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    expect(decoded.success.catalog.tools).toHaveLength(24);
    expect(
      decoded.success.catalog.tools.every(
        (tool) => tool.classification === "read" && tool.defaultPolicy === "allow",
      ),
    ).toBe(true);
    expect(decoded.success.catalog.tools.map((tool) => tool.mcpName)).not.toContain("run_sql");
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps Repliz bound to its slash-origin issuer and reviewed catalog without account-connect tools", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/repliz.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.endpoint).toBe("https://mcp.repliz.com/mcp");
    expect(decoded.success.scopes).toEqual([]);
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "repliz-oauth-v1",
      requestedScopes: [],
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://mcp.repliz.com/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://mcp.repliz.com/.well-known/oauth-protected-resource/mcp",
      identity: { kind: "opaque-connection" },
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://mcp.repliz.com/",
      authorizationEndpoint: "https://mcp.repliz.com/authorize",
      tokenEndpoint: "https://mcp.repliz.com/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "required",
      scopeAuthority: "registered-app-permissions",
      revocation: { kind: "none" },
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    const tools = decoded.success.catalog.tools;
    expect(tools).toHaveLength(73);
    expect(
      tools.filter((tool) =>
        /^repliz_(authorize|exchange|connect|reconnect)_|_(whatsapp|telegram)_session$|^repliz_send_telegram_password$/u.test(
          tool.mcpName,
        ),
      ),
    ).toEqual([]);
    expect(
      tools.every((tool) =>
        tool.classification === "read"
          ? tool.defaultPolicy === "allow"
          : tool.defaultPolicy === "require-approval",
      ),
    ).toBe(true);
    expect(tools.find((tool) => tool.mcpName === "repliz_delete_schedule")).toMatchObject({
      classification: "destructive",
      defaultPolicy: "require-approval",
    });
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps Tebar bound to its read-write OAuth authority and reviewed catalog without client-only upload tools", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/tebar.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.endpoint).toBe("https://api.tebar.app/mcp");
    expect(decoded.success.scopes).toEqual(["read", "write"]);
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "tebar-oauth-v1",
      requestedScopes: ["read", "write"],
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://api.tebar.app/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://api.tebar.app/.well-known/oauth-protected-resource/mcp",
      identity: { kind: "opaque-connection" },
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://api.tebar.app",
      authorizationEndpoint: "https://api.tebar.app/oauth/authorize",
      tokenEndpoint: "https://api.tebar.app/oauth/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "required",
      scopes: ["read", "write"],
      revocation: { kind: "none" },
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    const tools = decoded.success.catalog.tools;
    expect(tools).toHaveLength(33);
    expect(
      tools.filter((tool) =>
        [
          "save_chat_files",
          "open_media_upload",
          "create_upload_ticket",
          "create_upload_link",
        ].includes(tool.mcpName),
      ),
    ).toEqual([]);
    expect(
      tools.every((tool) =>
        tool.classification === "read"
          ? tool.defaultPolicy === "allow"
          : tool.defaultPolicy === "require-approval",
      ),
    ).toBe(true);
    for (const mcpName of ["create_post", "send_dm", "cancel_scheduled_post"]) {
      expect(tools.find((tool) => tool.mcpName === mcpName)).toMatchObject({
        classification: "destructive",
        defaultPolicy: "require-approval",
      });
    }
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps ElevenLabs bound to its CIMD OAuth authority and creative reviewed catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/elevenlabs.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.endpoint).toBe("https://api.elevenlabs.io/v1/mcp");
    expect(decoded.success.allowedHosts).toEqual(["api.elevenlabs.io"]);
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "elevenlabs-oauth-cimd-v1",
      clientRegistration: {
        kind: "cimd",
        clientIdMetadataDocumentUrl:
          "https://supernala.com/.well-known/oauth-client/elevenlabs.json",
      },
      resourceMetadataUrl: "https://api.elevenlabs.io/.well-known/oauth-protected-resource",
      identity: { kind: "opaque-connection" },
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://api.us.elevenlabs.io",
      resourceIdentity: "https://api.elevenlabs.io/v1/mcp",
      authorizationEndpoint: "https://elevenlabs.io/app/oauth/authorize",
      tokenEndpoint: "https://api.us.elevenlabs.io/v1/oauth/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "required",
      revocation: { endpoint: "https://api.us.elevenlabs.io/v1/oauth/revoke" },
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.scopes.filter((scope) => /^(convai|ads)_/.test(scope))).toEqual([]);
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    const tools = decoded.success.catalog.tools;
    expect(tools).toHaveLength(20);
    expect(
      tools.filter(
        (tool) =>
          tool.mcpName.startsWith("agents_") ||
          [
            "creative_create_asset_upload",
            "creative_finalize_asset_upload",
            "creative_execute_sandbox",
            "creative_show_flow_results",
            "get_more_tools",
          ].includes(tool.mcpName),
      ),
    ).toEqual([]);
    expect(
      tools.every((tool) =>
        tool.classification === "read"
          ? tool.defaultPolicy === "allow"
          : tool.defaultPolicy === "require-approval",
      ),
    ).toBe(true);
    for (const mcpName of [
      "creative_generate_speech",
      "creative_generate_video",
      "creative_design_voice",
    ]) {
      expect(tools.find((tool) => tool.mcpName === mcpName)).toMatchObject({
        classification: "write",
        defaultPolicy: "require-approval",
      });
    }
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps Google Maps bound to a raw x-goog-api-key header and its read-only catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/google-maps.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.id).toBe("supernala-public:supernala:google-maps@1.0.0");
    expect(decoded.success.endpoint).toBe("https://mapstools.googleapis.com/mcp");
    expect(decoded.success.allowedHosts).toEqual(["mapstools.googleapis.com"]);
    expect(decoded.success.runtime).toMatchObject({
      endpointRegistrationId: "google-maps-mcp-v1",
      providerRegistrationId: "google-maps-api-key-v1",
      transport: "streamable-http",
    });
    expect(decoded.success.scopes).toEqual([]);
    expect(decoded.success.providerDefinitionDigest).toBeUndefined();
    expect(decoded.success.oauthProviderDefinition).toBeUndefined();
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "api-key",
      providerRegistrationId: "google-maps-api-key-v1",
      identity: { kind: "opaque-connection", displayLabel: "Google Maps" },
      resources: { kind: "none" },
    });
    if (decoded.success.authStrategy?.profile !== "api-key") return;
    expect(decoded.success.authStrategy.fields).toMatchObject([
      { key: "api_key", label: "Google Maps API key", secret: true },
    ]);
    expect(decoded.success.authStrategy.delivery).toEqual([
      { kind: "header", field: "api_key", headerName: "x-goog-api-key", encoding: "raw" },
    ]);

    const tools = decoded.success.catalog.tools;
    expect(tools.map((tool) => tool.mcpName)).toEqual([
      "search_places",
      "lookup_weather",
      "compute_routes",
      "search_along_route",
      "resolve_names",
      "resolve_maps_urls",
    ]);
    expect(
      tools.every(
        (tool) =>
          tool.id === `google-maps.${tool.mcpName}` &&
          tool.classification === "read" &&
          tool.defaultPolicy === "allow",
      ),
    ).toBe(true);
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps Mayar bound to a raw Authorization key, an Environment header and its catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/mayar.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.id).toBe("supernala-public:supernala:mayar@1.0.2");
    expect(decoded.success.endpoint).toBe("https://mcp.mayar.id/mcp");
    expect(decoded.success.allowedHosts).toEqual(["mcp.mayar.id"]);
    expect(decoded.success.scopes).toEqual([]);
    expect(decoded.success.oauthProviderDefinition).toBeUndefined();
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "api-key",
      providerRegistrationId: "mayar-api-key-v1",
      identity: { kind: "opaque-connection", displayLabel: "Mayar" },
      resources: { kind: "none" },
    });
    if (decoded.success.authStrategy?.profile !== "api-key") return;
    // The key is secret; the environment is a plain choice the Owner picks from Mayar's two
    // accepted values, so a typo can no longer reach Mayar as an unknown Environment header.
    expect(decoded.success.authStrategy.fields).toMatchObject([
      { key: "api_key", label: "Mayar API key", secret: true },
      {
        key: "environment",
        label: "Environment",
        secret: false,
        minimumLength: 7,
        maximumLength: 10,
        options: ["production", "sandbox"],
        defaultOption: "production",
      },
    ]);
    expect(decoded.success.authStrategy.delivery).toEqual([
      { kind: "header", field: "api_key", headerName: "authorization", encoding: "raw" },
      { kind: "header", field: "environment", headerName: "environment", encoding: "raw" },
    ]);

    const tools = decoded.success.catalog.tools;
    expect(tools).toHaveLength(15);
    expect(tools.every((tool) => tool.id === `mayar.${tool.mcpName}`)).toBe(true);
    // Only tools with no write action run without asking.
    expect(
      tools.filter((tool) => tool.defaultPolicy === "allow").map((tool) => tool.mcpName),
    ).toEqual(["account", "transaction", "search_docs"]);
    expect(
      tools.every((tool) =>
        tool.defaultPolicy === "allow"
          ? tool.classification === "read"
          : tool.classification === "write" && tool.defaultPolicy === "require-approval",
      ),
    ).toBe(true);
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
  });

  it("keeps Supernala Social bound to its first-party social scope and complete catalog, flag-gated tools included", async () => {
    const value: unknown = JSON.parse(
      await readFile("plugins/remotes/supernala-social.json", "utf8"),
    );
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.endpoint).toBe("https://social.supernala.com/mcp");
    expect(decoded.success.allowedHosts).toEqual(["social.supernala.com"]);
    expect(decoded.success.scopes).toEqual(["social"]);
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "supernala-social-oauth-v1",
      requestedScopes: ["social"],
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://social.supernala.com/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://social.supernala.com/.well-known/oauth-protected-resource/mcp",
      identity: { kind: "opaque-connection" },
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://social.supernala.com",
      authorizationEndpoint: "https://social.supernala.com/oauth/authorize",
      tokenEndpoint: "https://social.supernala.com/oauth/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "not-supported",
      scopes: ["social"],
      revocation: {
        kind: "standard-form-post",
        endpoint: "https://social.supernala.com/oauth/revoke",
        token: "refresh-token",
      },
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    const tools = decoded.success.catalog.tools;
    expect(tools.map((tool) => tool.mcpName)).toEqual([
      "list_workspaces",
      "list_accounts",
      "list_posts",
      "publish_post",
      "cancel_scheduled_post",
      "list_comments",
      "read_comment_thread",
      "moderate_comment",
      "get_analytics",
      "list_conversations",
      "read_conversation",
      "reply_to_conversation",
      "list_activity",
    ]);
    expect(
      tools.every((tool) =>
        tool.classification === "read"
          ? tool.defaultPolicy === "allow"
          : tool.defaultPolicy === "require-approval",
      ),
    ).toBe(true);
    // Unknown arguments such as a camelCase workspaceId are refused before dispatch.
    expect(
      tools.every(
        (tool) =>
          (tool.inputSchema as { additionalProperties?: unknown }).additionalProperties === false,
      ),
    ).toBe(true);
    expect(
      tools.filter((tool) => tool.classification !== "read").map((tool) => tool.mcpName),
    ).toEqual([
      "publish_post",
      "cancel_scheduled_post",
      "moderate_comment",
      "reply_to_conversation",
    ]);
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps Cloudflare bound to its captured dynamic OAuth authority and code-mode catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/cloudflare.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.status).toBe("reviewed-publishable");
    expect(decoded.success.endpoint).toBe("https://mcp.cloudflare.com/mcp");
    expect(decoded.success.oauthRegistrationMode).toBe("dynamic");
    expect(decoded.success.scopes).toHaveLength(62);
    expect(decoded.success.scopes).toEqual(
      expect.arrayContaining(["account:read", "offline_access", "user:read"]),
    );
    expect(decoded.success.scopes).not.toContain("zone.write");
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "cloudflare-oauth-v2",
      requestedScopes: decoded.success.scopes,
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://mcp.cloudflare.com/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://mcp.cloudflare.com/.well-known/oauth-protected-resource/mcp",
      identity: {
        kind: "mcp-tool",
        operation: { endpoint: "https://mcp.cloudflare.com/mcp", toolName: "whoami" },
        subjectPath: ["id"],
        subjectStability: "stable",
      },
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://mcp.cloudflare.com",
      authorizationEndpoint: "https://mcp.cloudflare.com/authorize",
      tokenEndpoint: "https://mcp.cloudflare.com/token",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "required",
      pkce: { method: "S256" },
      scopes: decoded.success.scopes,
      // Cloudflare's consent lets the Owner remove scopes; 1.0.1 records the narrowed grant
      // instead of failing the connection, and still refuses a scope it never requested.
      tokens: {
        grantedScopes: { whenPresent: "requested-subset", whenOmitted: "requested-scopes" },
      },
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    expect(
      decoded.success.catalog.tools.map((tool) => [
        tool.mcpName,
        tool.classification,
        tool.defaultPolicy,
      ]),
    ).toEqual([
      ["docs", "read", "allow"],
      ["search", "read", "allow"],
      ["execute", "destructive", "require-approval"],
      ["whoami", "read", "allow"],
    ]);
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  it("keeps PostHog bound to its captured dynamic OAuth authority and CLI-mode catalog", async () => {
    const value: unknown = JSON.parse(await readFile("plugins/remotes/posthog.json", "utf8"));
    const decoded = validateManagedRemotePluginRelease(value, "authoring");
    expect(Result.isSuccess(decoded)).toBe(true);
    if (Result.isFailure(decoded)) return;

    expect(decoded.success.status).toBe("reviewed-publishable");
    expect(decoded.success.endpoint).toBe("https://mcp.posthog.com/mcp?mode=cli");
    expect(decoded.success.allowedHosts).toEqual(["mcp.posthog.com"]);
    expect(decoded.success.oauthRegistrationMode).toBe("dynamic");
    expect(decoded.success.scopes).toHaveLength(42);
    expect(decoded.success.scopes).toEqual(
      expect.arrayContaining(["email", "feature_flag:write", "openid", "query:read"]),
    );
    for (const excluded of [
      "access_control:write",
      "billing:write",
      "hog_flow:write",
      "hog_function:write",
      "organization:write",
      "person:write",
      "project:write",
    ]) {
      expect(decoded.success.scopes).not.toContain(excluded);
    }
    expect(decoded.success.authStrategy).toMatchObject({
      profile: "mcp-oauth",
      providerRegistrationId: "posthog-oauth-v1",
      requestedScopes: decoded.success.scopes,
      clientRegistration: {
        kind: "dynamic",
        authorizationServerMetadataUrl:
          "https://oauth.posthog.com/.well-known/oauth-authorization-server",
      },
      resourceMetadataUrl: "https://mcp.posthog.com/.well-known/oauth-protected-resource/mcp",
      identity: {
        kind: "oidc-userinfo",
        endpoint: "https://oauth.posthog.com/oauth/userinfo/",
        subjectPath: ["sub"],
        displayLabelPath: ["email"],
        subjectStability: "stable",
      },
    });
    expect(decoded.success.oauthProviderDefinition).toMatchObject({
      issuer: "https://oauth.posthog.com",
      resourceIdentity: "https://mcp.posthog.com/mcp",
      authorizationEndpoint: "https://oauth.posthog.com/oauth/authorize/",
      tokenEndpoint: "https://oauth.posthog.com/oauth/token/",
      tokenEndpointAuthMethod: "none",
      authorizationResponseIssuer: "not-supported",
      pkce: { method: "S256" },
      scopes: decoded.success.scopes,
      tokens: { expiresIn: { required: true, minimumSeconds: 1, maximumSeconds: 604_800 } },
    });
    if (decoded.success.oauthProviderDefinition === undefined) return;
    expect(decoded.success.providerDefinitionDigest).toBe(
      await digestPluginOAuthProviderDefinition(decoded.success.oauthProviderDefinition),
    );
    expect(
      decoded.success.catalog.tools.map((tool) => [
        tool.mcpName,
        tool.classification,
        tool.defaultPolicy,
      ]),
    ).toEqual([["exec", "destructive", "require-approval"]]);
    expect(decoded.success.catalog.tools[0]?.inputSchema).toMatchObject({
      type: "object",
      required: ["command", "context", "llm_model"],
      properties: { command: { type: "string" } },
    });
    expect(decoded.success.catalog.digest).toBe(
      await digestPluginBytes(
        new TextEncoder().encode(
          canonicalPluginJson({
            schemaVersion: decoded.success.catalog.schemaVersion,
            tools: decoded.success.catalog.tools,
          }),
        ),
      ),
    );
    expect(
      Result.isSuccess(validateManagedRemotePluginRelease(decoded.success, "publication")),
    ).toBe(true);
  });

  for (const name of ["notion", "resend"]) {
    it(`pins ${name} provider authority and rejects host, ownership, and scope drift`, async () => {
      const value: unknown = JSON.parse(await readFile(`plugins/remotes/${name}.json`, "utf8"));
      const decoded = validateManagedRemotePluginRelease(value, "authoring");
      expect(Result.isSuccess(decoded)).toBe(true);
      if (Result.isFailure(decoded)) return;
      const remote = decoded.success;
      if (
        remote.authStrategy === undefined ||
        remote.authStrategy.profile !== "mcp-oauth" ||
        remote.oauthProviderDefinition === undefined
      ) {
        throw new Error(`${name}-oauth-authority-missing`);
      }
      const remoteJson = Schema.decodeUnknownSync(Schema.JsonObject)(
        JSON.parse(JSON.stringify(remote)),
      );
      const authStrategyJson = Schema.decodeUnknownSync(Schema.JsonObject)(remoteJson.authStrategy);

      expect(await digestPluginOAuthProviderDefinition(remote.oauthProviderDefinition)).toBe(
        remote.authStrategy.providerDefinitionDigest,
      );
      expect(
        validateManagedRemotePluginRelease(
          { ...remoteJson, endpoint: "https://authority-drift.example/mcp" },
          "authoring",
        ),
      ).toEqual(Result.fail("remote-endpoint-authority-mismatch"));
      expect(
        validateManagedRemotePluginRelease(
          {
            ...remoteJson,
            authStrategy: {
              ...authStrategyJson,
              providerRegistrationId: `${name}-different-owner`,
            },
          },
          "authoring",
        ),
      ).toEqual(Result.fail("remote-auth-provider-registration-mismatch"));
      expect(
        validateManagedRemotePluginRelease(
          { ...remoteJson, scopes: [...remote.scopes, "full_access"] },
          "authoring",
        ),
      ).toEqual(Result.fail("remote-auth-oauth-authority-mismatch"));
    });
  }
});
