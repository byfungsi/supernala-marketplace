# Amp External API connection (`amp-api`)

`plugins/amp-api/` connects Amp with the Owner's own personal access token (`Authorization: Bearer`), checked at `GET https://ampcode.com/api/v2/actor` during setup.

## Source

`openapi.json` is a reviewed local selection derived from Amp's official `https://ampcode.com/api/v2/openapi.json` (v2, about 400 KB, 55 operations). Amp offers three schemes: machine-to-machine client credentials (`v2.OAuth2AppAuth`), Sign in with Amp OAuth (not generally available) and a personal access token (`v2.PersonalAccessToken`, HTTP bearer). The compiler supports one header or bearer key, so the selection keeps exactly the 6 operations that accept a personal access token, with authentication normalized to that bearer token. Responses are dropped (the compiler does not use them), the `Content-Type` header parameters are removed (the runtime sends JSON bodies itself), the `project` `anyOf` of two strings becomes a string, and `format`, `pattern`, `title` and `example` are removed. Amp validates every request, so loosened shapes cannot widen what Amp accepts. Descriptions are rewritten under the 1,000-character tool limit to describe personal-token behaviour only.

Excluded because they need client credentials or Sign in with Amp: workspace thread listing and change streams, thread deletion and usage, members, projects and repository search, groups, entitlements, model provider keys, analytics and inference.

## Tools

Reads (allow): the connected actor and token scopes, the Owner's threads, one thread's metadata and agent state, and a thread's messages.

Writes (allow, at the Owner's request): start a thread in a project, and send a follow-up message (optionally steering a running turn). Both start agent work that runs as the Owner with their access, credentials and Amp credits; the Owner can set them to ask each time or block under Bot access.

## Known limits

- Only `ampcode.com`. Workspaces that require a custom domain (`https://<workspace>.ampcode.app/api/v2`) cannot be reached, because a published release has one fixed origin.
- No tool lists projects with a personal access token; the Owner names the project.

## Release prerequisites

- A credential-free provider registration `amp-api-v1` in production.
- Live token acceptance is pending until an Owner connects a real token.
