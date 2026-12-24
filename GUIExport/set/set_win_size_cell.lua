local ui = {}
function ui.init(parent)
	-- Create Panel_item
	local Panel_item = GUI:Layout_Create(parent, "Panel_item", 60.00, 119.00, 114.00, 30.00, false)
	GUI:Layout_setBackGroundColorType(Panel_item, 1)
	GUI:Layout_setBackGroundColor(Panel_item, "#000000")
	GUI:Layout_setBackGroundColorOpacity(Panel_item, 255)
	GUI:setChineseName(Panel_item, "设置分辨率_单分辨率组合")
	GUI:setAnchorPoint(Panel_item, 0.50, 1.00)
	GUI:setTouchEnabled(Panel_item, true)
	GUI:setTag(Panel_item, 302)

	-- Create Image_select
	local Image_select = GUI:Image_Create(Panel_item, "Image_select", 57.00, 30.00, "res/public/1900000678.png")
	GUI:setContentSize(Image_select, 114, 30)
	GUI:setIgnoreContentAdaptWithSize(Image_select, false)
	GUI:setChineseName(Image_select, "设置_单个选中_背景图")
	GUI:setAnchorPoint(Image_select, 0.50, 1.00)
	GUI:setTouchEnabled(Image_select, false)
	GUI:setTag(Image_select, 303)

	-- Create Text_1
	local Text_1 = GUI:Text_Create(Panel_item, "Text_1", 57.00, 15.00, 18, "#ffffff", [[1024x768]])
	GUI:setChineseName(Text_1, "设置_单分辨率_文本")
	GUI:setAnchorPoint(Text_1, 0.50, 0.50)
	GUI:setTouchEnabled(Text_1, false)
	GUI:setTag(Text_1, 304)
	GUI:Text_disableOutLine(Text_1)
end
return ui