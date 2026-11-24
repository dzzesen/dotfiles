local layout = { height = 84, padding = 8 }

local function splitTabs(windows, activeId)
    local groups = {}
    for _, window in ipairs(windows) do
        if window.tabbed and not window.floating then
            local group = groups[window.column] or {}
            groups[window.column] = group
            table.insert(group, window)
        end
    end

    for _, group in pairs(groups) do
        table.sort(group, function(a, b)
            if a.tab_index ~= b.tab_index then return a.tab_index < b.tab_index end
            return a.id < b.id
        end)
        local tile = group[1]
        for _, window in ipairs(group) do
            if window.id == activeId or not window.tab_hidden then
                tile = window
                break
            end
        end
        local x, y, width, height = tile.x, tile.y, tile.w / #group, tile.h
        for index, window in ipairs(group) do
            window.x, window.y = x + (index - 1) * width, y
            window.w, window.h = width, height
        end
    end
end

function layout.snapshot(workspaces, windows, outputs)
    local workspace
    for _, candidate in ipairs(workspaces) do
        if candidate.focused then
            workspace = candidate
            break
        end
    end
    if not workspace then return nil end

    local activeId = workspace.focused_window
    local selected = {}
    for _, window in ipairs(windows) do
        if window.workspace == workspace.id then
            table.insert(selected, {
                id = window.id, app_id = window.app_id, title = window.title,
                x = window.x, y = window.y, w = math.max(1, window.w), h = math.max(1, window.h),
                column = window.column, row = window.row, floating = window.floating,
                tabbed = window.tabbed, tab_index = window.tab_index, tab_hidden = window.tab_hidden,
            })
            if window.active then activeId = window.id end
        end
    end

    splitTabs(selected, activeId)
    table.sort(selected, function(a, b)
        if a.floating ~= b.floating then return not a.floating end
        if a.x ~= b.x then return a.x < b.x end
        if a.y ~= b.y then return a.y < b.y end
        return a.id < b.id
    end)

    local width = math.min(660, math.max(234, #selected * 148 + 16))
    for _, output in ipairs(outputs) do
        if output.name == workspace.output then
            width = math.min(width, math.max(48, output.logical_size.width - 32))
            break
        end
    end

    local position = {}
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for _, window in ipairs(selected) do
        x0, y0 = math.min(x0, window.x), math.min(y0, window.y)
        x1, y1 = math.max(x1, window.x + window.w), math.max(y1, window.y + window.h)
        local x = window.x
        if workspace.layout == 'scrolling' and not window.floating then x = window.column end
        table.insert(position, table.concat({window.id, x, window.y, window.row, window.w, window.h}, ':'))
    end

    local cards = {}
    local padding = layout.padding
    for _, window in ipairs(selected) do
        local sx = (width - 2 * padding) / (x1 - x0)
        local sy = (layout.height - 2 * padding) / (y1 - y0)
        table.insert(cards, {
            id = window.id, appId = window.app_id, title = window.title,
            x = padding + (window.x - x0) * sx, y = padding + (window.y - y0) * sy,
            width = math.max(1, window.w * sx - 4), height = math.max(1, window.h * sy - 4),
            focused = window.id == activeId, floating = window.floating,
        })
    end

    return {
        workspace = workspace.id, name = workspace.name, output = workspace.output,
        activeId = activeId, position = table.concat(position, '|'), width = width, cards = cards,
    }
end

return layout
