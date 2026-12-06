import { mkdtemp, readFile, rm } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { Result, Schema } from "effect";
import { expect, it } from "vitest";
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

it("binds the Amp review and offers thread reads and writes without deletes", async () => {
  const review = Schema.decodeUnknownSync(ReleaseReview, { onExcessProperty: "error" })(
    JSON.parse(
      await readFile(
        releaseReviewFile(
          PluginReleaseIdentity.make({
            marketplaceId: "supernala-public",
            publisherNamespace: "supernala",
            pluginSlug: "amp-api",
            semanticVersion: "1.0.0",
          }),
        ),
        "utf8",
      ),
    ),
  );
  const outputDirectory = await mkdtemp(path.join(os.tmpdir(), "amp-api-release-"));
  try {
    const built = await buildPluginOpenApiReleaseBundle({
      sourceDirectory: "plugins/amp-api",
      outputDirectory,
      sharedInputDigest: publishedSharedInputDigest,
      mergeCommit: "a".repeat(40),
      releaseOrdinal: 1,
      review,
      previousPublished: null,
    });
    if (Result.isFailure(built)) throw new Error(built.failure);
    const { version } = built.success;
    expect(version.allowedHosts).toEqual(["ampcode.com"]);
    const tools = version.catalog.tools;
    expect(tools.map((tool) => tool.id).toSorted()).toEqual([
      "amp.create_thread",
      "amp.get_actor",
      "amp.get_thread",
      "amp.list_thread_messages",
      "amp.list_threads",
      "amp.post_thread_message",
    ]);
    // Writes default to allow at the Owner's request; nothing destructive is offered.
    const writes = tools.filter((tool) => tool.classification === "write");
    expect(writes.map((tool) => tool.id).toSorted()).toEqual([
      "amp.create_thread",
      "amp.post_thread_message",
    ]);
    expect(tools.every((tool) => tool.defaultPolicy === "allow")).toBe(true);
    expect(tools.some((tool) => tool.classification === "destructive")).toBe(false);
  } finally {
    await rm(outputDirectory, { recursive: true });
  }
});
