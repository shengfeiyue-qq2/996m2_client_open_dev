local ui = {}
function ui.init(parent)
	-- Create Button_type_cell
	local Button_type_cell = GUI:Button_Create(parent, "Button_type_cell", 0.00, 0.00, "res/private/main/assist/near_panel/type_2_1.png")
	GUI:Button_loadTexturePressed(Button_type_cell, "res/private/main/assist/near_panel/type_2_2.png")
	GUI:Button_loadTextureDisabled(Button_type_cell, "res/private/main/assist/near_panel/type_2_2.png")
	GUI:Button_setScale9Slice(Button_type_cell, 15, 15, 11, 11)
	GUI:setContentSize(Button_type_cell, 97, 23)
	GUI:setIgnoreContentAdaptWithSize(Button_type_cell, false)
	GUI:Button_setTitleText(Button_type_cell, "")
	GUI:Button_setTitleColor(Button_type_cell, "#ffffff")
	GUI:Button_setTitleFontSize(Button_type_cell, 14)
	GUI:Button_titleEnableOutline(Button_type_cell, "#000000", 1)
	GUI:setChineseName(Button_type_cell, "附近对象_类型_按钮")
	GUI:setAnchorPoint(Button_type_cell, 0.50, 0.50)
	GUI:setTouchEnabled(Button_type_cell, true)
	GUI:setTag(Button_type_cell, 201)
end
return ui
