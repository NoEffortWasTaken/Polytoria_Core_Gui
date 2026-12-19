-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

-- |Modules| -- 
local util = require(script.Parent.util)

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
    button = util.new_button(script, Vector2.New(0, 0), Vector2.New(84, 84)),
  }
  ui.tool_name = util.new_label(ui.button, Vector2.New(0, 0), Vector2.New(68, 68), `tool_name`, nil, 16)
  ui.id = util.new_label(ui.button, Vector2.New(8, 55), Vector2.New(44, 21), `id`, nil, 16)
  ui.image = util.new_image(ui.button, Vector2.New(0, 0), Vector2.New(68, 68), `tool_image`)
  
  ui.button.CornerRadius = 8
  ui.tool_name.PositionRelative = Vector2.New(0.5, 0.5)
  ui.tool_name.PivotPoint = Vector2.New(0.5, 0.5)
  ui.id.PivotPoint = Vector2.New(0, 0)
  ui.id.HorizontalAlignment = Enums.HorizontalAlignment.Left
  ui.id.VerticalAlignment = Enums.VerticalAlignment.Top
  ui.image.PositionRelative = Vector2.New(0.5, 0.5)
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

  self.ui.button.BorderWidth = 4
  self.ui.button.Color = Color.FromRGB(0, 151, 255, 255)
  self.ui.button.BorderColor = Color.FromRGB(216, 235, 255)
  self.equipped = true
end

function ui_tool_item.on_tool_unequipped(self: UIToolItem)

  self.ui.button.BorderWidth = 0
  self.ui.button.Color = Color.New(0, 0, 0, 0.49)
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
