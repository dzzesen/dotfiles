local layout = require('./layout.luau')

function update()
    local encoded = noctalia.state.get('dock')
    if not encoded then return end
    local dock = noctalia.json.decode(encoded)
    if not dock then return end

    local nodes, offset = {}, 0
    local function place(makeNode, props, x, y, children)
        props.translateX = x - offset
        props.translateY = y
        table.insert(nodes, makeNode(props, children))
        offset = offset + props.width
    end

    place(ui.box, {
        width = dock.width, height = layout.height, fill = 'surface_container',
        border = 'outline_variant', borderWidth = 1, radius = 14,
    }, 0, 0)

    if #dock.cards == 0 then
        place(ui.row, { width = dock.width, height = layout.height, align = 'center', justify = 'center' }, 0, 0, {
            ui.label({ text = 'Workspace ' .. dock.name .. ' · No open windows', color = 'on_surface' }),
        })
    end

    for _, card in ipairs(dock.cards) do
        local fill = card.focused and 'primary_container' or 'surface_container_high'
        local text = card.focused and 'on_primary_container' or 'on_surface'
        place(ui.box, {
            width = card.width, height = card.height, fill = fill, radius = 8,
            border = card.focused and 'primary' or (card.floating and 'secondary' or 'outline_variant'),
            borderWidth = card.focused and 2 or 1,
        }, card.x, card.y)

        local iconSize = math.floor(math.min(26, card.height - 8, card.width - 8))
        if iconSize >= 10 then
            local path = noctalia.appIconPath(card.appId)
            local icon = path and path ~= '' and ui.image({ path = path, width = iconSize, height = iconSize })
                or ui.label({ text = '◫', fontSize = iconSize, color = text })
            local content = { icon }
            if card.width >= 86 then
                table.insert(content, ui.label({
                    text = card.title ~= '' and card.title or card.appId, color = text,
                    fontSize = 12, maxWidth = card.width - iconSize - 16, maxLines = 1,
                }))
            end
            place(ui.row, {
                width = card.width, height = card.height, align = 'center', justify = 'center', gap = 6,
            }, card.x, card.y, content)
        end
    end

    layer.render(ui.row({ width = dock.width, height = layout.height, align = 'start', gap = 0 }, nodes))
end

noctalia.state.watch('dock', update)
