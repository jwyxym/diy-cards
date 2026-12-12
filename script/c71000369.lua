-- 女神的魔法·天之力
-- id: 71000369
-- setcode: 0x3e13

local s, id = GetID()
local SET_MAGIC = 0x3e13

function s.initial_effect(c)
    -- ① 自己场上有12星/12阶：以场上1只怪兽为对象，攻守上升原本数值的一半
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_ATKCHANGE + CATEGORY_DEFCHANGE)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con)
    e1:SetTarget(s.tg)
    e1:SetOperation(s.op)
    c:RegisterEffect(e1)

    -- ② 墓地：把这张卡除外，自己墓地任意数量「女神的魔法」回卡组，之后每2张抽1
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TODECK + CATEGORY_DRAW)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1, id + 1)
    e2:SetCost(s.gycost)
    e2:SetTarget(s.gytg)
    e2:SetOperation(s.gyop)
    c:RegisterEffect(e2)
end

-- ========== ① ==========
function s.cfilter(c)
    return c:IsFaceup() and (c:IsLevel(12) or c:IsRank(12))
end

function s.con(e, tp, eg, ep, ev, re, r, rp)
    return Duel.IsExistingMatchingCard(s.cfilter, tp, LOCATION_MZONE, 0, 1, nil)
end

function s.tg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
    if chk == 0 then
        return Duel.IsExistingTarget(Card.IsFaceup, tp, LOCATION_MZONE, LOCATION_MZONE, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    Duel.SelectTarget(tp, Card.IsFaceup, tp, LOCATION_MZONE, LOCATION_MZONE, 1, 1, nil)
    Duel.SetOperationInfo(0, CATEGORY_ATKCHANGE, nil, 1, 0, LOCATION_MZONE)
end

function s.op(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
    local atk = math.floor(tc:GetBaseAttack() / 2)
    local def = math.floor(tc:GetBaseDefense() / 2)
    if atk ~= 0 then
        local e1 = Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(atk)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
        tc:RegisterEffect(e1)
    end
    if def ~= 0 then
        local e2 = Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_UPDATE_DEFENSE)
        e2:SetValue(def)
        e2:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
        tc:RegisterEffect(e2)
    end
end

-- ========== ② ==========
function s.gycost(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then return e:GetHandler():IsAbleToRemoveAsCost() end
    Duel.Remove(e:GetHandler(), POS_FACEUP, REASON_COST)
end

function s.gyfilter(c, e)
    return c:IsLocation(LOCATION_GRAVE) and c:IsSetCard(SET_MAGIC) and c:IsAbleToDeck()
        and c ~= e:GetHandler()
end

function s.gytg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.gyfilter(chkc, e) end
    if chk == 0 then
        return Duel.IsExistingTarget(s.gyfilter, tp, LOCATION_GRAVE, 0, 1, nil, e)
    end
    local maxn = Duel.GetMatchingGroup(s.gyfilter, tp, LOCATION_GRAVE, 0, nil, e):GetCount()
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
    Duel.SelectTarget(tp, s.gyfilter, tp, LOCATION_GRAVE, 0, 1, maxn, nil, e)
    Duel.SetOperationInfo(0, CATEGORY_TODECK, nil, 1, tp, LOCATION_GRAVE)
end

function s.gyop(e, tp, eg, ep, ev, re, r, rp)
    local tg = Duel.GetChainInfo(0, CHAININFO_TARGET_CARDS)
    if not tg then return end
    local g = Group.CreateGroup()
    local tc = tg:GetFirst()
    while tc do
        if tc:IsRelateToEffect(e) then g:AddCard(tc) end
        tc = tg:GetNext()
    end
    if g:GetCount() == 0 then return end
    local n = g:GetCount()
    Duel.SendtoDeck(g, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    local d = math.floor(n / 2)
    if d > 0 then
        Duel.Draw(tp, d, REASON_EFFECT)
    end
end
