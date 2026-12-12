-- 魔神族的七曜·金的维纳斯
-- id: 71010290

local s, id = GetID()
local DINA_ID = 71000260 -- 迪娜
local LUFAS_ID = 71000242 -- 露法丝
local SET_MAGIC = 0x3e13 -- 女神的魔法

function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 1. 基础超量：12星怪兽×3
    aux.AddXyzProcedure(c, nil, 12, 3)

    -- 2. 特殊重叠：在自己场上的1只12星「露法丝的参谋·迪娜」上重叠
    local e_special = Effect.CreateEffect(c)
    e_special:SetDescription(aux.Stringid(id, 2))
    e_special:SetType(EFFECT_TYPE_FIELD)
    e_special:SetCode(EFFECT_SPSUMMON_PROC)
    e_special:SetProperty(EFFECT_FLAG_UNCOPYABLE + EFFECT_FLAG_CANNOT_DISABLE)
    e_special:SetRange(LOCATION_EXTRA)
    e_special:SetTargetRange(POS_FACEUP_ATTACK, 0)
    e_special:SetValue(SUMMON_TYPE_XYZ) 
    e_special:SetCountLimit(1, id + 100) 
    e_special:SetCondition(s.xyzcon1)
    e_special:SetTarget(s.xyztg1)
    e_special:SetOperation(s.xyzop1)
    c:RegisterEffect(e_special)

    -- 规则上视为同名
    local e_alias = Effect.CreateEffect(c)
    e_alias:SetType(EFFECT_TYPE_SINGLE)
    e_alias:SetProperty(EFFECT_FLAG_CANNOT_DISABLE + EFFECT_FLAG_UNCOPYABLE)
    e_alias:SetCode(EFFECT_ADD_CODE)
    e_alias:SetValue(DINA_ID)
    c:RegisterEffect(e_alias)

    -- ● 攻击宣言转移控制权 + 盖放魔法卡（需有迪娜素材）
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_CONTROL) -- 【修复】删除了导致报错的 CATEGORY_SET
    e1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_ATTACK_ANNOUNCE)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCondition(s.con_eff)
    e1:SetTarget(s.tg_eff)
    e1:SetOperation(s.op_eff)
    c:RegisterEffect(e1)

    -- ①：离场后结束阶段回收迪娜
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_PHASE + PHASE_END)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetRange(LOCATION_GRAVE + LOCATION_REMOVED)
    e2:SetCountLimit(1)
    e2:SetCondition(s.spcon)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)

    -- ②：无素材攻防变0
    local e3 = Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_SET_ATTACK)
    e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCondition(s.nomatcon)
    e3:SetValue(0)
    c:RegisterEffect(e3)

    local e4 = e3:Clone()
    e4:SetCode(EFFECT_SET_DEFENSE)
    c:RegisterEffect(e4)
end

-- 特殊叠放素材筛选
function s.matfilter1(c)
    return c:IsCode(DINA_ID) and c:IsLevel(12) and not c:IsType(TYPE_XYZ)
end

function s.xyzcon1(e, c)
    if c == nil then return true end
    local tp = c:GetControler()
    return Duel.IsExistingMatchingCard(s.matfilter1, tp, LOCATION_MZONE, 0, 1, nil)
end

function s.xyztg1(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then return s.xyzcon1(e, nil) end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_XMATERIAL)
    local g = Duel.SelectMatchingCard(tp, s.matfilter1, tp, LOCATION_MZONE, 0, 1, 1, nil)
    if #g > 0 then
        g:KeepAlive()
        e:SetLabelObject(g)
        return true
    end
    return false
end

function s.xyzop1(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local g = e:GetLabelObject()
    if not g then return end
    local mg = g:Filter(Card.IsLocation, nil, LOCATION_MZONE)
    if mg:GetCount() > 0 then
        c:SetMaterial(mg)
        Duel.Overlay(c, mg) 
    end
    g:DeleteGroup()
end

-- 是否有迪娜作为素材
function s.matcon(e)
    return e:GetHandler():GetOverlayGroup():IsExists(Card.IsCode, 1, nil, DINA_ID)
end

function s.nomatcon(e)
    return not s.matcon(e)
end

-- ========== ● 素材效果：控制权转移 + 盖卡 ==========
function s.con_eff(e, tp, eg, ep, ev, re, r, rp)
    if not s.matcon(e) then return false end
    local a = Duel.GetAttacker()
    local d = Duel.GetAttackTarget()
    
    if a:GetControler() ~= tp then return false end
    if not d or d:GetControler() == tp then return false end
    if not a:IsCode(LUFAS_ID) then return false end
    
    return Duel.IsExistingMatchingCard(Card.IsCode, tp, LOCATION_MZONE, 0, 1, nil, LUFAS_ID)
end

function s.tg_eff(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(1 - tp, LOCATION_MZONE, tp) > 0
            and Duel.GetLocationCount(tp, LOCATION_SZONE) > 0
            and Duel.IsExistingMatchingCard(s.setfilter, tp, LOCATION_DECK, 0, 1, nil)
    end
    Duel.SetOperationInfo(0, CATEGORY_CONTROL, e:GetHandler(), 1, 0, 0)
end

function s.op_eff(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    
    if c:IsRelateToEffect(e) and Duel.GetLocationCount(1 - tp, LOCATION_MZONE, tp) > 0 then
        Duel.GetControl(c, 1 - tp)
    end
    
    if Duel.GetLocationCount(tp, LOCATION_SZONE) > 0 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SET)
        local g = Duel.SelectMatchingCard(tp, s.setfilter, tp, LOCATION_DECK, 0, 1, 1, nil)
        if #g > 0 then
            Duel.SSet(tp, g)
        end
    end
end

function s.setfilter(c)
    return c:IsSetCard(SET_MAGIC) and c:IsSSetable()
end

-- ========== ① 结束阶段回收 ==========
function s.spcon(e, tp, eg, ep, ev, re, r, rp) 
    local c = e:GetHandler()
    return c:GetTurnID() == Duel.GetTurnCount() and c:IsPreviousLocation(LOCATION_MZONE) 
end

function s.spfilter(c, e, tp) 
    return c:IsCode(DINA_ID) and c:IsLevel(12)
end

function s.sptg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(s.spfilter, tp, LOCATION_GRAVE + LOCATION_REMOVED, 0, 1, nil, e, tp)
    end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_GRAVE + LOCATION_REMOVED)
end

function s.spop(e, tp, eg, ep, ev, re, r, rp)
    local g = Duel.GetMatchingGroup(s.spfilter, tp, LOCATION_GRAVE + LOCATION_REMOVED, 0, nil, e, tp)
    if g:GetCount() == 0 then return end
    
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local sg = g:Select(tp, 1, 1, nil)
    if sg:GetCount() > 0 then
        Duel.SendtoHand(sg, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, sg)
    end
end