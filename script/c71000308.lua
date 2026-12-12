-- 女神的魔法·错乱的记忆
-- id: 71000308
-- setcode: 0x3e13

local s, id = GetID()
local SET_MAGIC = 0x3e13

function s.initial_effect(c)
    -- ① 对方把以自己场上怪兽为对象的效果发动时：把那个对象转移给场上其他1只怪兽
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_CHAINING)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con)
    e1:SetTarget(s.tg)
    e1:SetOperation(s.op)
    c:RegisterEffect(e1)

    -- ② 墓地：回收1张「女神的魔法」，这张卡回到卡组
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TOHAND + CATEGORY_TODECK)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1, id + 1)
    e2:SetTarget(s.thtg)
    e2:SetOperation(s.thop)
    c:RegisterEffect(e2)
end

-- ========== ① ==========
function s.cfilter(c)
    return c:IsFaceup() and (c:IsLevel(12) or c:IsRank(12))
end

-- 能接替原目标的卡（引擎判定，敌方怪兽也可以）
function s.tfilter(c, ev)
    return Duel.CheckChainTarget(ev, c)
end

function s.ingroup(g, card)
    local tc = g:GetFirst()
    while tc do
        if tc == card then return true end
        tc = g:GetNext()
    end
    return false
end

-- 原目标以外的合法接替者
function s.candset(tp, ev, tg)
    local mg = Duel.GetMatchingGroup(s.tfilter, tp, LOCATION_ONFIELD, LOCATION_ONFIELD, nil, ev)
    local sg = Group.CreateGroup()
    local tc = mg:GetFirst()
    while tc do
        if not s.ingroup(tg, tc) then sg:AddCard(tc) end
        tc = mg:GetNext()
    end
    return sg
end

function s.con(e, tp, eg, ep, ev, re, r, rp)
    if rp == tp then return false end
    if not re or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
    if not Duel.IsExistingMatchingCard(s.cfilter, tp, LOCATION_MZONE, 0, 1, nil) then return false end
    local tg = Duel.GetChainInfo(ev, CHAININFO_TARGET_CARDS)
    if not tg or tg:GetCount() ~= 1 then return false end
    return tg:IsExists(Card.IsOnField, 1, nil)
end

function s.tg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        local tg = Duel.GetChainInfo(ev, CHAININFO_TARGET_CARDS)
        if not tg then return false end
        return s.candset(tp, ev, tg):GetCount() > 0
    end
end

function s.op(e, tp, eg, ep, ev, re, r, rp)
    local tg = Duel.GetChainInfo(ev, CHAININFO_TARGET_CARDS)
    if not tg then return end
    local sg = s.candset(tp, ev, tg)
    if sg:GetCount() == 0 then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    local ng = sg:Select(tp, 1, 1, nil)
    if ng:GetCount() > 0 then
        Duel.HintSelection(ng)
        Duel.ChangeTargetCard(ev, ng)
    end
end

-- ========== ② ==========
function s.gyfilter(c, e)
    return c:IsLocation(LOCATION_GRAVE) and c:IsSetCard(SET_MAGIC) and c:IsAbleToHand()
        and c ~= e:GetHandler()
end

function s.thtg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.gyfilter(chkc, e) end
    if chk == 0 then
        return Duel.IsExistingTarget(s.gyfilter, tp, LOCATION_GRAVE, 0, 1, nil, e)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    Duel.SelectTarget(tp, s.gyfilter, tp, LOCATION_GRAVE, 0, 1, 1, nil, e)
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_GRAVE)
end

function s.thop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.SendtoHand(tc, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, tc)
    end
    if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) then
        Duel.SendtoDeck(c, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
end
