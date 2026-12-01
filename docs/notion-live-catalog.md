# Notion catalog publication candidate

`plugins/remotes/notion.json` prepares version `1.0.4` from an owner-consented OAuth
`tools/list` capture taken on 2026-12-01. The capture advertised 77 tools; this
release selects 14 and copies only their input schemas exactly. The full capture
remains outside this repository. The selected schemas were checked for embedded URLs
and email addresses; they contain only the public JSON Schema specification URL and
Notion's own example page URL in a property description.

| Tool                                                                                                                                                  | Classification | Default policy   |
| ----------------------------------------------------------------------------------------------------------------------------------------------------- | -------------- | ---------------- |
| `notion-get-tool-access`, `notion-fetch`, `notion-search`, `notion-query-data-sources`, `notion-get-comments`, `notion-get-teams`, `notion-get-users` | read           | allow            |
| `notion-create-pages`, `notion-create-database`, `notion-create-comment`, `notion-duplicate-page`                                                     | write          | require-approval |
| `notion-update-page`, `notion-update-data-source`, `notion-move-pages`                                                                                | destructive    | require-approval |

Classifications follow Notion's annotations: every selected read declares
`readOnlyHint: true`, and update-page, update-data-source and move-pages declare
`destructiveHint: true`. Delete, restore, version restore, agent session, calendar,
skill, sidebar, favourite and setup tools are omitted. All policies remain subject to
the application's independent grants and runtime restrictions.

## Application dependency

The create-pages, update-page, create-comment, query-data-sources,
update-data-source and move-pages schemas use `anyOf`, `allOf` and `propertyNames`.
`1.0.3` omitted the write tools because the application's tool argument validator
rejected those keywords. Application commit `d00ac262a` (byfungsi/supernala) adds
them, with tests against the exact create-pages and update-page schemas. **Publish
`1.0.4` only after that application change is deployed to production**; before
then, every argument that reaches one of those keywords fails as
`tool-input-invalid`.

The live read schemas use `additionalProperties: {}` at the root, permitting extra
keys in the application's validator. In `reviewed-subset` mode the application
accepts later provider description and schema drift, checks arguments against these
reviewed schemas, and refuses a reviewed read tool that becomes destructive.

## Evidence and remaining gates

`notion-fetch` with `{"id":"self"}` returned `self.workspace` and `self.user` on
2026-12-01, so the identity operation still holds. Write tools have not been invoked
through the application; end-to-end invocation and production acceptance remain
pending. There is no claim of live publication, Store visibility, or installation.
The credential-free `fixtures/remotes/notion-1.0.2.json` is the exact `ac61760`
baseline declaration, retained only for historical publication-adapter regression
coverage.

After a separately approved publication, upgrading an existing installation revokes
its active agent grants and disconnects its connections in the application. Owners
must reconnect Notion and regrant the selected tools.

For the full offline gate run `pnpm check`. Before any commit or publication approval
run `pnpm marketplace public-safety`; independently inspect exact Git history as
required by `SECURITY.md`.
