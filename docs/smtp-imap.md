# Email (IMAP & SMTP) (`smtp-imap`)

`plugins/smtp-imap/` connects any mailbox that allows IMAP and SMTP sign-in with a password, usually an app password: Fastmail, iCloud Mail, Zoho, Yahoo, AOL, cPanel and self-hosted mail. Outlook and Microsoft 365 need OAuth and are not supported; Gmail has its own app.

## How it runs

The app is a managed OpenAPI app, but its API is not a provider's: it is Supernala's own **mail adapter**, served inside the application Worker at the reserved origin `https://mail.adapter.supernala.invalid` (`.invalid` never resolves, RFC 6761). The application routes that host to the adapter, which signs in to the Owner's IMAP and SMTP servers over TLS with Cloudflare TCP sockets for each call and keeps nothing. Plugin Host Sandboxes cannot open TCP sockets, so a packaged MCP server could not do this. The application's design is `docs/plans/mail-app.md` in the application repository.

`openapi.json` is first-party: it describes the adapter's routes exactly. The adapter validates every input again.

## Credentials

Five fields: email address, username, app password, IMAP server and SMTP server (`host:port`). The Basic scheme carries username and password; the address and both servers travel as companion `apiKey` header schemes (`x-mail-address`, `x-mail-imap-server`, `x-mail-smtp-server`) named in the same security requirement. Setup is checked at `GET /v1/account`, which signs in to both servers. Ports: IMAP 993 (TLS) or 143 (STARTTLS); SMTP 465 (TLS), 587 or 2525 (STARTTLS).

## Tools

Reads (allow): check the account, list folders (roles from RFC 6154 special-use, optional counts), search a folder newest first (ids are `UIDVALIDITY.UID`, paged with `beforeId`), read a message (text capped, attachments described; never marks it read).

Writes: mark read or flagged (allow); send or reply in thread (ask; saves a copy to Sent, sets threading headers, marks the original answered); move to another folder (ask; nothing is deleted permanently).

## Behaviour

`behaviors/supernala/smtp-imap.json`: a default Watch reads new inbox mail on the hourly checkpoint and each new message through `mail.get_message`, which becomes an `email` observation. There is no push (IMAP IDLE). 401 asks the Owner to reconnect; 404 and 409 (a stale id) are facts; 424, 502 and 504 on reads retry.

## Known limits

- Password sign-in only; no OAuth or XOAUTH2.
- No attachment upload or download, folder creation or permanent delete.
- New mail is found hourly, not pushed.

## Release prerequisites

- The application release with the in-Worker mail adapter (`withPluginMailAdapter`).
- A credential-free provider registration `mail-imap-smtp-v1` in production, like `amp-api-v1` (provider `supernala/smtp-imap`, resource identity `https://mail.adapter.supernala.invalid`).
- Live mailbox acceptance is pending until an Owner connects a real mailbox.
