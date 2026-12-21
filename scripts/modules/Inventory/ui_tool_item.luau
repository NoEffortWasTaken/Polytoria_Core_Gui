-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

-- |Modules| -- 
local util = require(script.Parent.util)
local config = require(script.Parent.config)

local player = Players.LocalPlayer

-- |Types| --
export type UIToolItemImpl = {
    update_tool_image: (UIToolItem) -> (),
    update_label: (UIToolItem) -> (),
    on_pressed: (UIToolItem) -> (),
    on_tool_prop_changed: (UIToolItem) -> (),
    on_tool_equipped: (UIToolItem) -> (),
    on_tool_unequipped: (UIToolItem) -> (),
    destroy: (UIToolItem) -> (),
    init: (UIToolItem) -> (),
    new: (Tool) -> (UIToolItem),
}

export type UIToolItem = {
    ui: any,
    tool_idx: number,
    in_backpack: boolean,
    tool: Tool,
    equipped: boolean,
    connections: {},
} & UIToolItemImpl

local ui_tool_item = {} :: UIToolItemImpl
ui_tool_item.__index = ui_tool_item

local function construct_ui(): ()

    local ui = {
        button = util.new_button(script, config.tool_button_positionoffset, config.tool_button_sizeoffset, nil, config.unequipped_color),
    }
    ui.tool_name = util.new_label(ui.button, config.tool_name_positionoffset, config.tool_name_sizeoffset, `tool_name`, nil, 16)
    ui.id = util.new_label(ui.button, config.tool_id_positionoffset, config.tool_id_sizeoffset, `id`, nil, 16)
    ui.image = util.new_image(ui.button, config.tool_image_positionoffset, config.tool_image_sizeoffset, `tool_image`)

    ui.button.PositionRelative = config.tool_button_positionrelative
    ui.button.SizeRelative = config.tool_button_sizerelative
    ui.button.PivotPoint = config.tool_button_pivotpoint
    ui.button.Color = config.unequipped_color
    ui.button.BorderColor = config.unequipped_border_color
    ui.button.CornerRadius = config.tool_button_cornerradius
    ui.button.BorderWidth = config.unequipped_borderwidth
    ui.tool_name.PositionRelative = config.tool_name_positionrelative
    ui.tool_name.SizeRelative = config.tool_name_sizerelative
    ui.tool_name.PivotPoint = config.tool_name_pivotpoint
    ui.id.PositionRelative = config.tool_id_positionrelative
    ui.id.SizeRelative = config.tool_id_sizerelative
    ui.id.PivotPoint = config.tool_id_pivotpoint
    ui.id.HorizontalAlignment = config.tool_idx_halignment
    ui.id.VerticalAlignment = config.tool_idx_valignment
    ui.image.PositionRelative = config.tool_image_positionrelative
    ui.image.SizeRelative = config.tool_image_sizerelative
    ui.image.PivotPoint = config.tool_image_pivotpoint
    ui.image.Visible = false
    return ui
end

function ui_tool_item.update_tool_image(self: UIToolItem)

    self.ui.image.Image = self.tool.IconImage

    if self.tool.IconImage then

        self.ui.image.Visible = true
        self.ui.tool_name.Visible = false
    end
end

function ui_tool_item.update_label(self: UIToolItem)

    self.ui.tool_name.Text = self.tool.DisplayName ~= `` and self.tool.DisplayName or self.tool.Name
    self.ui.id.Text = self.in_backpack == false and self.tool_idx + 1 or self.tool_idx
end

function ui_tool_item.on_pressed(self: UIToolItem)

    if not util.aabb_collision(self.ui.button, Input.MousePosition) then

        return
    end

    local parent = self.tool.Parent == player and player.Inventory or player

    if parent == player then

        player:UnequipTool()
        player:EquipTool(self.tool)
    else
        player:UnequipTool()
    end
end

function ui_tool_item.on_tool_prop_changed(self: UIToolItem, prop: string)

    if prop == `Name` or prop == `DisplayName` then

        self:update_label()
    elseif prop == `ImageAsset` then
        self:update_tool_image()
    end
end

function ui_tool_item.on_tool_equipped(self: UIToolItem)

    self.ui.button.Color = config.equipped_color
    self.ui.button.BorderColor = config.equipped_border_color
    self.ui.button.BorderWidth = config.equipped_borderwidth
    self.equipped = true
end

function ui_tool_item.on_tool_unequipped(self: UIToolItem)

    self.ui.button.Color = config.unequipped_color
    self.ui.button.BorderColor = config.unequipped_border_color
    self.ui.button.BorderWidth = config.unequipped_borderwidth
    self.equipped = false
end

function ui_tool_item.init(self: UIToolItem, parent: Instance)

    self.connections = self.connections or {}
    self.ui = construct_ui(parent)
    self:update_tool_image()
    self:update_label()

    table.insert(self.connections, self.tool.PropertyChanged:Connect(function()
        self:on_tool_prop_changed()
    end))
    table.insert(self.connections, self.ui.button.Clicked:Connect(function()
        self:on_pressed()
    end))
    table.insert(self.connections, self.tool.Equipped:Connect(function()
        self:on_tool_equipped()
    end))
    table.insert(self.connections, self.tool.Unequipped:Connect(function()
        self:on_tool_unequipped()
    end))
end

function ui_tool_item.destroy(self: UIToolItem)

    self.ui:Destroy()
    for _, con in self.connections do 

        con:Disconnect()
    end
end

function ui_tool_item.new(tool: Tool): (UIToolItem)

    local self: UIToolItem = setmetatable({}, ui_tool_item)
    self.tool = tool
    return self
end

return ui_tool_item :: UIToolItemImpl
