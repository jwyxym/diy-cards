-- 女神的魔法·天外的破晓
-- id: 71000314
-- setcode: 0x3e13

local s, id = GetID()
local SET_MAGIC = 0x3e13

function s.initial_effect(c)
    -- ① 自己场上有12星/12阶：以对方场上1张卡为对象，那张卡破坏
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con)
    e1:SetTarget(s.tg)
    e1:SetOperation(s.op)
    c:RegisterEffect(e1)

    -- ② 墓地：以这张卡以外的自己墓地1张「女神的魔法」为对象，那张卡回卡组，这张卡加入手卡
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TODECK + CATEGORY_TOHAND)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1, id + 1)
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

function s.anycard(c)
    return true
end

function s.tg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsOnField() and chkc:IsControler(1 - tp) end
    if chk == 0 then
        return Duel.IsExistingTarget(s.anycard, tp, 0, LOCATION_ONFIELD, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_DESTROY)
    Duel.SelectTarget(tp, s.anycard, tp, 0, LOCATION_ONFIELD, 1, 1, nil)
    Duel.SetOperationInfo(0, CATEGORY_DESTROY, nil, 1, 1 - tp, LOCATION_ONFIELD)
end

function s.op(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsOnField() then
        Duel.Destroy(tc, REASON_EFFECT)
    end
end

-- ========== ② ==========
function s.gyfilter(c, e)
    return c:IsLocation(LOCATION_GRAVE) and c:IsSetCard(SET_MAGIC) and c:IsAbleToDeck()
        and c ~= e:GetHandler()
end

function s.gytg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.gyfilter(chkc, e) end
    if chk == 0 then
        return Duel.IsExistingTarget(s.gyfilter, tp, LOCATION_GRAVE, 0, 1, nil, e)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
    Duel.SelectTarget(tp, s.gyfilter, tp, LOCATION_GRAVE, 0, 1, 1, nil, e)
    Duel.SetOperationInfo(0, CATEGORY_TODECK, nil, 1, tp, LOCATION_GRAVE)
end

function s.gyop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.SendtoDeck(tc, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
    if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) then
        Duel.SendtoHand(c, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, c)
    end
end
