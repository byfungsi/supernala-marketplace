import { mkdtemp, readFile, rm } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { DatabaseSync } from "node:sqlite";
import { Result, Schema } from "effect";
import { expect, it } from "vitest";
import type { D1BatchTransport, D1Statement } from "./cloudflare-adapters.js";
import { Phase1D1PublicationAdapter } from "./phase1-d1-publication-adapter.js";
import { buildPluginOpenApiReleaseBundle } from "./plugin-openapi-release-bundle.js";
import { PluginSha256 } from "./plugin-contract.js";
import { releaseReviewFile, ReleaseReview } from "./release-bundle.js";
import { PluginReleaseIdentity } from "./release-machine.js";

// This review is published, so it stays bound to the shared release inputs of its day (main at
// e4faaad). Credential field options changed those inputs later; rebuilding from today's sources
// against that pinned digest proves the current compiler still yields what was reviewed.
const publishedSharedInputDigest = PluginSha256.make(
  "826858061f9b3584561dfea74ac2aa86b44dc42051d25099b9bd9545a1e5e32f",
);

const readReview = async () =>
  Schema.decodeUnknownSync(ReleaseReview, { onExcessProperty: "error" })(
    JSON.parse(
      await readFile(
        releaseReviewFile(
          PluginReleaseIdentity.make({
            marketplaceId: "supernala-public",
            publisherNamespace: "supernala",
            pluginSlug: "smtp-imap",
            semanticVersion: "1.0.0",
          }),
        ),
        "utf8",
      ),
    ),
  );

/** Runs D1 batches on SQLite with the application's exact schema and triggers. */
class SqliteTransport implements D1BatchTransport {
  failure: string | null = null;
  constructor(readonly database: DatabaseSync) {}
  async batch(statements: ReadonlyArray<D1Statement>) {
    this.database.exec("BEGIN IMMEDIATE");
    try {
      const results = statements.map((statement, index) => {
        try {
          const result = this.database.prepare(statement.sql).run(...statement.params);
          return { changes: Number(result.changes) };
        } catch (cause) {
          this.failure = `statement ${index}: ${cause instanceof Error ? cause.message : "failed"}`;
          throw cause;
        }
      });
      this.database.exec("COMMIT");
      return Result.succeed(results);
    } catch {
      this.database.exec("ROLLBACK");
      return Result.fail("sqlite-batch-failed");
    }
  }
  async query(statement: D1Statement) {
    return Result.succeed(
      this.database
        .prepare(statement.sql)
        .all(...statement.params)
        .map((row) => Schema.decodeUnknownSync(Schema.JsonObject)(row)),
    );
  }
}

it("stages and finalizes against the vendored application schema", async () => {
  const outputDirectory = await mkdtemp(path.join(os.tmpdir(), "smtp-imap-staging-"));
  const database = new DatabaseSync(":memory:");
  try {
    database.exec("PRAGMA foreign_keys = ON");
    database.exec(await readFile("vendor/supernala-application-schema/schema.sql", "utf8"));
    database.exec(`INSERT INTO plugin_marketplaces
      (marketplace_id, name, visibility, trust_class, status, created_at, updated_at)
      VALUES ('supernala-public', 'Supernala Marketplace', 'public', 'supernala-curated',
        'active', 0, 0)`);
    // OpenAPI releases need their credential-free registration provisioned first, as production has.
    database.exec(`INSERT INTO provider_registrations
      (provider_registration_id, provider, resource_identity, registration_mode,
       authorization_metadata_url, callback_url, approved_scopes_json, source, status, revision,
       created_at, updated_at)
      VALUES ('mail-imap-smtp-v1', 'supernala/smtp-imap', 'https://mail.adapter.supernala.invalid',
        'dynamic', 'https://mail.adapter.supernala.invalid', 'https://mail.adapter.supernala.invalid',
        '[]', 'platform', 'active', 1, 0, 0)`);
    const candidate = await buildPluginOpenApiReleaseBundle({
      sourceDirectory: "plugins/smtp-imap",
      outputDirectory,
      sharedInputDigest: publishedSharedInputDigest,
      mergeCommit: "a".repeat(40),
      releaseOrdinal: 1,
      review: await readReview(),
      previousPublished: null,
    });
    if (Result.isFailure(candidate)) throw new Error(candidate.failure);
    const transport = new SqliteTransport(database);
    const adapter = new Phase1D1PublicationAdapter(transport);
    expect({ staged: await adapter.stage(candidate.success), failure: transport.failure }).toEqual({
      staged: Result.succeed(undefined),
      failure: null,
    });
    const finalized = await adapter.finalize(candidate.success);
    expect({ finalized: Result.isSuccess(finalized), failure: transport.failure }).toEqual({
      finalized: true,
      failure: null,
    });
    expect(
      database
        .prepare(
          "SELECT status, allowed_hosts_json FROM plugin_versions WHERE plugin_version_id = ?",
        )
        .all("supernala-public:supernala:smtp-imap@1.0.0"),
    ).toEqual([{ status: "published", allowed_hosts_json: '["mail.adapter.supernala.invalid"]' }]);
  } finally {
    database.close();
    await rm(outputDirectory, { recursive: true, force: true });
  }
});

it("binds the Email (IMAP & SMTP) review to the in-Worker mail adapter origin", async () => {
  const review = await readReview();
  const outputDirectory = await mkdtemp(path.join(os.tmpdir(), "smtp-imap-release-"));
  try {
    const built = await buildPluginOpenApiReleaseBundle({
      sourceDirectory: "plugins/smtp-imap",
      outputDirectory,
      sharedInputDigest: publishedSharedInputDigest,
      mergeCommit: "a".repeat(40),
      releaseOrdinal: 1,
      review,
      previousPublished: null,
    });
    if (Result.isFailure(built)) throw new Error(built.failure);
    const { version, authStrategy } = built.success;
    // The origin is answered inside the application Worker and never resolves on the internet.
    expect(version.allowedHosts).toEqual(["mail.adapter.supernala.invalid"]);
    expect(authStrategy).toMatchObject({
      profile: "api-key",
      providerRegistrationId: "mail-imap-smtp-v1",
      delivery: [
        { kind: "basic", usernameField: "username", passwordField: "password" },
        { kind: "header", field: "email", headerName: "x-mail-address" },
        { kind: "header", field: "imap_server", headerName: "x-mail-imap-server" },
        { kind: "header", field: "smtp_server", headerName: "x-mail-smtp-server" },
      ],
      verification: { endpoint: "https://mail.adapter.supernala.invalid/v1/account" },
    });
    const tools = version.catalog.tools;
    expect(tools.map((tool) => tool.id).toSorted()).toEqual([
      "mail.get_account",
      "mail.get_message",
      "mail.list_folders",
      "mail.move_message",
      "mail.search_messages",
      "mail.send_message",
      "mail.set_flags",
    ]);
    // Sending and moving ask first; nothing is destructive because nothing is deleted.
    expect(
      tools.filter((tool) => tool.defaultPolicy === "require-approval").map((tool) => tool.id),
    ).toEqual(["mail.move_message", "mail.send_message"]);
    expect(tools.some((tool) => tool.classification === "destructive")).toBe(false);
  } finally {
    await rm(outputDirectory, { recursive: true });
  }
});
