---
plugin: supernala-public:supernala:smtp-imap
revision: 1
---

# Set up Email (IMAP & SMTP)

This connects any mailbox that allows IMAP and SMTP sign-in, such as Fastmail, iCloud Mail, Zoho Mail, Yahoo Mail or a mailbox on your own domain, so Bots can search and read your mail, send and reply in the same thread, mark messages read or flagged, and move them between folders. It takes about 5 minutes.

Bots ask before sending a message or moving one. Reading a message never marks it read. Once connected, a Bot checks your inbox for new mail about once an hour; you can pause or end that Watch at any time.

## Before you start

- Most providers need an **app password** for mail apps: a separate password that only works for mail. It usually requires two-step verification on your account first.
- Mail on Outlook.com, Hotmail or Microsoft 365 can't be connected: Microsoft turned off password sign-in for mail apps. For Gmail, use the **Gmail** app instead.
- Proton Mail needs its Bridge app on your own computer, so it can't be connected either.

## Create an app password

### Fastmail

1. In Fastmail, open **Settings → Privacy & Security** and create a new app password.
2. Give it IMAP and SMTP access and name it `Supernala`.
3. Copy the password. Fastmail shows it only once.

### iCloud Mail

1. Sign in at [account.apple.com](https://account.apple.com). Apple's steps: [app-specific passwords](https://support.apple.com/en-us/102654).
2. Under **Sign-In and Security**, select **App-Specific Passwords**, then **Generate an app-specific password**, and name it `Supernala`.
3. Copy the password.
4. Use your **full iCloud address** (for example `name@icloud.com`) as the username.

### Zoho Mail

1. In Zoho Mail, open **Settings → Mail Accounts**, select your address and turn on **IMAP Access** under IMAP. Zoho's steps: [IMAP access](https://www.zoho.com/mail/help/imap-access.html).
2. If your Zoho account uses two-factor authentication, create an app password in [Zoho Accounts](https://accounts.zoho.com/home) under **Security → App Passwords**.

### Yahoo Mail

1. Open the [Yahoo Account Security page](https://login.yahoo.com/account/security).
2. Click **Create app password** under **External connections**, name it `Supernala` and copy it. Yahoo's steps: [app passwords](https://help.yahoo.com/kb/SLN15241.html).

### Your own domain, cPanel or another provider

Ask your provider or administrator for the IMAP and SMTP server names and whether you need an app password. Without app passwords, your normal mailbox password works. The username is usually your full email address.

## Server settings

Enter each server as `host:port`. Use the TLS ports (993 and 465) when your provider offers them. STARTTLS ports (143 for IMAP; 587 or 2525 for SMTP) also work, and the connection is always encrypted.

| Provider                    | IMAP server               | SMTP server               |
| --------------------------- | ------------------------- | ------------------------- |
| Fastmail                    | `imap.fastmail.com:993`   | `smtp.fastmail.com:465`   |
| iCloud Mail                 | `imap.mail.me.com:993`    | `smtp.mail.me.com:587`    |
| Zoho Mail (personal)        | `imap.zoho.com:993`       | `smtp.zoho.com:465`       |
| Zoho Mail (your own domain) | `imappro.zoho.com:993`    | `smtppro.zoho.com:465`    |
| Yahoo Mail                  | `imap.mail.yahoo.com:993` | `smtp.mail.yahoo.com:465` |
| AOL Mail                    | `imap.aol.com:993`        | `smtp.aol.com:465`        |
| cPanel hosting              | `mail.yourdomain.com:993` | `mail.yourdomain.com:465` |

Zoho accounts in another region use that region's domain, such as `imap.zoho.eu`. Your provider's help pages have the exact names.

## In Supernala

1. Open **Marketplace → Apps → Email (IMAP & SMTP)** and click **Install**.
2. Fill in your email address, the username (usually the same address), the app password and both servers, then click **Save API key**. Supernala signs in to both servers before saving. The password is encrypted; Bots never see it.
3. Under **Bot access**, choose which Bots can use your mailbox and click **Save changes**.

To connect another mailbox, add another account the same way.

## What Bots can and can't do

Bots can list folders, search mail (newest first), read messages and see attachment names and sizes, send or reply in a thread (a copy goes to your Sent folder), mark messages read, unread or flagged, and move messages to another folder, such as Archive or Trash.

Bots can't download or attach files, create or delete folders, or delete mail permanently. New mail is checked about once an hour, not the moment it arrives.

## If something goes wrong

- **"The service didn't accept these details"** or **"refused the username or app password"**: the app password is wrong or revoked, IMAP is turned off for the account, or the username needs to be your full email address. Create a new app password and save it again.
- **"Could not connect"**: a server name or port is wrong. Check them against the table above or your provider's settings page.
- **"doesn't offer STARTTLS"**: switch to the TLS ports, 993 for IMAP and 465 for SMTP.
- **"offers no password sign-in this app can use"**: the provider only allows OAuth sign-in, as Microsoft does, so this app can't connect it.
- **Sent mail appears twice in your Sent folder**: your provider already saves sent mail. Ask the Bot to send with **Save to Sent** turned off.
