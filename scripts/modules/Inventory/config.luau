-- This Source Code Form is subject to the terms of the Mozilla Public
-- License, v. 2.0. If a copy of the MPL was not distributed with this
-- file, You can obtain one at https://mozilla.org/MPL/2.0/.

return {

    -- |Toggles| --
    dragging = true,
    backpack = true, -- if disabled then items in backpack will automatically be added once a hotbar slot opens up.
    custom_inventory = true,

    hotbar_size = 6,
    toggle_key = Enums.KeyCode.QuoteLeft, -- QuoteLeft/Tilde is what polytoria uses.
    nothing_image_id = 281400,

    -- |Colors| -- 
    view_background = Color.New(0, 0, 0, 0.49),
    text_color = Color.New(1, 1, 1, 0.75),
    text_background_color = Color.New(0, 0, 0, 0),
    unequipped_color = Color.New(0, 0, 0, 0.49),
    unequipped_border_color = Color.New(0, 0, 0, 0),
    equipped_color = Color.FromRGB(0, 151, 255, 255),
    equipped_border_color = Color.FromRGB(216, 235, 255, 255),

    -- |Font| -- 
    font_preset = Enums.FontPreset.Montserrat,
    font_weight = Enums.FontWeight.SemiBold,

    -- |Sizes| --
    main_frame_sizeoffset = Vector2.New(380, 187),
    main_frame_sizerelative = Vector2.New(0, 0),
    main_frame_closing_sizeoffset = Vector2.New(380, 149.6),
    main_frame_closing_sizerelative = Vector2.New(0, 0),
    nothing_image_sizeoffset = Vector2.New(185, 126),
    nothing_image_sizerelative = Vector2.New(0, 0),
    nothing_label_sizeoffset = Vector2.New(0, 21),
    nothing_label_sizerelative = Vector2.New(1, 0),
    close_label_sizeoffset = Vector2.New(0, 21),
    close_label_sizerelative = Vector2.New(1, 0),
    tool_layout_sizeoffset = Vector2.New(0, 84),
    tool_layout_sizerelative = Vector2.New(1, 0),
    backpack_scroller_sizeoffset = Vector2.New(364, 171),
    backpack_scroller_sizerelative = Vector2.New(0, 0),
    backpack_flow_sizeoffset = Vector2.New(364, 0),
    backpack_flow_sizerelative = Vector2.New(0, 0),
    tool_button_sizeoffset = Vector2.New(84, 84),
    tool_button_sizerelative = Vector2.New(0, 0),
    tool_name_sizeoffset = Vector2.New(68, 68),
    tool_name_sizerelative = Vector2.New(0, 0),
    tool_id_sizeoffset = Vector2.New(44, 21),
    tool_id_sizerelative = Vector2.New(0, 0),
    tool_image_sizeoffset = Vector2.New(68, 68),
    tool_image_sizerelative = Vector2.New(0, 0),

    -- |Positions| --
    inv_pivot1_positionoffset = Vector2.New(0, 0),
    inv_pivot1_positionrelative = Vector2.New(0.5, 1),
    inv_pivot2_positionoffset = Vector2.New(0, -172),
    inv_pivot2_positionrelative = Vector2.New(0, -172),
    main_frame_positionoffset = Vector2.New(0, 0),
    main_frame_positionrelative = Vector2.New(0, 0),
    nothing_image_positionoffset = Vector2.New(0, 8.5),
    nothing_image_positionrelative = Vector2.New(0.5, 0),
    nothing_label_positionoffset = Vector2.New(0, 121),
    nothing_label_positionrelative = Vector2.New(0.5, 0),
    close_label_positionoffset = Vector2.New(0, 144),
    close_label_positionrelative = Vector2.New(0.5, 0),
    tool_layout_positionoffset = Vector2.New(0, -164),
    tool_layout_positionrelative = Vector2.New(0.5, 1),
    backpack_scroller_positionoffset = Vector2.New(0, 0),
    backpack_scroller_positionrelative = Vector2.New(0.5, 0.5),
    backpack_flow_positionoffset = Vector2.New(0, 0),
    backpack_flow_positionrelative = Vector2.New(0, 0),
    tool_button_positionoffset = Vector2.New(0, 0),
    tool_button_positionrelative = Vector2.New(0, 0),
    tool_name_positionoffset = Vector2.New(0, 0),
    tool_name_positionrelative = Vector2.New(0.5, 0.5),
    tool_id_positionoffset = Vector2.New(8, 55),
    tool_id_positionrelative = Vector2.New(0, 0),
    tool_image_positionoffset = Vector2.New(0, 0),
    tool_image_positionrelative = Vector2.New(0.5, 0.5),

    -- |PivotPoints| --
    inv_pivot1_pivotpoint = Vector2.New(0, 0),
    inv_pivot2_pivotpoint = Vector2.New(0, 0),
    main_frame_pivotpoint = Vector2.New(0.5, 1),
    nothing_image_pivotpoint = Vector2.New(0.5, 0),
    nothing_label_pivotpoint = Vector2.New(0.5, 0),
    close_label_pivotpoint = Vector2.New(0.5, 0),
    tool_layout_pivotpoint = Vector2.New(0.5, 0),
    backpack_scroller_pivotpoint = Vector2.New(0.5, 0.5),
    backpack_flow_pivotpoint = Vector2.New(0.5, 0.5),
    tool_button_pivotpoint = Vector2.New(0.5, 0.5),
    tool_name_pivotpoint = Vector2.New(0.5, 0.5),
    tool_id_pivotpoint = Vector2.New(0, 0),
    tool_image_pivotpoint = Vector2.New(0.5, 0.5),

    -- |Corner Radius| --
    main_frame_cornerradius = 8,
    tool_button_cornerradius = 8,

    -- |Border Widths| -- 
    unequipped_borderwidth = 0,
    equipped_borderwidth = 4,

    -- |Alignment| --
    tool_idx_halignment = Enums.HorizontalAlignment.Left,
    tool_idx_valignment = Enums.VerticalAlignment.Top,

    -- |Text| -- 
    nothing_label_textsize = 16,
    nothing_label_text = `Nothing in Inventory`,
    close_label_textsize = 12,
    close_label_text = "Press ` to close",

    tool_layout_childalignment = Enums.UILayoutAlignment.Center,
    tool_layout_spacing = 8,
    backpack_flow_spacing = 4,

    inputs = {
        [Enums.KeyCode.Key1] = 0,
        [Enums.KeyCode.Key2] = 1,
        [Enums.KeyCode.Key3] = 2,
        [Enums.KeyCode.Key4] = 3,
        [Enums.KeyCode.Key5] = 4,
        [Enums.KeyCode.Key6] = 5,
        [Enums.KeyCode.Key7] = 6,
        [Enums.KeyCode.Key8] = 7,
        [Enums.KeyCode.Key9] = 8,
        [Enums.KeyCode.Key0] = 9,
    },
}
