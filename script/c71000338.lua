-- 十二星天·卡尔基诺斯
-- id: 71000338
-- setcode: 0x3e14

local s, id = GetID()
local SET_ZODIAC = 0x3e14

function s.initial_effect(c)
    -- ①：1回合1次，自己场上没有「十二星天」怪兽存在的场合，这张卡可以从手卡特殊召唤。或者把自己场上1只「十二星天」怪兽解放，这张卡可以从手卡特殊召唤。这个效果特殊召唤成功后，直到回合结束时自己不是12星怪兽不能从手卡特殊召唤。
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE + EFFECT_FLAG_CANNOT_DISABLE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ②：只要这张卡在怪兽区域存在，对方不能把其他怪兽作为攻击对象。
    local e2 = Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(LOCATION_MZONE, 0)
    e2:SetTarget(s.atktg)
    e2:SetValue(1)
    c:RegisterEffect(e2)
end

-- 「十二星天」怪兽过滤器
function s.zfilter(c)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
end

-- ========== ① 特召逻辑 ==========
function s.spcon(e, c)
    if c == nil then return true end
    local tp = c:GetControler()
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return false end
    
    if not Duel.IsExistingMatchingCard(s.zfilter, tp, LOCATION_MZONE, 0, 1, nil) then
        return true
    end
    return Duel.CheckReleaseGroup(tp, s.zfilter, 1, nil)
end

function s.sptg(e, tp, eg, ep, ev, re, r, rp, chk, c)
    if chk == 0 then return true end
    local g = Duel.GetReleaseGroup(tp):Filter(s.zfilter, nil)
    if g:GetCount() > 0 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_RELEASE)
        local sg = g:Select(tp, 1, 1, nil)
        if sg:GetCount() > 0 then
            sg:KeepAlive()
            e:SetLabelObject(sg)
            return true
        end
        return false
    end
    return true
end

function s.spop(e, tp, eg, ep, ev, re, r, rp, c)
    local sg = e:GetLabelObject()
    if sg then
        Duel.Release(sg, REASON_COST)
        sg:DeleteGroup()
    end
    
    -- 特召成功后，赋予手卡特召自肃
    local e_restrict = Effect.CreateEffect(c)
    e_restrict:SetType(EFFECT_TYPE_FIELD)
    e_restrict:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e_restrict:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e_restrict:SetTargetRange(1, 0)
    e_restrict:SetTarget(s.splimit)
    e_restrict:SetReset(RESET_PHASE + PHASE_END)
    Duel.RegisterEffect(e_restrict, tp)
end

function s.splimit(e, c, sump, sumtype, sumpos, targetp, se)
    if c:IsLocation(LOCATION_HAND) then
        return not c:IsLevel(12)
    end
    return false
end

-- ========== ② 攻击对象限制 ==========
function s.atktg(e, c)
    -- 过滤自己场上的怪兽，只要不是这张卡本身，就不能成为攻击对象
    return c ~= e:GetHandler()
end