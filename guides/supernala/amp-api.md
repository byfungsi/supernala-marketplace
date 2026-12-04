---
plugin: supernala-public:supernala:amp-api
revision: 1
---

# Set up Amp with an access token

This connects your Amp account with a personal access token, so Bots can list your Amp threads, check whether an agent is still working, read a thread's messages, start a thread in one of your projects and send follow-up messages. It takes about 2 minutes.

Threads that Bots start or message run as you, with your access, credentials and Amp credits. Bots ask before starting a thread or sending a message. To let them go ahead without asking, set those tools to **Allow** under **Bot access** after setup.

## Create your token

1. Open [Amp access tokens](https://ampcode.com/settings/access-tokens) and create a new token.
2. Name it `Supernala`.
3. Select the scopes `amp.api:threads.meta:read` and `amp.api:threads.contents:read`. To let Bots start threads and send messages, also select `amp.api:threads:write`.
4. To keep Bots to one workspace, scope the token to that workspace. Otherwise it covers your personal threads and every workspace you belong to.
5. Create the token and copy it. Amp shows it only once.

## In Supernala

1. Open **Marketplace → Apps → Amp** and click **Install**.
2. Paste the token and click **Save API key**. Supernala checks it with Amp before saving. The token is encrypted; Bots never see it.
3. Under **Bot access**, choose which Bots can use Amp and click **Save changes**.

To start a thread, tell the Bot which project to use, by its ID or as `namespace/name`.

## What Bots can't do

Bots can't delete or archive threads, manage workspace members, groups, entitlements or model provider keys, read workspace analytics, or post to threads someone else owns. Those need a workspace admin's machine-to-machine application, which this app doesn't use.

## If something goes wrong

- **"The service didn't accept these details"**: the token is wrong, expired, revoked or disabled. Create a new one and save it.
- **A request is refused with a missing scope**: the token lacks the scope the tool needs. Create a token with the scopes above and save it.
- **A thread or project isn't found**: the token is scoped to a different workspace, or your workspace admin turned off **Allow Personal Access Tokens**.
- **Your workspace uses its own Amp domain**: this app talks to `ampcode.com` only, so it can't reach a workspace that requires a custom domain.
