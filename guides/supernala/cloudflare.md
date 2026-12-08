---
plugin: supernala-public:supernala:cloudflare
revision: 2
---

# Set up Cloudflare

Cloudflare lets your Bots read and change your Cloudflare account through the Cloudflare API, such as DNS, Workers and analytics. Running a change asks for your approval. You sign in with Cloudflare, so there are no keys to create.

## In Supernala

1. Open **Marketplace → Apps → Cloudflare** and click **Install**.
2. Click **Connect account**, sign in to Cloudflare, choose the account and keep **Requested scopes** selected so your Bots can use everything Cloudflare offers here. If you remove permissions, the account still connects, but your Bots can't do what those permissions cover.
3. Choose which Bots can use Cloudflare and click **Save changes**.

## If something goes wrong

- **Permission errors**: your Cloudflare user needs a role that allows the action, the account must be the one you chose at sign-in, and you must not have removed that permission when you signed in. To give it back, connect again with **Requested scopes**.
- **Asked to reconnect**: Cloudflare ended the sign-in. Connect again.
