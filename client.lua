local reports = {}

RegisterNetEvent("rsg-reports:openReportsUI", function(data)
    reports = data or {}
    TriggerEvent("rsg-reports:openReportsUI_local", reports)
end)

RegisterNetEvent("rsg-reports:openReportsUI_local", function(data)
    reports = data or {}

    local options = {}

    if #reports == 0 then
        options[#options + 1] = {
            title = "📭 No Reports",
            description = "There are currently no reports",
            icon = "circle-info"
        }
    else
        for i, r in ipairs(reports) do
            local status = r.status or "Open"
            local icon = (status == "Done") and "check-circle" or "flag"
            local statusLabel = (status == "Done") and "✅ Done" or "🟡 Open"

            options[#options + 1] = {
                title = ("[%s] %s (ID: %s) - %s"):format(r.time, r.name, r.id, statusLabel),
                description = r.message,
                icon = icon,
                onSelect = function()
                    lib.registerContext({
                        id = 'rsg_reports_actions_' .. i,
                        title = 'Report Actions',
                        options = {
                            {
                                title = "✅ Mark Done",
                                description = "Change the report status to Done",
                                icon = "check",
                                onSelect = function()
                                    TriggerServerEvent("rsg-reports:setReportStatus", i, "Done")
                                end
                            },
                            {
                                title = "🟡 Mark Open",
                                description = "Change the report status back to Open",
                                icon = "rotate-left",
                                onSelect = function()
                                    TriggerServerEvent("rsg-reports:setReportStatus", i, "Open")
                                end
                            },
                            {
                                title = "🌀 Teleport to Player",
                                description = "Teleport to the player who created the report",
                                icon = "location-arrow",
                                onSelect = function()
                                    TriggerServerEvent("rsg-reports:teleportToPlayer", r.id)
                                end
                            },
                            {
                                title = "✉️ Reply to Player",
                                description = "Send a reply to the reporting player",
                                icon = "reply",
                                onSelect = function()
                                    local input = lib.inputDialog("Reply to Player", {
                                        { type = "textarea", label = "Message", required = true }
                                    })

                                    if input and input[1] and input[1] ~= "" then
                                        TriggerServerEvent("rsg-reports:replyToPlayer", r.id, input[1])
                                    end
                                end
                            },
                            {
                                title = "🗑️ Delete Report",
                                description = "Delete this report permanently",
                                icon = "trash",
                                onSelect = function()
                                    TriggerServerEvent("rsg-reports:deleteReport", i)
                                end
                            },
                            {
                                title = "⬅️ Back",
                                icon = "arrow-left",
                                onSelect = function()
                                    TriggerEvent("rsg-reports:openReportsUI_local", reports)
                                end
                            }
                        }
                    })

                    lib.showContext('rsg_reports_actions_' .. i)
                end
            }
        end
    end

    lib.registerContext({
        id = 'rsg_reports_main',
        title = 'Reports Manager',
        options = options
    })

    lib.showContext('rsg_reports_main')
end)
