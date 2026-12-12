-- 「霸道十二星天」·莉布拉·星乙女
-- id: 71010363

local s, id = GetID()
local LIBRA_ID = 71000278 -- 十二星天·莉布拉
local SCALE_ID = 71010284 -- 霸道十二星天·天秤的莉布拉
local LUFAS_ID = 71000242 -- 露法丝·玛法尔

function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 全局监测：记录「天秤的莉布拉」本回合是否进行过战斗
    -- 同时挂 BATTLE_START 和 BATTLED 两个事件，哪个客户端能收到都能打上标记
    if not s.global_check then
        s.global_check = true
        local ge1 = Effect.GlobalEffect()
        ge1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_CONTINUOUS)
        ge1:SetCode(EVENT_BATTLE_START)
        ge1:SetOperation(s.checkop)
        Duel.RegisterEffect(ge1, 0)

        local ge2 = Effect.GlobalEffect()
        ge2:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_CONTINUOUS)
        ge2:SetCode(EVENT_BATTLED)
        ge2:SetOperation(s.checkop)
        Duel.RegisterEffect(ge2, 0)
    end

    -- 1. 基础超量召唤：12星怪兽×4
    aux.AddXyzProcedure(c, nil, 12, 4)

    -- 2. 特殊重叠召唤：在自己场上的「十二星天·莉布拉」上面重叠
    local e_special = Effect.CreateEffect(c)
    e_special:SetDescription(aux.Stringid(id, 2))
    e_special:SetType(EFFECT_TYPE_FIELD)
    e_special:SetCode(EFFECT_SPSUMMON_PROC)
    e_special:SetProperty(EFFECT_FLAG_UNCOPYABLE + EFFECT_FLAG_CANNOT_DISABLE)
    e_special:SetRange(LOCATION_EXTRA)
    e_special:SetValue(SUMMON_TYPE_XYZ)
    e_special:SetCountLimit(1, id + 100)
    e_special:SetCondition(s.xyzcon1)
    e_special:SetTarget(s.xyztg1)
    e_special:SetOperation(s.xyzop1)
    c:RegisterEffect(e_special)

    -- 规则上视为「十二星天·莉布拉」
    local e_alias = Effect.CreateEffect(c)
    e_alias:SetType(EFFECT_TYPE_SINGLE)
    e_alias:SetProperty(EFFECT_FLAG_CANNOT_DISABLE + EFFECT_FLAG_UNCOPYABLE)
    e_alias:SetCode(EFFECT_ADD_CODE)
    e_alias:SetValue(LIBRA_ID)
    c:RegisterEffect(e_alias)

    -- ● 1回合1次，自己或对方回合把这张卡解放才能发动。对方场上的怪兽全部破坏。
    local e_quick = Effect.CreateEffect(c)
    e_quick:SetDescription(aux.Stringid(id, 0))
    e_quick:SetCategory(CATEGORY_DESTROY)
    e_quick:SetType(EFFECT_TYPE_QUICK_O)
    e_quick:SetCode(EVENT_FREE_CHAIN)
    e_quick:SetRange(LOCATION_MZONE)
    e_quick:SetCountLimit(1)
    e_quick:SetCondition(s.rscon)
    e_quick:SetCost(s.rscost)
    e_quick:SetTarget(s.rstg)
    e_quick:SetOperation(s.rsop)
    c:RegisterEffect(e_quick)

    -- ● 攻击宣言破坏
    local e_atk = Effect.CreateEffect(c)
    e_atk:SetDescription(aux.Stringid(id, 1))
    e_atk:SetCategory(CATEGORY_DESTROY)
    e_atk:SetType(EFFECT_TYPE_TRIGGER_O + EFFECT_TYPE_FIELD)
    e_atk:SetCode(EVENT_ATTACK_ANNOUNCE)
    e_atk:SetRange(LOCATION_MZONE)
    e_atk:SetCondition(s.descon)
    e_atk:SetTarget(s.destg)
    e_atk:SetOperation(s.desop)
    c:RegisterEffect(e_atk)

    -- ①：离场后结束阶段苏生
    local e7 = Effect.CreateEffect(c)
    e7:SetDescription(aux.Stringid(id, 3))
    e7:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e7:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e7:SetCode(EVENT_PHASE + PHASE_END)
    e7:SetProperty(EFFECT_FLAG_DELAY)
    e7:SetRange(LOCATION_GRAVE + LOCATION_REMOVED)
    e7:SetCountLimit(1)
    e7:SetCondition(s.spcon)
    e7:SetTarget(s.sptg)
    e7:SetOperation(s.spop)
    c:RegisterEffect(e7)

    -- ②：没有「十二星天·莉布拉」作为素材的场合，攻守变0
    local e8 = Effect.CreateEffect(c)
    e8:SetType(EFFECT_TYPE_SINGLE)
    e8:SetCode(EFFECT_SET_ATTACK)
    e8:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e8:SetRange(LOCATION_MZONE)
    e8:SetCondition(s.nomatcon)
    e8:SetValue(0)
    c:RegisterEffect(e8)

    local e9 = e8:Clone()
    e9:SetCode(EFFECT_SET_DEFENSE)
    c:RegisterEffect(e9)
end

-- 全局监测：只取攻击者/被攻击者，绝不碰 eg，避免 nil 报错
function s.checkop(e, tp, eg, ep, ev, re, r, rp)
    local a = Duel.GetAttacker()
    local d = Duel.GetAttackTarget()
    if a and a:IsCode(SCALE_ID) then
        Duel.RegisterFlagEffect(a:GetControler(), id, RESET_PHASE + PHASE_END, 0, 1)
    end
    if d and d:IsCode(SCALE_ID) then
        Duel.RegisterFlagEffect(d:GetControler(), id, RESET_PHASE + PHASE_END, 0, 1)
    end
end

-- 可用来重叠的素材：12星的普通莉布拉 或 12阶的天秤莉布拉（规则同名）
function s.matfilter1(c)
    return c:IsFaceup() and c:IsCode(LIBRA_ID)
        and (c:IsLevel(12) or (c:IsType(TYPE_XYZ) and c:GetRank() == 12))
end

function s.xyzcon1(e, c)
    if c == nil then return true end
    local tp = c:GetControler()
    return Duel.GetFlagEffect(tp, id) > 0
        and Duel.IsExistingMatchingCard(s.matfilter1, tp, LOCATION_MZONE, 0, 1, nil)
end

function s.xyztg1(e, tp, eg, ep, ev, re, r, rp, chk, c)
    if chk == 0 then
        return Duel.GetFlagEffect(tp, id) > 0
            and Duel.IsExistingMatchingCard(s.matfilter1, tp, LOCATION_MZONE, 0, 1, nil)
    end
    return true
end

function s.xyzop1(e, tp, eg, ep, ev, re, r, rp, c)
    c = c or e:GetHandler()
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_XMATERIAL)
    local g = Duel.SelectMatchingCard(tp, s.matfilter1, tp, LOCATION_MZONE, 0, 1, 1, nil)
    if g:GetCount() > 0 then
        c:SetMaterial(g)
        Duel.Overlay(c, g)
    end
end

-- 素材里是否有「十二星天·莉布拉」（普通版或天秤版都算，天秤规则同名）
function s.ismat(c)
    return c:IsCode(LIBRA_ID) or c:IsCode(SCALE_ID)
end

function s.matcon(e)
    return e:GetHandler():GetOverlayGroup():IsExists(s.ismat, 1, nil)
end

function s.nomatcon(e)
    return not s.matcon(e)
end

-- ========== ● 解放炸全场 ==========
function s.rscon(e, tp, eg, ep, ev, re, r, rp)
    return s.matcon(e)
end

function s.rscost(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then return e:GetHandler():IsReleasable() end
    Duel.Release(e:GetHandler(), REASON_COST)
end

function s.rstg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(nil, tp, 0, LOCATION_MZONE, 1, nil)
    end
    local g = Duel.GetMatchingGroup(nil, tp, 0, LOCATION_MZONE, nil)
    Duel.SetOperationInfo(0, CATEGORY_DESTROY, g, g:GetCount(), 0, 0)
end

function s.rsop(e, tp, eg, ep, ev, re, r, rp)
    local g = Duel.GetMatchingGroup(nil, tp, 0, LOCATION_MZONE, nil)
    if g:GetCount() > 0 then
        Duel.Destroy(g, REASON_EFFECT)
    end
end

-- ========== ● 攻击宣言破坏 ==========
function s.descon(e, tp, eg, ep, ev, re, r, rp)
    if not s.matcon(e) then return false end
    local a = Duel.GetAttacker()
    local d = Duel.GetAttackTarget()
    if not a then return false end
    if a:GetControler() ~= tp then return false end
    if not d or d:GetControler() == tp then return false end
    if not (a == e:GetHandler() or a:IsCode(LUFAS_ID)) then return false end
    return Duel.IsExistingMatchingCard(Card.IsCode, tp, LOCATION_MZONE, 0, 1, nil, LUFAS_ID)
end

function s.destg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        local d = Duel.GetAttackTarget()
        return d ~= nil and d:IsRelateToBattle()
    end
    local d = Duel.GetAttackTarget()
    Duel.SetTargetCard(d)
    Duel.SetOperationInfo(0, CATEGORY_DESTROY, d, 1, 1 - tp, LOCATION_MZONE)
end

function s.desop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local d = Duel.GetFirstTarget()
    if d and d:IsRelateToBattle() and d:IsLocation(LOCATION_MZONE) then
        Duel.Destroy(d, REASON_EFFECT)
    end
    if c:IsRelateToEffect(e) then
        local e1 = Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_CANNOT_ATTACK)
        e1:SetProperty(EFFECT_FLAG_OATH)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
        c:RegisterEffect(e1)
    end
end

-- ========== ① 结束阶段苏生 ==========
function s.spcon(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    return c:GetTurnID() == Duel.GetTurnCount() and c:IsPreviousLocation(LOCATION_MZONE)
end

function s.spfilter(c, e, tp)
    return c:IsCode(LIBRA_ID) and c:IsLevel(12)
end

function s.sptg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and Duel.IsExistingMatchingCard(s.spfilter, tp, LOCATION_GRAVE + LOCATION_REMOVED, 0, 1, nil, e, tp)
    end
    Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, nil, 1, tp, LOCATION_GRAVE + LOCATION_REMOVED)
end

function s.spop(e, tp, eg, ep, ev, re, r, rp)
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
    local g = Duel.GetMatchingGroup(s.spfilter, tp, LOCATION_GRAVE + LOCATION_REMOVED, 0, nil, e, tp)
    if g:GetCount() == 0 then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
    local sg = g:Select(tp, 1, 1, nil)
    if sg:GetCount() > 0 then
        Duel.SpecialSummon(sg:GetFirst(), 0, tp, tp, true, true, POS_FACEUP)
    end
end
