-- 十二时辰·往昔与流逝之时
-- id: 71000690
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
    -- ① 回卡组，从手卡特召等级更低的
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_TODECK + CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1, id)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 回卡组，从手卡特召等级更高的
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TODECK + CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_ACTIVATE)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCountLimit(1, id + 1)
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


function s.zmon(c)
    return c:IsFaceup() and c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
end

function s.okfilter(c, g)
    return g:IsContains(c)
end

function s.hlow(c, lv, e, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER) and c:IsLevelBelow(lv - 1)
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

function s.hhigh(c, lv, e, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER) and c:IsLevelAbove(lv + 1)
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

function s.validset(tp, e, hf)
    local okg = Group.CreateGroup()
    local mg = Duel.GetMatchingGroup(s.zmon, tp, LOCATION_MZONE, 0, nil)
    local tc = mg:GetFirst()
    while tc do
        if Duel.IsExistingMatchingCard(hf, tp, LOCATION_HAND, 0, 1, nil, tc:GetLevel(), e, tp) then
            okg:AddCard(tc)
        end
        tc = mg:GetNext()
    end
    return okg
end

function s.tg1(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.zmon(chkc)
            and Duel.IsExistingMatchingCard(s.hlow, tp, LOCATION_HAND, 0, 1, nil, chkc:GetLevel(), e, tp)
    end
    local okg = s.validset(tp, e, s.hlow)
    if chk == 0 then return okg:GetCount() > 0 end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
    Duel.SelectTarget(tp, s.okfilter, tp, LOCATION_MZONE, 0, 1, 1, nil, okg)
    Duel.SetOperationInfo(0, CATEGORY_TODECK, nil, 1, tp, LOCATION_MZONE)
end

function s.tg2(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.zmon(chkc)
            and Duel.IsExistingMatchingCard(s.hhigh, tp, LOCATION_HAND, 0, 1, nil, chkc:GetLevel(), e, tp)
    end
    local okg = s.validset(tp, e, s.hhigh)
    if chk == 0 then return okg:GetCount() > 0 end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
    Duel.SelectTarget(tp, s.okfilter, tp, LOCATION_MZONE, 0, 1, 1, nil, okg)
    Duel.SetOperationInfo(0, CATEGORY_TODECK, nil, 1, tp, LOCATION_MZONE)
end

function s.doit(e, tp, hf)
    local tc = Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) then return end
    local lv = tc:GetLevel()
    if not s.can_skip(tp) then
        Duel.SendtoDeck(tc, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
    local g = Duel.SelectMatchingCard(tp, hf, tp, LOCATION_HAND, 0, 1, 1, nil, lv, e, tp)
    if #g > 0 then
        Duel.SpecialSummon(g, 0, tp, tp, false, false, POS_FACEUP)
    end
end

function s.op1(e, tp, eg, ep, ev, re, r, rp)
    s.doit(e, tp, s.hlow)
end

function s.op2(e, tp, eg, ep, ev, re, r, rp)
    s.doit(e, tp, s.hhigh)
end
