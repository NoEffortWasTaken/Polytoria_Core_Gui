-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

-- |Modules| --
local util = require(script.util)
local config = require(script.config)
local ui_tool_item = require(script.ui_tool_item)

local player = Players.LocalPlayer

-- |Types| --
export type InventoryImpl = {
    get_item_from_button: (UIButton) -> (ui_tool_item.UIToolItem?),
    open_backpack: () -> (),
    close_backpack: () -> (),
    toggle_backpack: () -> (),
    find_in_hotbar: (Tool) -> (number?),
    remove: (tool: Tool) -> (),
    create_ui_tool: (Tool) -> (ui_tool_item.UIToolItem),
    get_available_slot: () -> (number?),
    get_available_backpack_slot: () -> (number),
    add_new_tool_to_backpack: (Tool) -> (),
    add_new_tool_in_slot: (Tool) -> (),
    put_tool_in_slot: (Tool, number) -> (),
    put_tool_in_backpack: (Tool, number?) -> (),
    move_tool_slot: (ui_tool_item.UIToolItem, ui_tool_item.UIToolItem) -> (),
    add_tool: (Tool) -> (),
    remove_tool: (Tool) -> (),
    equip_slot: (number) -> (),
    update_slots: () -> (),
    nab_button: () -> (UIButton?),
    drag_start: () -> (),
    drag_end: () -> (),
    craft_ui: () -> (),
    init: () -> (),
}

-- |UI| --
local ui: GUI = nil
local inv_pivot1: UIView = nil
local inv_pivot2: UIView = nil
local main_frame: UIView = nil
local nothing_in_inv: UIView = nil
local nothing_image: UIImage = nil
local nothing_text: UILabel = nil
local close_text: UILabel = nil
local tool_layout: UIHLayout = nil
local backpack_scroller: UIScrollerView = nil
local backpack_flow: UIHFlow = nil

local inventory = {} :: InventoryImpl
local tools = {}

local hotbar_slots = {}
local hotbar_count = 1

local backpack_slots = {}
local backpack_count = 1

local opening = false
local drag_source: ui_tool_item.UIToolItem? = nil
local button_to_item = {}

function inventory.get_item_from_button(button: UIButton): (ui_tool_item.UIToolItem?)

    local in_backpack = button.Parent ~= tool_layout

    if in_backpack then
        local tool = backpack_slots[tostring(button.Name)]
        local ui_tool = tool and tools[tool]

        if not tool or not ui_tool then

            return
        end

        return ui_tool
    else
        local tool = hotbar_slots[tostring(button.Name)]
        local ui_tool = tool and tools[tool]

        if not tool or not ui_tool then

            return
        end

        return ui_tool
    end
end

function inventory.open_backpack()

    if opening then

        return
    end

    local bg = config.view_background
    local size_tween = Tween:NewTween()
    local alpha_tween = Tween:NewTween()
    local visibility_tween = Tween:NewTween()

    main_frame.SizeOffset = config.main_frame_closing_sizeoffset
    main_frame.SizeRelative = config.main_frame_closing_sizerelative
    util.set_alpha(main_frame, 0)

    size_tween:TweenVector2(config.main_frame_closing_sizeoffset, config.main_frame_sizeoffset, 0.3, function(size: Vector2)
        main_frame.SizeOffset = size
    end)
    size_tween:TweenVector2(config.main_frame_closing_sizerelative, config.main_frame_sizerelative, 0.3, function(size: Vector2)
        main_frame.SizeRelative = size
    end)
    alpha_tween:TweenNumber(0, 1, 0.3, function(alpha_modifier: number)
        util.set_alpha(main_frame, alpha_modifier)
    end)
    visibility_tween:TweenNumber(0, 1, 0.3, function(visible: number)
        opening = visible <= 0.99
    end)

    main_frame.Visible = true
end

function inventory.close_backpack()

    if opening then

        return
    end

    local size_tween = Tween:NewTween()
    local alpha_tween = Tween:NewTween()
    local visibility_tween = Tween:NewTween()

    main_frame.SizeOffset = config.main_frame_sizeoffset
    main_frame.SizeRelative = config.main_frame_sizerelative
    util.set_alpha(main_frame, 1)

    size_tween:TweenVector2(config.main_frame_sizeoffset, config.main_frame_closing_sizeoffset, 0.3, function(size: Vector2)
        main_frame.SizeOffset = size
    end)
    size_tween:TweenVector2(config.main_frame_sizerelative, config.main_frame_closing_sizerelative, 0.3, function(size: Vector2)
        main_frame.SizeRelative = size
    end)
    alpha_tween:TweenNumber(1, 0, 0.3, function(alpha_modifier: number)
        util.set_alpha(main_frame, alpha_modifier)
    end)
    visibility_tween:TweenNumber(0, 1, 0.3, function(visible: number)
        main_frame.Visible = visible <= 0.99
        opening = main_frame.Visible
    end)
end

function inventory.toggle_backpack()

    if main_frame.Visible then

        inventory.close_backpack()
    else
        inventory.open_backpack()
    end
end

function inventory.find_in_hotbar(tool: Tool): (number?)

    for idx = 0, config.hotbar_size - 1 do

        if hotbar_slots[idx] == tool then

            return idx
        end
    end
end

function inventory.remove(tool: Tool)

    local in_hotbar = inventory.find_in_hotbar(tool)
    local in_backpack = table.find(backpack_slots, tool)

    if in_hotbar then

        hotbar_slots[in_hotbar] = nil
    end

    if in_backpack then

        table.remove(backpack_slots, in_backpack)
    end
end

function inventory.create_ui_tool(tool: Tool): (ui_tool_item.UIToolItem)

    local ui_tool = ui_tool_item.new(tool)
    ui_tool.tool_idx = 1
    ui_tool:init()
    tools[tool] = ui_tool

    return ui_tool
end

function inventory.get_available_slot(): (number?)

    for idx = 0, config.hotbar_size - 1 do

        if not hotbar_slots[idx] then

            return idx
        end
    end
    return nil
end

function inventory.get_available_backpack_slot(): (number)

    return #backpack_slots + 1
end

function inventory.add_new_tool_to_backpack(tool: Tool)

    inventory.put_tool_in_backpack(tool, inventory.get_available_backpack_slot())
end

function inventory.add_new_tool_in_slot(tool: Tool)

    local slot = inventory.get_available_slot()

    if slot then

        inventory.put_tool_in_slot(tool, slot)
    else
        inventory.put_tool_in_backpack(tool)
    end
end

function inventory.put_tool_in_slot(tool: Tool, slot: number?)

    local ui_tool = tools[tool] or inventory.create_ui_tool(tool)

    if slot < 0 or slot > config.hotbar_size - 1 then

        return
    end

    local occupant = hotbar_slots[slot]
    if occupant and occupant ~= tool then

        return
    end

    inventory.remove(tool)
    hotbar_slots[slot] = tool
    hotbar_count += 1
    ui_tool.in_backpack = false
    inventory.update_slots()
end

function inventory.put_tool_in_backpack(tool: Tool, slot: number)

    local ui_tool = tools[tool] or inventory.create_ui_tool(tool)

    if player.HoldingTool == tool then

        player:UnequipTool()
    end

    inventory.remove(tool)

    local idx = math.clamp(slot or (#backpack_slots + 1), 1, #backpack_slots + 1)
    table.insert(backpack_slots, idx, tool)
    ui_tool.in_backpack = true
    inventory.update_slots()
end

function inventory.move_tool_slot(from_item: ui_tool_item.UIToolItem, to_item: ui_tool_item.UIToolItem)

    local from_tool, to_tool = from_item.tool, to_item.tool
    local from_bp, to_bp = from_item.in_backpack, to_item.in_backpack
    local from_idx, to_idx = from_item.tool_idx, to_item.tool_idx

    if from_tool == to_tool then

        return
    end

    local function set(in_backpack: boolean, idx: number, tool: Tool)

        if in_backpack then

            backpack_slots[idx] = tool
        else
            hotbar_slots[idx] = tool
        end
    end

    set(to_bp, to_idx, from_tool)
    set(from_bp, from_idx, to_tool)
    from_item.in_backpack = to_bp
    to_item.in_backpack = from_bp

    if to_bp then

        if player.HoldingTool == from_tool then

            player:UnequipTool()
        end
    end
    if from_bp then

        if player.HoldingTool == to_tool then

            player:UnequipTool()
        end
    end

    inventory.update_slots()
end

function inventory.add_tool(tool: Tool)

    if tools[tool] then

        return
    end

    inventory.add_new_tool_in_slot(tool)
end

function inventory.remove_tool(tool: Tool)

    if not tools[tool] then

        return
    end

    if tool.Parent == player or tool.Parent == player.Inventory then

        return
    end

    local ui_tool = tools[tool]
    inventory.remove(tool)
    if ui_tool.in_backpack then

        backpack_count -= 1
    else
        hotbar_count -= 1
    end

    ui_tool:destroy()
    tools[tool] = nil
    inventory.update_slots()
end

function inventory.equip_slot(slot: number)

    local old_tool = player.HoldingTool
    if player.HoldingTool then

        player:UnequipTool()
    end

    if slot < 0 or slot > config.hotbar_size - 1 then

        return
    end

    local tool = hotbar_slots[slot]

    if old_tool == tool then

        return
    end

    if tool then

        player:EquipTool(tool)
    end
end

function inventory.update_slots()

    for idx = 0, config.hotbar_size - 1 do

        local tool = hotbar_slots[idx]
        local ui_tool = tools[tool]

        if not ui_tool then

            continue
        end

        ui_tool.tool_idx = idx
        ui_tool.ui.button.Parent = tool_layout
        ui_tool.ui.button.Name = tostring(idx)
        ui_tool.ui.button.Name = tostring(idx)
        ui_tool:update_label()
        button_to_item[ui_tool.ui.button] = ui_tool
    end

    for idx, tool in ipairs(backpack_slots) do

        local ui_tool = tools[tool]

        if not ui_tool then

            continue
        end

        if ui_tool.in_backpack then

            if not config.backpack or not config.dragging then
                
                local slot = inventory.get_available_slot()

                if slot then

                    inventory.put_tool_in_slot(ui_tool.tool, slot)
                end
                continue
            end

            ui_tool.tool_idx = idx
            ui_tool.ui.button.Parent = backpack_flow
            ui_tool.ui.button.Name = tostring(ui_tool.tool_idx)
            ui_tool:update_label()
            button_to_item[ui_tool.ui.button] = ui_tool
        end
    end

    nothing_in_inv.Visible = #backpack_slots == 0
end

function inventory.nab_button()

    for _, button: UIButton in tool_layout:GetChildren() do 

        if button.ClassName ~= `UIButton` then

            continue
        end

        local ui_item = button_to_item[button]
        local in_button = util.aabb_collision(button, Input.MousePosition)

        if ui_item and in_button then

            return button
        end
    end

    if not main_frame.Visible then

        return
    end

    for _, button: UIButton in backpack_flow:GetChildren() do 

        if button.ClassName ~= `UIButton` then

            continue
        end

        local ui_item = button_to_item[button]
        local in_button = util.aabb_collision(button, Input.MousePosition)

        if ui_item and in_button then

            return button
        end
    end
end

function inventory.drag_start()

    drag_source = nil
    local button = inventory.nab_button(tool_layout)

    if button then

        drag_source = button_to_item[button]
    end
end

function inventory.drag_end()

    local from_item = drag_source
    drag_source = nil

    if not from_item or not tools[from_item.tool] then

        return
    end

    local to_button = inventory.nab_button()

    if to_button then

        local to_item = button_to_item[to_button]

        if to_item and to_item ~= from_item then

            inventory.move_tool_slot(from_item, to_item)
        end
        return
    end

    if main_frame.Visible and util.aabb_collision(main_frame, Input.MousePosition) then

        if not from_item.in_backpack then

            from_item.ui.button.Name = tostring(idx)
            inventory.put_tool_in_backpack(from_item.tool)
        end
        return
    end

    if not util.aabb_collision(tool_layout, Input.MousePosition) then

        return
    end

    if not from_item.in_backpack then

        return
    end

    local slot = inventory.get_available_slot()

    if slot then

        inventory.put_tool_in_slot(from_item.tool, slot)
    end
end

function inventory.craft_ui()

    if ui then

        return
    end

    ui = util.new_gui(`inventory`)
    inv_pivot1 = util.new_pivot(ui, config.inv_pivot1_positionoffset, `holder`)
    inv_pivot2 = util.new_pivot(inv_pivot1, config.inv_pivot2_positionoffset, `pivot`)
    main_frame = util.new_view(inv_pivot2, config.main_frame_positionoffset, config.main_frame_sizeoffset, `main`)
    nothing_in_inv = util.new_view(main_frame, config.main_frame_positionoffset, config.main_frame_sizeoffset, `nothing`, Color.New(0, 0, 0, 0))
    nothing_image = util.new_image(nothing_in_inv, config.nothing_image_positionoffset, config.nothing_image_sizeoffset, `image`, config.nothing_image_id)
    nothing_text = util.new_label(nothing_in_inv, config.nothing_label_positionoffset, config.nothing_label_sizeoffset, config.nothing_label_text, config.text_color, config.nothing_label_textsize)
    close_text = util.new_label(nothing_in_inv, config.close_label_positionoffset, config.close_label_sizeoffset, config.close_label_text, config.text_color, config.close_label_textsize)
    tool_layout = util.new_uihlayout(ui, config.tool_layout_positionoffset, config.tool_layout_sizeoffset, `layout`, Color.New(0, 0, 0, 0))
    backpack_scroller = util.new_uiscroller(main_frame, config.backpack_scroller_positionoffset, config.backpack_scroller_sizeoffset, `backpack`)
    backpack_flow = util.new_uihflow(backpack_scroller, config.backpack_flow_positionoffset, config.backpack_flow_sizeoffset, `flow`)

    ui.Parent = script.Parent

    inv_pivot1.PositionRelative = config.inv_pivot1_positionrelative
    inv_pivot1.PivotPoint = config.inv_pivot1_pivotpoint
    inv_pivot2.PositionRelative = config.inv_pivot2_positionrelative
    inv_pivot2.PivotPoint = config.inv_pivot2_pivotpoint
    main_frame.PositionRelative = config.main_frame_positionrelative
    main_frame.SizeRelative = config.main_frame_sizerelative
    main_frame.PivotPoint = config.main_frame_pivotpoint
    main_frame.CornerRadius = config.main_frame_cornerradius
    nothing_in_inv.PositionRelative = Vector2.New(0.5, 0.5)
    nothing_in_inv.SizeRelative = main_frame.SizeRelative
    nothing_in_inv.PivotPoint = Vector2.New(0.5, 0.5)
    nothing_image.PositionRelative = config.nothing_image_positionrelative
    nothing_image.SizeRelative = config.nothing_image_sizerelative
    nothing_image.PivotPoint = config.nothing_image_pivotpoint
    nothing_text.PositionRelative = config.nothing_label_positionrelative
    nothing_text.SizeRelative = config.nothing_label_sizerelative
    nothing_text.PivotPoint = config.nothing_label_pivotpoint
    close_text.PositionRelative = config.close_label_positionrelative
    close_text.SizeRelative = config.close_label_sizerelative
    close_text.PivotPoint = config.close_label_pivotpoint
    tool_layout.PositionRelative = config.tool_layout_positionrelative
    tool_layout.SizeRelative = config.tool_layout_sizerelative
    tool_layout.PivotPoint = config.tool_layout_pivotpoint
    tool_layout.Spacing = config.tool_layout_spacing
    tool_layout.ChildAlignment = config.tool_layout_childalignment
    backpack_scroller.PositionRelative = config.backpack_scroller_positionrelative
    backpack_scroller.SizeRelative = config.backpack_scroller_sizerelative
    backpack_scroller.PivotPoint = config.backpack_scroller_pivotpoint
    backpack_flow.PositionRelative = config.backpack_flow_positionrelative
    backpack_flow.SizeRelative = config.backpack_flow_sizerelative
    backpack_flow.PivotPoint = config.backpack_flow_pivotpoint
    backpack_flow.Spacing = config.backpack_flow_spacing

    main_frame.Visible = false
end

function inventory.init()

    CoreUI.UseHotbar = not config.custom_inventory or false
    CoreUI.UseBackpack = not config.custom_inventory or false
    
    if not config.custom_inventory then

        return
    end

    inventory.craft_ui()

    Input.KeyDown:Connect(function(keycode: KeyCode, game_focused: boolean)

        if keycode == config.toggle_key and config.backpack then
            inventory.toggle_backpack()
        elseif keycode == Enums.KeyCode.MouseLeft and (config.dragging and config.backpack) then
            inventory.drag_start()
        elseif config.inputs[keycode] then
            inventory.equip_slot(config.inputs[keycode])
        end
    end)

    Input.KeyUp:Connect(function(keycode: KeyCode, game_focused: boolean)

        if keycode == Enums.KeyCode.MouseLeft and (config.dragging and config.backpack) then
            inventory.drag_end()
        end
    end)

    player.Inventory.ChildAdded:Connect(function(tool: Instance)

        if tool.ClassName ~= `Tool` then

            return
        end

        inventory.add_tool(tool)
    end)

    player.Inventory.ChildRemoved:Connect(function(tool: Instance)

        if tool.ClassName ~= `Tool` then

            return
        end

        inventory.remove_tool(tool)
    end)

    for _, tool in player.Inventory:GetChildren() do 

        if tool.ClassName == `Tool` then

            inventory.add_tool(tool)
        end
    end
end

return inventory
