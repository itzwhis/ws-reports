RSG REPORTS - EMBED WEBHOOK VERSION
<div align="center">

<img src="https://img.shields.io/badge/RedM-Resource-darkred?style=for-the-badge&logo=github" />
<img src="https://img.shields.io/badge/RSG--Core-Required-8B0000?style=for-the-badge" />
<img src="https://img.shields.io/badge/ox__lib-Required-orange?style=for-the-badge" />
<img src="https://img.shields.io/badge/Discord-Webhook-5865F2?style=for-the-badge&logo=discord" />
<img src="https://img.shields.io/badge/Version-1.0.0-brightgreen?style=for-the-badge" />
<img src="https://img.shields.io/badge/Lua-5.4-blue?style=for-the-badge&logo=lua" />

<br/><br/>

# 📋 WS — Reports

**A clean, admin-ready player report system for RedM servers running RSG Core.**  
Players submit reports in-game. Admins manage them through an ox_lib UI with full actions and Discord embed logging.

<br/>

> 💡 Developed by **wsscripts**

</div>

---

## ✨ Features

- 📩 `/report <message>` — any player can submit a report instantly
- 🛠️ `/reports` — admins open a full reports manager UI (ox_lib context menu)
- 🔔 `/reporttoggle` — admins toggle their own report notifications on/off
- ✅ Mark reports as **Done** or revert back to **Open**
- 🌀 **Teleport** directly to the reporting player
- ✉️ **Reply** to the reporting player with an in-game notification
- 🗑️ **Delete** reports with a Discord deletion log
- 🎣 **Discord embed webhook** — new reports and deletions post rich embeds automatically
- 🔒 Admin access controlled by license whitelist in `config.lua`
- 🔕 Per-admin notification toggle — each admin controls their own alerts independently

---

## 📦 Dependencies

| Resource | Purpose |
|---|---|
| [`rsg-core`](https://github.com/Rexshack-RedM/rsg-core) | Framework core — player data, identifiers |
| [`ox_lib`](https://github.com/overextended/ox_lib) | UI — context menus, input dialogs, notifications |

---

## 🚀 Installation

**1.** Drop the `ws-reports` folder into your `resources/` directory.

**2.** Add to your `server.cfg` **after** the dependencies:
```
ensure rsg-core
ensure ox_lib
ensure ws-reports
```

**3.** Open `config.lua` and configure:
- Paste your Discord webhook URL
- Add your admin license(s)
- Adjust defaults as needed

**4.** Restart the server or the resource.

---

## ⚙️ Configuration (`config.lua`)

```lua
Config = {}

-- Your Discord webhook URL for report logs
Config.DiscordWebhook = "https://discord.com/api/webhooks/YOUR_WEBHOOK_HERE"

-- License identifiers of players who have admin access
Config.AdminLicenses = {
    'license:XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
}

-- Send notifications to admins by default when a new report is submitted
Config.AdminNotifyDefault = true

-- Name shown on Discord embed footer and webhook username
Config.WebhookName = "WS Reports"

-- Default category tag applied to every report
Config.ReportDefaultCategory = "Report"

-- Optional: default location and steps fields (uncomment to enable)
-- Config.ReportDefaultLocation = "Unknown"
-- Config.ReportDefaultSteps = "Not provided"
```

| Key | Default | Description |
|---|---|---|
| `Config.DiscordWebhook` | `""` | Discord webhook URL for new report and deletion embeds |
| `Config.AdminLicenses` | `{}` | Whitelist of admin license identifiers |
| `Config.AdminNotifyDefault` | `true` | Whether admins receive in-game alerts by default |
| `Config.WebhookName` | `"WS Reports"` | Username and footer label on Discord embeds |
| `Config.ReportDefaultCategory` | `"Report"` | Default category shown on the Discord embed |

---

## 💬 Commands

### Player Commands

| Command | Description |
|---|---|
| `/report <message>` | Submit a report — message is required |

### Admin Commands

| Command | Permission | Description |
|---|---|---|
| `/reports` | Admin only | Open the Reports Manager UI |
| `/reporttoggle` | Admin only | Toggle your personal report notifications on/off |

---

## 🛠️ Admin — Reports Manager UI

When an admin runs `/reports`, an `ox_lib` context menu opens listing every active report with its **time**, **player name**, **ticket ID**, and **status**.

Clicking a report shows the following actions:

| Action | Description |
|---|---|
| ✅ Mark Done | Set the report status to Done |
| 🟡 Mark Open | Revert the report status back to Open |
| 🌀 Teleport to Player | Teleport the admin to the reporting player's position |
| ✉️ Reply to Player | Send an in-game notification reply to the reporting player |
| 🗑️ Delete Report | Permanently remove the report + log deletion to Discord |
| ⬅️ Back | Return to the main reports list |

---

## 🔐 Permission System

Admin access is **license-based** — no rsg-core group required. Add each admin's license identifier to `Config.AdminLicenses` in `config.lua`.

To find a player's license identifier, run in the server console:
```
print(GetPlayerIdentifier(playerId, 0))
```

Or retrieve it from your server logs / database.

---

## 🎣 Discord Webhook Logs

Every report and deletion sends a rich embed to your configured webhook.

**New Report embed includes:**
- Report message
- Category & Ticket ID
- Player name & server ID
- Timestamp

**Deletion embed includes:**
- Report message
- Admin who deleted it (name + ID)
- Reporting player (name + ID)
- Report status at time of deletion
- Timestamp

> ⚠️ If `Config.DiscordWebhook` is empty or set to the placeholder value, webhook calls are silently skipped.

---

## 📡 Events Reference

| Name | Side | Type | Description |
|---|---|---|---|
| `rsg-reports:openReportsUI` | Client | Net Event | Opens the reports manager UI with current report list |
| `rsg-reports:openReportsUI_local` | Client | Local Event | Re-renders the UI locally (used for back navigation) |
| `rsg-reports:deleteReport` | Server | Net Event | Deletes a report by index (admin only) |
| `rsg-reports:setReportStatus` | Server | Net Event | Sets a report status to `Open` or `Done` (admin only) |
| `rsg-reports:teleportToPlayer` | Server | Net Event | Teleports admin to the reporting player (admin only) |
| `rsg-reports:replyToPlayer` | Server | Net Event | Sends an in-game reply notification to a player (admin only) |

---

## 📁 File Structure

```
ws-reports/
├── client.lua          # ox_lib context menu UI, report list rendering
├── server.lua          # Commands, permission checks, Discord webhook, report logic
├── config.lua          # Webhook URL, admin licenses, defaults
├── fxmanifest.lua      # Resource manifest
└── README.md
```

---

## 📝 Notes

- Reports are stored **in-memory** — they reset when the resource restarts. There is no database persistence by design.
- The `AdminNotifyEnabled` state per-admin is cleared automatically when a player disconnects.
- Ticket IDs are generated from `os.time()` + server ID for uniqueness within a session.
- The `escrow_ignore` block in `fxmanifest.lua` keeps `config.lua`, `fxmanifest.lua`, and `README.md` readable even if the resource is escrowed.

---

<div align="center">

Made with ❤️ by **wsscripts**

</div>
