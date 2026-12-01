import { readFile } from "node:fs/promises";
import { expect, it } from "@effect/vitest";
import { Result } from "effect";
import { canonicalPluginJson, digestPluginBytes } from "./plugin-contract.js";
import { validateManagedRemotePluginRelease } from "./remote-release.js";

it("prepares the captured Notion catalog with reads, approved writes, and exact digest", async () => {
  const source = JSON.parse(await readFile("plugins/remotes/notion.json", "utf8"));
  const parsed = validateManagedRemotePluginRelease(source, "authoring");
  expect(Result.isSuccess(parsed)).toBe(true);
  if (Result.isFailure(parsed)) return;

  const release = parsed.success;
  const index = JSON.parse(await readFile("releases/index.json", "utf8"));
  const indexEntry = index.plugins.find(
    (plugin: { sourceDirectory: string }) =>
      plugin.sourceDirectory === "plugins/remotes/notion.json",
  );
  expect(indexEntry).toMatchObject({
    publicationEligible: release.status === "reviewed-publishable",
    reason: expect.stringContaining("independent source and authority review approved"),
  });
  expect(release.id).toBe("supernala-public:supernala:notion@1.0.4");
  expect(release.status).toBe("reviewed-publishable");
  expect(release.catalog.tools.map((tool) => [tool.mcpName, tool.classification])).toEqual([
    ["notion-get-tool-access", "read"],
    ["notion-fetch", "read"],
    ["notion-search", "read"],
    ["notion-query-data-sources", "read"],
    ["notion-get-comments", "read"],
    ["notion-get-teams", "read"],
    ["notion-get-users", "read"],
    ["notion-create-pages", "write"],
    ["notion-create-database", "write"],
    ["notion-create-comment", "write"],
    ["notion-duplicate-page", "write"],
    ["notion-update-page", "destructive"],
    ["notion-update-data-source", "destructive"],
    ["notion-move-pages", "destructive"],
  ]);
  for (const tool of release.catalog.tools) {
    expect(tool.defaultPolicy).toBe(tool.classification === "read" ? "allow" : "require-approval");
  }
  expect(
    release.catalog.tools.find((tool) => tool.mcpName === "notion-update-page")?.inputSchema,
  ).toMatchObject({
    required: ["page_id", "command"],
    properties: { properties: { type: "object", propertyNames: { type: "string" } } },
  });
  expect(
    release.catalog.tools.find((tool) => tool.mcpName === "notion-create-pages")?.inputSchema,
  ).toMatchObject({ required: ["pages"], properties: { parent: { anyOf: expect.any(Array) } } });
  expect(
    release.catalog.tools.find((tool) => tool.mcpName === "notion-search")?.inputSchema,
  ).toMatchObject({
    required: ["query"],
    additionalProperties: {},
    properties: {
      query: { type: "string" },
      query_type: { type: "string" },
      filters: { type: "object" },
      page_size: { type: "integer" },
    },
  });
  expect(
    release.catalog.tools.find((tool) => tool.mcpName === "notion-get-tool-access")?.inputSchema,
  ).toMatchObject({ properties: { tool_names: { type: "array" } } });
  expect(release.catalog.digest).toBe(
    await digestPluginBytes(
      new TextEncoder().encode(
        canonicalPluginJson({
          schemaVersion: release.catalog.schemaVersion,
          tools: release.catalog.tools,
        }),
      ),
    ),
  );
  expect(Result.isSuccess(validateManagedRemotePluginRelease(source, "publication"))).toBe(true);
});
