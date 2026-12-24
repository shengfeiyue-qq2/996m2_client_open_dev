LookPlayerData = LookPlayerData or {}

function LookPlayerData.Init()
    LookPlayerData._playerData = {}
    LookPlayerData._equipPosDatas = {}
    LookPlayerData._equipMakeIndexDatas = {}

    -- 称号数据
    LookPlayerData._titleData = {}
    -- 激活的称号
    LookPlayerData._titleActive = nil

    -- 查看他人装备位属性组数据
    LookPlayerData._equipPosAttrDatas = {}
    LookPlayerData._equipPosAttrValueMap = nil
    -- 装备位属性数据归属userID
    LookPlayerData._equipPosAttrUserID = nil

    LookPlayerData.RegisterEvent()
end

-- 获取数据时进行清理, 因为在请求时进行清理会出现脚本发送了请求而导致数据没有进行清理的问题
function LookPlayerData.Clear()
    LookPlayerData._playerData = {}
    LookPlayerData._equipPosDatas = {}
    LookPlayerData._equipMakeIndexDatas = {}

    -- 查看他人装备位属性数据
    LookPlayerData._equipPosAttrDatas = {}
    LookPlayerData._equipPosAttrValueMap = nil
    LookPlayerData._equipPosAttrUserID = nil
end

function LookPlayerData.handle_MSG_SC_ROLE_INFO_RESPONSE(data)
    if not data then
        return SL:ShowSystemTips("玩家不在线")
    end

    LookPlayerData.Clear()

    -- 法阵
    LookPlayerData.SetEmbattle(data.embattle)
    
    -- 激活的称号
    LookPlayerData.SetActiveTitle(data.activeTittle)

    -- 装备数据
    LookPlayerData.SetPlayerData(data)

    LookPlayerData.SetTitle(data.titles)

    LookPlayerData.SetPlayerItemData(data.items)

    LookPlayerData.SetPlayerUID(data.userID)

    -- 禁止查看玩家
    if tonumber(SL:GetValue("GAME_DATA","ForbidShowLookLayer")) == 1 then
        return false
    end

    -- 已打开 关闭
    local layerID = data.isHero and UIConst.LAYERID.LookHeroMainGUI or UIConst.LAYERID.LookPlayerMainGUI
    if GUI:GetWindow(nil, layerID) then
        GUI:Win_CloseByID(layerID)
    end

    -- 打开界面
    GUI:SetLayerOpenParam({page = data.pageID})
    GUI:Win_Open(data.isHero and UIConst.LUAFile.LUA_FILE_HERO_LOOK_FRAME or UIConst.LUAFile.LUA_FILE_PLAYER_LOOK_FRAME)
end

function LookPlayerData.SetTitle(data)
    LookPlayerData._titleData = data
end

function LookPlayerData.GetTitle()
    return LookPlayerData._titleData
end

function LookPlayerData.SetActiveTitle(titleID)
    LookPlayerData._titleActive = titleID
end

function LookPlayerData.GetActiveTitle()
    return LookPlayerData._titleActive ~= -1 and LookPlayerData._titleActive or nil
end

function LookPlayerData.FindEquipDataByPos(pos)
    local makeIndex = LookPlayerData._equipPosDatas and LookPlayerData._equipPosDatas[pos]
    if makeIndex then
        return LookPlayerData.GetEquipDataByMakeIndex(makeIndex)
    else
        return nil
    end
end

function LookPlayerData.GetEquipData()
    return LookPlayerData._equipMakeIndexDatas or {}
end

function LookPlayerData.GetEquipDataByMakeIndex(makeIndex)
    return LookPlayerData._equipMakeIndexDatas[makeIndex]
end

function LookPlayerData.GetEquipPosData()
    return LookPlayerData._equipPosDatas
end

function LookPlayerData.SetPlayerData(data)
    LookPlayerData._playerData.Job               = data.job
    LookPlayerData._playerData.Name              = data.userName
    LookPlayerData._playerData.Sex               = data.sex
    LookPlayerData._playerData.Hair              = data.hair
    LookPlayerData._playerData.Color             = data.nameColor
    LookPlayerData._playerData.GuildName         = data.guildName or ""
    LookPlayerData._playerData.RankName          = data.rankName or ""
    LookPlayerData._playerData.Level             = data.level or 0
    LookPlayerData._playerData.SndaItemBoxOpened = data.SndaItemBoxOpened
end

function LookPlayerData.SetPlayerItemData(items)
    for _, itemData in pairs(items or {}) do
        LookPlayerData._equipPosDatas[itemData.Where] = itemData.MakeIndex
        LookPlayerData._equipMakeIndexDatas[itemData.MakeIndex] = itemData
    end
end

function LookPlayerData.GetPlayerData()
    return LookPlayerData._playerData
end

function LookPlayerData.SetPlayerUID(uid)
    LookPlayerData._uID = uid or LookPlayerData._uID
end

function LookPlayerData.GetPlayerUID()
    return LookPlayerData._uID
end

function LookPlayerData.GetPlayerLevel()
    return LookPlayerData._playerData.Level or 0
end
-- 当前查看玩家职业
function LookPlayerData.GetLookPlayerJob()
    return LookPlayerData._playerData.Job
end

function LookPlayerData.GetPlayerName()
    return LookPlayerData._playerData.Name
end

function LookPlayerData.GetPlayerSex()
    return LookPlayerData._playerData.Sex
end

function LookPlayerData.GetPlayerHair()
    return LookPlayerData._playerData.Hair
end

function LookPlayerData.GetPlayerNameColor()
    return LookPlayerData._playerData.Color
end

function LookPlayerData.GetPlayerGuildName()
    return LookPlayerData._playerData.GuildName or ""
end

function LookPlayerData.GetPlayerGuildRankName()
    return LookPlayerData._playerData.RankName or ""
end

function LookPlayerData.SetEmbattle(embattle)
    LookPlayerData._embattle = embattle
end

function LookPlayerData.GetEmbattle()
    return LookPlayerData._embattle
end

function LookPlayerData.GetBestRingsOpenState()
    return LookPlayerData._playerData.SndaItemBoxOpened
end

local function isSameUserID(id1, id2)
    return id1 and id2 and tostring(id1) == tostring(id2)
end

-- 查看他人装备位属性数据更新 比对userID 与当前数据归属不一致(换查看目标)时清空旧数据
function LookPlayerData.UpdateEquipPosAttrDatas(data)
    local userID = data and data.userID
    if LookPlayerData._equipPosAttrUserID and userID
        and not isSameUserID(userID, LookPlayerData._equipPosAttrUserID) then
        LookPlayerData._equipPosAttrDatas = {}
        LookPlayerData._equipPosAttrValueMap = nil
    end
    LookPlayerData._equipPosAttrUserID = userID or LookPlayerData._equipPosAttrUserID

    local posAttrDatas = LookPlayerData._equipPosAttrDatas
    if not data or not next(data) or not data.PosId then
        LookPlayerData._equipPosAttrDatas = {}
        LookPlayerData._equipPosAttrValueMap = nil
        return
    end

    if data.PosId == -1 then -- 所有装备位属性
       LookPlayerData._equipPosAttrDatas = data
       LookPlayerData._equipPosAttrValueMap = nil -- 全量更新 清理属性串缓存
    elseif data.PosId then  -- 单个装备位属性
        local activeGroup = posAttrDatas and posAttrDatas.ActiveGroup
        local groupValue = posAttrDatas and posAttrDatas.GroupValue
        if activeGroup then
            activeGroup[data.PosId + 1] = data.ActiveGroup and data.ActiveGroup[1] or ""
        end
        if groupValue then
            groupValue[data.PosId + 1] = data.GroupValue and data.GroupValue[1] or {}
        end
        if LookPlayerData._equipPosAttrValueMap and LookPlayerData._equipPosAttrValueMap[data.PosId] then
            LookPlayerData._equipPosAttrValueMap[data.PosId] = nil
        end
    end
end

-- 获取查看他人装备位属性串 校验数据归属与当前查看目标一致
function LookPlayerData.GetEquipPosAttrValueByPosId(posId)
    if not isSameUserID(LookPlayerData.GetPlayerUID(), LookPlayerData._equipPosAttrUserID) then
        return ""
    end

    if not posId then
        return ""
    end

    if not LookPlayerData._equipPosAttrValueMap then
        LookPlayerData._equipPosAttrValueMap = {}
    end

    if not LookPlayerData._equipPosAttrValueMap[posId] then
        local posAttrDatas   = LookPlayerData._equipPosAttrDatas
        if not posAttrDatas or not next(posAttrDatas) then
            return ""
        end
        local activeGroupMap = posAttrDatas.ActiveGroup
        local groupValueMap  = posAttrDatas.GroupValue
        local activeGroupS   = activeGroupMap and activeGroupMap[posId + 1] or ""
        local groupValueT   = groupValueMap and groupValueMap[posId + 1]
        local attrValueS    = ""
        for _, groupId in ipairs(SL:GetSplitArray(activeGroupS, ",")) do
            if tonumber(groupId) then
                local groupValue = groupValueT and groupValueT[tonumber(groupId)] or ""
                attrValueS = string.format("%s%s%s", attrValueS, (attrValueS ~= "" and groupValue ~= "") and "|" or "", groupValue)
            end
        end
        LookPlayerData._equipPosAttrValueMap[posId] = attrValueS
    end
    return LookPlayerData._equipPosAttrValueMap[posId]
end

function LookPlayerData.RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_LOOK_PLAYER_EQUIP_POS_ATTR_VALUE_RESPONSE, "LookPlayerData", LookPlayerData.UpdateEquipPosAttrDatas)
end

return LookPlayerData