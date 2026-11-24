local layout = require('./layout.luau')
local snapshots = {}
local current, shownUntil, published, output, width
local dirty, ticking = false, false
local visibleMs = 2000
local tickMs = 50

local function setTicking(enabled)
    if ticking == enabled then return end
    ticking = enabled
    noctalia.setUpdateInterval(enabled and tickMs or 0)
end

local function hide()
    if shownUntil then noctalia.layer.hide('dock') end
    shownUntil, published = nil, nil
end

local function refresh(now)
    if not snapshots.workspaces or not snapshots.windows then return end

    local nextDock = layout.snapshot(snapshots.workspaces, snapshots.windows, snapshots.outputs or {})
    local previous = current
    current = nextDock
    if not nextDock or (snapshots.overview and snapshots.overview.open) then
        hide()
        return
    end

    local changed = previous and (
        nextDock.workspace ~= previous.workspace or nextDock.output ~= previous.output
        or nextDock.activeId ~= previous.activeId or nextDock.position ~= previous.position
    )
    if not changed and not shownUntil then return end

    local content = noctalia.json.encode(nextDock)
    if content ~= published then
        noctalia.state.set('dock', content)
        published = content
    end
    if nextDock.output ~= output or nextDock.width ~= width then
        noctalia.layer.configure('dock', { output = nextDock.output, width = nextDock.width })
        output, width = nextDock.output, nextDock.width
    end
    if changed then
        if not shownUntil then noctalia.layer.show('dock') end
        shownUntil = now + visibleMs
    end
end

function update()
    local now = noctalia.nowMs()
    if dirty then
        dirty = false
        refresh(now)
    end
    if shownUntil and now >= shownUntil then hide() end
    if not dirty and not shownUntil then setTicking(false) end
end

noctalia.compositor.subscribe({ events = { 'windows', 'workspaces', 'outputs', 'overview' } }, function(event, payload)
    snapshots[event] = payload
    dirty = true
    setTicking(true)
end)
