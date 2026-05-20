local RSGCore = exports['rsg-core']:GetCoreObject()

Config = Config or {}

local Reports = {}

local DISCORD_WEBHOOK = Config.DiscordWebhook or ""
local AdminLicenses = Config.AdminLicenses or {}
local AdminNotifyEnabled = {}

local function Notify(src, title, description, ntype, duration)
    TriggerClientEvent('ox_lib:notify', src, {
        title = title,
        description = description,
        type = ntype or "info",
        duration = duration
    })
end

local function IsAdmin(src)
    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local identifier = GetPlayerIdentifier(src, i)
        if identifier and identifier:sub(1, 8) == "license:" then
            for _, lic in pairs(AdminLicenses) do
                if identifier == lic then
                    return true
                end
            end
        end
    end
    return false
end

local function BuildReportEmbed(data)

    local footerName = Config.WebhookName or "WS Reports"

    return {
        {
            color = 5763719,

            title = "🚨 NEW REPORT",

            description = ("## **%s**"):format(data.message or "No report message"),

            fields = {
                -- {
                --     name = "Steps to Reproduce",
                --     value = data.steps or Config.ReportDefaultSteps or "Not provided",
                --     inline = false
                -- },
                {
                    name = "Category",
                    value = data.category or Config.ReportDefaultCategory or "bug",
                    inline = true
                },
                {
                    name = "Ticket ID",
                    value = tostring(data.ticketId or data.id or "Unknown"),
                    inline = true
                },
                {
                    name = "Player",
                    value = data.name or "Unknown",
                    inline = true
                },
                    {
                    name = "ID",
                    value = tostring(data.id or "Unknown"),
                    inline = true
                }
            },

            footer = {
                text = ("%s • %s"):format(footerName, os.date("%Y-%m-%d %H:%M:%S"))
            }
        }
    }
end

local function BuildDeleteEmbed(adminSrc, reportData)
    local adminName = GetPlayerName(adminSrc) or "Unknown"
    local footerName = Config.WebhookName or "WS Reports"

    return {
        {
            color = 15548997,
            title = "Report Deleted",
            description = reportData.message or "No report message",
            fields = {
                {
                    name = "Admin",
                    value = ("%s (ID: %s)"):format(adminName, tostring(adminSrc)),
                    inline = true
                },
                {
                    name = "Player",
                    value = ("%s (ID: %s)"):format(reportData.name or "Unknown", tostring(reportData.id or "Unknown")),
                    inline = true
                },
                {
                    name = "Status",
                    value = reportData.status or "Unknown",
                    inline = true
                },
                {
                    name = "Location",
                    value = reportData.location or Config.ReportDefaultLocation or "Unknown",
                    inline = false
                }
            },
            footer = {
                text = ("%s • %s"):format(footerName, os.date("%Y-%m-%d %H:%M:%S"))
            }
        }
    }
end

local function SendDiscordPayload(embeds)
    if DISCORD_WEBHOOK == "" or DISCORD_WEBHOOK == "PUT_WEBHOOK_HERE" then
        return
    end

    local payload = {
        username = Config.WebhookName or "WS Reports",
        embeds = embeds
    }

    PerformHttpRequest(DISCORD_WEBHOOK, function() end, "POST", json.encode(payload), {
        ["Content-Type"] = "application/json"
    })
end

local function SendDiscordReport(data)
    SendDiscordPayload(BuildReportEmbed(data))
end

local function SendDiscordDeleteLog(adminSrc, reportData)
    SendDiscordPayload(BuildDeleteEmbed(adminSrc, reportData))
end

RegisterCommand("report", function(source, args)
    local src = source
    local msg = table.concat(args, " ")

    if msg == nil or msg == "" then
        Notify(src, "Report System", "You must type a report message", "error")
        return
    end

    local reportData = {
        name = GetPlayerName(src) or "Unknown",
        id = src,
        ticketId = "T" .. tostring(os.time()) .. tostring(src),
        message = msg,
        details = msg,
        location = Config.ReportDefaultLocation or "Unknown",
        steps = Config.ReportDefaultSteps or "Not provided",
        category = Config.ReportDefaultCategory or "bug",
        time = os.date("%H:%M:%S"),
        status = "Open"
    }

    table.insert(Reports, reportData)

    Notify(src, "Report System", "Report sent successfully", "success")

    for _, playerId in ipairs(GetPlayers()) do
        local pid = tonumber(playerId)
        if pid and IsAdmin(pid) then
            if AdminNotifyEnabled[pid] == nil then
                AdminNotifyEnabled[pid] = Config.AdminNotifyDefault ~= false
            end

            if AdminNotifyEnabled[pid] then
                Notify(pid, "New Report", ("📩 %s (ID: %s): %s"):format(reportData.name, src, msg), "info")
            end
        end
    end

    SendDiscordReport(reportData)
end, false)

RegisterCommand("reports", function(source)
    local src = source

    if not IsAdmin(src) then
        Notify(src, "Reports", "You do not have permission", "error")
        return
    end

    TriggerClientEvent("rsg-reports:openReportsUI", src, Reports)
end, false)

RegisterCommand("reporttoggle", function(source)
    local src = source

    if not IsAdmin(src) then
        Notify(src, "Reports", "You do not have permission", "error")
        return
    end

    if AdminNotifyEnabled[src] == nil then
        AdminNotifyEnabled[src] = Config.AdminNotifyDefault ~= false
    end

    AdminNotifyEnabled[src] = not AdminNotifyEnabled[src]

    Notify(src, "Reports", AdminNotifyEnabled[src] and "Admin report notifications ON" or "Admin report notifications OFF", "success")
end, false)

RegisterNetEvent("rsg-reports:deleteReport", function(index)
    local src = source
    if not IsAdmin(src) then return end

    index = tonumber(index)
    if not index or not Reports[index] then
        Notify(src, "Reports", "Report not found", "error")
        return
    end

    local deletedReport = Reports[index]
    table.remove(Reports, index)

    SendDiscordDeleteLog(src, deletedReport)
    Notify(src, "Reports", "Report deleted", "success")
    TriggerClientEvent("rsg-reports:openReportsUI", src, Reports)
end)

RegisterNetEvent("rsg-reports:setReportStatus", function(index, status)
    local src = source
    if not IsAdmin(src) then return end

    index = tonumber(index)
    if not index or not Reports[index] then
        Notify(src, "Reports", "Report not found", "error")
        return
    end

    if status ~= "Open" and status ~= "Done" then
        Notify(src, "Reports", "Invalid status", "error")
        return
    end

    Reports[index].status = status
    Notify(src, "Reports", ("Report marked as %s"):format(status), "success")
    TriggerClientEvent("rsg-reports:openReportsUI", src, Reports)
end)

RegisterNetEvent("rsg-reports:teleportToPlayer", function(playerId)
    local src = source
    if not IsAdmin(src) then return end

    playerId = tonumber(playerId)
    if not playerId or not GetPlayerName(playerId) then
        Notify(src, "Reports", "Player not found", "error")
        return
    end

    local targetPed = GetPlayerPed(playerId)
    local adminPed = GetPlayerPed(src)

    if not targetPed or targetPed == 0 or not adminPed or adminPed == 0 then
        Notify(src, "Reports", "Could not get player ped", "error")
        return
    end

    local coords = GetEntityCoords(targetPed)
    SetEntityCoords(adminPed, coords.x, coords.y, coords.z, false, false, false, false)

    Notify(src, "Reports", "Teleported to player", "success")
end)

RegisterNetEvent("rsg-reports:replyToPlayer", function(playerId, msg)
    local src = source
    if not IsAdmin(src) then return end

    playerId = tonumber(playerId)
    if not playerId or not GetPlayerName(playerId) then
        Notify(src, "Reports", "Player not found", "error")
        return
    end

    if not msg or msg == "" then
        Notify(src, "Reports", "Reply message is empty", "error")
        return
    end

    local adminName = GetPlayerName(src) or "Admin"

    Notify(playerId, "Admin Reply", ("💬 %s: %s"):format(adminName, msg), "info", 8000)
    Notify(src, "Reply Sent", "Reply sent to player", "success")
end)

AddEventHandler("playerDropped", function()
    local src = source
    AdminNotifyEnabled[src] = nil
end)
