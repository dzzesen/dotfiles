local plugin = 'configs/noctalia/plugins/workspace-dock/'
local layout = dofile(plugin .. 'layout.luau')
local workspace = { id = 'A:1', output = 'A', name = '1', layout = 'scrolling', focused = true, focused_window = 'right' }
local empty = { id = 'A:2', output = 'A', name = '2', layout = 'scrolling', focused = false, focused_window = '' }

local function window(id, x, y, column, row)
    return {
        id = id, workspace = workspace.id, app_id = 'same-app', title = id,
        x = x, y = y, w = 690, h = 400, column = column, row = row,
        floating = false, tabbed = false, tab_index = -1,
    }
end

local left = window('left', -700, 40, 0, 0)
local bottom = window('bottom', -700, 450, 0, 1)
local right = window('right', 0, 40, 1, 0)
local elsewhere = window('elsewhere', 0, 40, 0, 0)
elsewhere.workspace = 'B:1'
local windows = { right, elsewhere, bottom, left }
local workspaces = { empty, workspace }

local first = layout.snapshot(workspaces, windows, {})
assert(#first.cards == 3 and first.cards[1].id == 'left' and first.cards[3].focused)
assert(first.cards[1].x == first.cards[2].x and first.cards[2].y > first.cards[1].y)
assert(first.cards[3].x > first.cards[1].x)

for _, w in ipairs(windows) do w.x = w.x + 700 end
assert(layout.snapshot(workspaces, windows, {}).position == first.position)

local now, interval, emit, model = 0, 0, nil, nil
local shown, reveals = false, 0
local host = {
    nowMs = function() return now end,
    setUpdateInterval = function(ms) interval = ms end,
    compositor = { subscribe = function(_, callback) emit = callback end },
    json = { encode = function(data) return data end },
    state = { set = function(_, data) model = data end },
    layer = {
        configure = function(_, config) assert(config.output == 'A' and config.width >= 234) end,
        show = function() shown, reveals = true, reveals + 1 end,
        hide = function() shown = false end,
    },
}
local service = setmetatable({ noctalia = host, require = function() return layout end }, { __index = _G })
assert(loadfile(plugin .. 'watch.luau', 't', service))()
emit('windows', windows)
emit('workspaces', workspaces)
service.update()
assert(not shown and interval == 0)

left.x, left.column, bottom.x, bottom.column, right.x, right.column = 700, 1, 700, 1, 0, 0
emit('windows', windows)
service.update()
assert(shown and reveals == 1 and model.cards[1].id == 'right')
assert(model.cards[1].x < model.cards[2].x and model.cards[2].x == model.cards[3].x)

now = 1900
right.title = 'New title'
emit('windows', windows)
service.update()
assert(shown and model.cards[1].title == 'New title')
now = 2001
service.update()
assert(not shown and interval == 0, 'title-only changes must not extend the timeout')

workspace.focused_window = 'left'
emit('workspaces', workspaces)
service.update()
assert(shown and model.cards[2].focused and reveals == 2)
now = 3500
workspace.focused, empty.focused = false, true
emit('workspaces', workspaces)
service.update()
assert(shown and model.workspace == empty.id and #model.cards == 0)
now = 4005
service.update()
assert(shown, 'a workspace change must restart the timeout')
emit('overview', { open = true })
service.update()
assert(not shown and interval == 0)

workspace.focused, empty.focused = true, false
left.tabbed, bottom.tabbed = true, true
left.tab_index, bottom.tab_index = 0, 1
bottom.tab_hidden, bottom.w, bottom.h = true, 0, 0
local tabbed = layout.snapshot(workspaces, windows, {})
assert(tabbed.cards[3].x > tabbed.cards[2].x and tabbed.cards[3].y == tabbed.cards[2].y)
assert(tabbed.cards[3].width == tabbed.cards[2].width and tabbed.cards[3].height == tabbed.cards[2].height)

bottom.tabbed, bottom.floating, bottom.w, bottom.h = false, true, 200, 200
local floating = layout.snapshot(workspaces, windows, {})
bottom.x, bottom.y = bottom.x + 100, bottom.y + 50
local moved = layout.snapshot(workspaces, windows, {})
assert(moved.position ~= floating.position and moved.cards[3].x > floating.cards[3].x)
assert(moved.cards[3].y > floating.cards[3].y)

print('Workspace Dock tests passed')
