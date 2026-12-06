---
plugin: supernala-public:supernala:mayar
revision: 1
---

# Set up Mayar

Mayar lets your Bots work with your Mayar store: check your balance and transactions, create invoices, payment requests, payment links and QRIS codes, manage products, customers, memberships, credit wallets and coupons, read reviews, verify license keys and look things up in Mayar's documentation.

Bots read your account, transactions and Mayar's docs without asking. Anything that can create, change, close or cancel something in Mayar, such as an invoice, a product, a membership or a credit balance, asks you first. You can change this for each tool after you install.

You connect with your own Mayar API key. It takes about 2 minutes.

## What you need

- A Mayar account. Use a sandbox account first if you want to try Bots without real payments.

## 1. Create an API key

1. Sign in to Mayar and open [Integration → API Keys](https://web.mayar.id/api-keys).
2. Create a key, or copy an existing one.
3. Keep the key private: anyone with it can create payments and read your customers and transactions.

A production key only works with **production**, and a sandbox key only works with **sandbox**.

## In Supernala

1. Open **Marketplace → Apps → Mayar** and click **Install**.
2. Paste the key into **Mayar API key**.
3. Type `production` or `sandbox` into **Environment**, matching where the key comes from.
4. Click **Save API key**. The key is encrypted in your Workspace; Bots never see it.
5. Choose which Bots can use Mayar and click **Save changes**.

Try asking a Bot: "What's my Mayar balance and how many transactions did I get this week?", or "Create a Mayar invoice for Budi (budi@example.com) for 2 design sessions at Rp 500,000 each."

## What it costs

Supernala doesn't charge for Mayar calls. Mayar's usual fees for payments your customers make follow your Mayar plan.

## If something goes wrong

- **A call says the API key is invalid or unauthorized**: check that the key matches the environment (a sandbox key with `sandbox`, a production key with `production`), then paste the whole key again.
- **A call says the Environment header is unknown**: type exactly `production` or `sandbox`.
- **A sandbox call fails with a server error**: Mayar's sandbox is sometimes unavailable; try again later or use production.
- **You want to stop access**: remove the Bot's access or uninstall Mayar in Supernala, and delete the key under Integration → API Keys in Mayar.
