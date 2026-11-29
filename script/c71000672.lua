-- 十二时辰·起始与终末之时
-- id: 71000672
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
    -- ① 作为这张卡的发动时的效果处理：从卡组把1只「十二时辰」怪兽特殊召唤
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1, id)
    e1:SetTarget(s.sstg)
    e1:SetOperation(s.ssop)
    c:RegisterEffect(e1)

    -- ② 自己场上的「十二时辰」怪兽回到卡组的场合：检索1张「十二时辰」魔陷
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TOHAND + CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_TO_DECK)
    e2:SetRange(LOCATION_FZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1, id + 1)
    e2:SetCondition(s.con)
    e2:SetTarget(s.thtg)
    e2:SetOperation(s.thop)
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


function s.deckfilter(c, e, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

function s.zoarlimit(e, c, sump, sumtype, sumpos, targetp, se)
    return not (c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER))
end

function s.sstg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and Duel.IsExistingMatchingCard(s.deckfilter, tp, LOCATION_DECK, 0, 1, nil, e, tp)
    end
    Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, nil, 1, tp, LOCATION_DECK)
end

function s.ssop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1, 0)
    e1:SetTarget(s.zoarlimit)
    e1:SetReset(RESET_PHASE + PHASE_END)
    Duel.RegisterEffect(e1, tp)

    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
    local g = Duel.SelectMatchingCard(tp, s.deckfilter, tp, LOCATION_DECK, 0, 1, 1, nil, e, tp)
    if #g > 0 then
        Duel.SpecialSummon(g, 0, tp, tp, false, false, POS_FACEUP)
    end
end

function s.cfilter(c, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsPreviousLocation(LOCATION_MZONE) and c:IsControler(tp)
end

function s.con(e, tp, eg, ep, ev, re, r, rp)
    return eg ~= nil and eg:IsExists(s.cfilter, 1, nil, tp)
end

function s.stfilter(c)
    return c:IsSetCard(SET_ZODIAC) and (c:IsType(TYPE_SPELL) or c:IsType(TYPE_TRAP)) and c:IsAbleToHand()
end

function s.thtg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(s.stfilter, tp, LOCATION_DECK, 0, 1, nil)
    end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK)
end

function s.thop(e, tp, eg, ep, ev, re, r, rp)
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local g = Duel.SelectMatchingCard(tp, s.stfilter, tp, LOCATION_DECK, 0, 1, 1, nil)
    if #g > 0 then
        Duel.SendtoHand(g, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, g)
        Duel.ShuffleHand(tp)
    end
end
