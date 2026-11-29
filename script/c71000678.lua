-- 十二时辰·过去与未来之时
-- id: 71000678
-- setcode: 0x3e16

local s, id = GetID()
local SET_ZODIAC = 0x3e16
local STALL_ID = 71000684

-- 「十二时辰·现在与停滞之时」在场时，自己把「十二时辰」怪兽回到卡组的处理可以不进行
function s.stallfilter(c)
    return c:IsFaceup() and c:IsCode(STALL_ID)
end

function s.can_skip(tp)
    return Duel.IsExistingMatchingCard(s.stallfilter, tp, LOCATION_SZONE, 0, 1, nil)
        and Duel.SelectYesNo(tp, aux.Stringid(STALL_ID, 1))
end


function s.initial_effect(c)
    -- 让这张卡能正常发动翻开
    local e0 = Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- ① 回到卡组的场合：检索等级更低的「十二时辰」怪兽
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_TOHAND + CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_TO_DECK)
    e1:SetRange(LOCATION_SZONE)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 回到卡组的场合：检索等级更高的「十二时辰」怪兽
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TOHAND + CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_TO_DECK)
    e2:SetRange(LOCATION_SZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1, id + 1)
    e2:SetCondition(s.con2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)

    -- 作为送去墓地·除外的代替，这张卡回到卡组
    local r1 = Effect.CreateEffect(c)
    r1:SetType(EFFECT_TYPE_SINGLE)
    r1:SetCode(EFFECT_TO_GRAVE_REDIRECT)
    r1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    r1:SetValue(LOCATION_DECK)
    c:RegisterEffect(r1)

    local r2 = Effect.CreateEffect(c)
    r2:SetType(EFFECT_TYPE_SINGLE)
    r2:SetCode(EFFECT_REMOVE_REDIRECT)
    r2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    r2:SetValue(LOCATION_DECK)
    c:RegisterEffect(r2)

    -- 回到卡组后洗切卡组
    local e_sh = Effect.CreateEffect(c)
    e_sh:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_CONTINUOUS)
    e_sh:SetCode(EVENT_TO_DECK)
    e_sh:SetOperation(s.shuffleop)
    c:RegisterEffect(e_sh)
end

-- 回到卡组后洗切卡组
function s.shuffleop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    if not c then return end
    local p = c:GetControler()
    if p == 0 or p == 1 then
        Duel.ShuffleDeck(p)
    end
end


function s.cfilter(c, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsPreviousLocation(LOCATION_MZONE) and c:IsControler(tp)
end

function s.getmat(eg, tp)
    if not eg then return nil end
    local tc = eg:GetFirst()
    while tc do
        if s.cfilter(tc, tp) then return tc end
        tc = eg:GetNext()
    end
    return nil
end

function s.con1(e, tp, eg, ep, ev, re, r, rp)
    return eg ~= nil and eg:IsExists(s.cfilter, 1, nil, tp)
end

function s.con2(e, tp, eg, ep, ev, re, r, rp)
    return s.con1(e, tp, eg, ep, ev, re, r, rp)
end

function s.thlow(c, lv)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsLevelBelow(lv - 1) and c:IsAbleToHand()
end

function s.thhigh(c, lv)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsLevelAbove(lv + 1) and c:IsAbleToHand()
end

function s.tg1(e, tp, eg, ep, ev, re, r, rp, chk)
    local tc = s.getmat(eg, tp)
    if chk == 0 then
        return Duel.GetFlagEffect(tp, id) == 0
            and tc ~= nil and Duel.IsExistingMatchingCard(s.thlow, tp, LOCATION_DECK, 0, 1, nil, tc:GetOriginalLevel())
    end
    Duel.RegisterFlagEffect(tp, id, RESET_CHAIN, 0, 1)
    if tc then e:SetLabelObject(tc) end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK)
end

function s.op1(e, tp, eg, ep, ev, re, r, rp)
    local tc = e:GetLabelObject()
    if not tc then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local g = Duel.SelectMatchingCard(tp, s.thlow, tp, LOCATION_DECK, 0, 1, 1, nil, tc:GetOriginalLevel())
    if #g > 0 then
        Duel.SendtoHand(g, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, g)
        Duel.ShuffleDeck(tp)
    end
end

function s.tg2(e, tp, eg, ep, ev, re, r, rp, chk)
    local tc = s.getmat(eg, tp)
    if chk == 0 then
        return Duel.GetFlagEffect(tp, id) == 0
            and tc ~= nil and Duel.IsExistingMatchingCard(s.thhigh, tp, LOCATION_DECK, 0, 1, nil, tc:GetOriginalLevel())
    end
    Duel.RegisterFlagEffect(tp, id, RESET_CHAIN, 0, 1)
    if tc then e:SetLabelObject(tc) end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK)
end

function s.op2(e, tp, eg, ep, ev, re, r, rp)
    local tc = e:GetLabelObject()
    if not tc then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local g = Duel.SelectMatchingCard(tp, s.thhigh, tp, LOCATION_DECK, 0, 1, 1, nil, tc:GetOriginalLevel())
    if #g > 0 then
        Duel.SendtoHand(g, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, g)
        Duel.ShuffleDeck(tp)
    end
end
