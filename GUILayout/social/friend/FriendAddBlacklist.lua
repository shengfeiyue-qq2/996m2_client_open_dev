FriendAddBlacklist = {}

function FriendAddBlacklist.main()
    local parent = GUI:Win_Create(UIConst.LAYERID.FriendAddBlacklistGUI, 0, 0, 0, 0, false, false, true, true)
    GUI:LoadExport(parent, SL:GetValue("IS_PC_OPER_MODE") and "social/friend/friend_addblacklist_win32" or "social/friend/friend_addblacklist")
    FriendAddBlacklist._ui = GUI:ui_delegate(parent)

    local posX = SL:GetValue("SCREEN_WIDTH") / 2
    local posY = SL:GetValue("IS_PC_OPER_MODE") and SL:GetValue("PC_POS_Y") or SL:GetValue("SCREEN_HEIGHT") / 2
    GUI:setPosition(FriendAddBlacklist._ui["Panel_2"], posX, posY)

    -- 关闭
    GUI:addOnClickEvent(FriendAddBlacklist._ui["Button_close"], function()
        UIOperator:CloseAddBlackListUI()
    end)

    -- 取消
    GUI:addOnClickEvent(FriendAddBlacklist._ui["Button_cancel"], function()
        UIOperator:CloseAddBlackListUI()
    end)

    -- 输入框
    local searchInput = FriendAddBlacklist._ui["TextField_friend_search"]

    -- 添加好友
    GUI:addOnClickEvent(FriendAddBlacklist._ui["Button_ok"], function(sender)
        local inputStr = GUI:TextInput_getString(searchInput)

        -- 输入内容判断是否空
        local searchStr = string.gsub(inputStr, "^%s*(.-)%s*$", "%1")
        if string.len(searchStr) == 0 then
            SL:ShowSystemTips("输入的内容不能为空")
            return
        end

        -- 是玩家自己
        if inputStr == SL:GetValue("USER_NAME") then
            SL:ShowSystemTips("不能添加自己到黑名单")
            return
        end

        -- 已经在黑名单
        if SL:GetValue("SOCIAL_IS_BLACKLIST", inputStr) then
            SL:ShowSystemTips("该玩家已经在你的黑名单中")
            return
        end

        -- 是好友，提醒玩家二次确认
        if SL:GetValue("SOCIAL_IS_FRIEND_BY_NAME", inputStr) then
            local data    = {}
            data.btnType  = 2
            data.str      = string.format("玩家 %s 为你的好友，是否将该玩家从好友列表中删除并加入黑名单?", inputStr)
            data.callback = function(eventType, custom)
                if 1 == eventType then
                    -- 加入黑名单
                    SL:RequestAddBlacklistByName(inputStr)
                end
            end
            UIOperator:OpenCommonTipsUI(data)
        else
            -- 加入黑名单
            SL:RequestAddBlacklistByName(inputStr)
            GUI:delayTouchEnabled(sender)
        end
    end)
end

FriendAddBlacklist.main()