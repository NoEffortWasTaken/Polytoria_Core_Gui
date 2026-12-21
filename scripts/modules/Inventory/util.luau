-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

-- |Modules| --
local config = require(script.Parent.config)

-- |Types| --
export type UtilImpl = {
    relative_to_offset: (Vector2) -> (Vector2),
    aabb_collision: (UIField, Vector2) -> (boolean),
    get_font: () -> (BuiltInFontAsset),
    get_font_size: (number) -> (number),
    get_base_alpha: (UIField) -> (number?),
    get_alpha_to_set: (UIField, number) -> (number?),
    set_alpha: (UIField, number) -> (),
    position: (UIField, Vector2) -> (),
    scale: (UIField, Vector2) -> (),
    new_label: (Instance, Vector2, Vector2, string, Color, number) -> (UILabel),
    new_button: (Instance, Vector2, Vector2, string, Color) -> (UIButton),
    new_image: (Instance, Vector2, Vector2, number) -> (UIImage),
    new_view: (Instance, Vector2, Vector2, string, Color) -> (UIView),
    new_pivot: (Instance, UIVector, string) -> (UIView),
    new_uihlayout: (Instance, UIVector, UIVector, string) -> (UIHLayout),
    new_uiscroller: (Instance, UIVector, UIVector, string) -> (UIScrollView),
    new_uihflow: (Instance, UIVector, UIVector, string) -> (UIHFlow),
    new_gui: (string) -> (GUI),
}

local utils = {} :: UtilImpl
local font = nil
local alpha = {}

function utils.relative_to_offset(vector: Vector2): Vector2

    local x = vector.X ~= 0 and Input.ScreenWidth * vector.X or 0
    local y = vector.Y ~= 0 and Input.ScreenHeight * vector.Y or 0

    return Vector2.New(x, y)
end

function utils.aabb_collision(ui: UIField, point: Vector2)

    local pos, size = ui.AbsolutePosition, ui.AbsoluteSize

    return point.X >= pos.X and point.X <= pos.X + size.X and
    point.Y >= pos.Y and point.Y <= pos.Y + size.Y
end

function utils.get_font(): (BuiltInFontAsset)

    if font == nil or font.ClassName == nil then

        font = BuiltInFontAsset.New()
        font.FontPreset = config.font_preset
        font.FontWeight = config.font_weight
    end
    return font
end

function utils.get_font_size(size: number): (number)

    return size / 1.35
end

function utils.get_base_alpha(ui: UIField): (number)

    if not alpha[ui] then

        if ui.ClassName == `UILabel` then

            alpha[ui] = ui.TextColor.A
        else
            alpha[ui] = ui.Color.A
        end
    end

    return alpha[ui]
end

function utils.get_alpha_to_set(ui: UIField, modifier: number)

    local base_alpha = utils.get_base_alpha(ui)

    return base_alpha * modifier
end

function utils.set_alpha(ui: UIField, alpha_modifier: number)

    ui.Color = Color.New(ui.Color.R, ui.Color.G, ui.Color.B, utils.get_alpha_to_set(ui, alpha_modifier))

    for _, new_ui in ui:GetDescendants() do

        local color = new_ui.Color

        if not color then

            continue
        end

        if new_ui.ClassName == `UILabel` then

            color = new_ui.TextColor
            new_ui.TextColor = Color.New(color.R, color.G, color.B, utils.get_alpha_to_set(new_ui, alpha_modifier))
            continue
        end

        new_ui.Color = Color.New(color.R, color.G, color.B, utils.get_alpha_to_set(new_ui, alpha_modifier))
    end
end

function utils.position(ui: UIField, pos: Vector2)

    ui.PositionOffset = pos
end

function utils.scale(ui: UIField, size: Vector2)

    ui.SizeOffset = size
end

function utils.new_label(parent: Instance, pos: Vector2, size: Vector2, text: string, text_color: Color, text_size: number): (UILabel)

    text = text or `No Text Was Given!`
    text_color = text_color ~= nil and text_color or Color.New(1, 1, 1, 0.75)
    local label: UILabel = Instance.New("UILabel")
    label.PositionRelative = Vector2.New(0, 0)
    label.SizeRelative = Vector2.New(0, 0)
    label.Name = text
    label.Text = text
    label.TextColor = text_color
    label.FontSize = utils.get_font_size(text_size)
    label.FontAsset = utils.get_font()
    label.Color = Color.New(0, 0, 0, 0)
    label.Parent = parent
    utils.position(label, pos)
    utils.scale(label, size)

    return label
end

function utils.new_button(parent: Instance, pos: Vector2, size: Vector2, name: string, background_color: Color): (UIButton)

    name = name or `No Name`
    background_color = background_color ~= nil and background_color or Color.New(0, 0, 0, 0.49)

    local button: UIButton = Instance.New("UIButton")
    button.PositionRelative = Vector2.New(0, 0)
    button.SizeRelative = Vector2.New(0, 0)
    button.Name = name
    button.Text = ``
    button.Color = background_color
    button.FontAsset = utils.get_font()
    button.Parent = parent
    utils.position(button, pos)
    utils.scale(button, size)

    return button
end

function utils.new_image(parent: Instance, pos: Vector2, size: Vector2, name: string, image_id: number): (UIImage)

    name = name or `No Name`
    image_id = image_id or 0
    local image_asset: PTImageAsset = PTImageAsset.New()
    image_asset.ImageID = 281400
    image_asset.ImageType = Enums.ImageType.Asset
    local image: UIImage = Instance.New("UIImage")
    image.PositionRelative = Vector2.New(0, 0)
    image.SizeRelative = Vector2.New(0, 0)
    image.Color = Color.White
    image.Name = name
    image.Parent = parent
    image.Image = image_asset
    image.StretchMode = Enums.ImageStretchMode.Centered
    utils.position(image, pos)
    utils.scale(image, size)

    return image
end

function utils.new_view(parent: Instance, pos: Vector2, size: Vector2, name: string, background_color: Color): (UIView)

    name = name or `No Name`
    background_color = background_color ~= nil and background_color or Color.New(0, 0, 0, 0.49)
    local view: UIView = Instance.New("UIView")
    view.PositionRelative = Vector2.New(0, 0)
    view.SizeRelative = Vector2.New(0, 0)
    view.Name = name
    view.Color = background_color
    view.Parent = parent
    utils.position(view, pos)
    utils.scale(view, size)

    return view
end

function utils.new_uihlayout(parent: Instance, pos: Vector2, size: Vector2, name: string): (UIHLayout)

    name = name or `No Name`
    local uihlayout = Instance.New("UIHLayout")
    uihlayout.PositionRelative = Vector2.New(0, 0)
    uihlayout.SizeRelative = Vector2.New(0, 0)
    uihlayout.Name = name
    uihlayout.Parent = parent
    utils.position(uihlayout, pos)
    utils.scale(uihlayout, size)

    return uihlayout
end

function utils.new_uiscroller(parent: Instance, pos: Vector2, size: Vector2, name: string): (UIScrollView)

    name = name or `No Name`
    local uiscroller = Instance.New(`UIScrollView`)
    uiscroller.PositionRelative = Vector2.New(0, 0)
    uiscroller.SizeRelative = Vector2.New(0, 0)
    uiscroller.Name = name
    uiscroller.Parent = parent
    utils.position(uiscroller, pos)
    utils.scale(uiscroller, size)

    return uiscroller
end

function utils.new_uihflow(parent: Instance, pos: Vector2, size: Vector2, name: string): (UIHFlow)

    name = name or `No Name`
    local hflow = Instance.New(`UIHFlow`)
    hflow.PositionRelative = Vector2.New(0, 0)
    hflow.SizeRelative = Vector2.New(0, 0)
    hflow.Name = name
    hflow.Parent = parent
    utils.position(hflow, pos)
    utils.scale(hflow, size)

    return hflow
end

function utils.new_pivot(parent: Instance, pos: Vector2, name: string): (UIView)

    return utils.new_view(parent, pos, Vector2.New(0, 0), name)
end

function utils.new_gui(name: string): (GUI)

    name = name or `No Name`

    local gui: GUI = Instance.New("GUI")
    gui.Name = name

    return gui
end

return utils
