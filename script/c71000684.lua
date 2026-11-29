-- 十二时辰·现在与停滞之时
-- id: 71000684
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
    -- 让它能作为永续魔法正常发动
    local e0 = Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- ① 自己场上的「十二时辰」怪兽回到卡组的场合：从卡组特召1只等级不超过回合数的「十二时辰」怪兽
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON + CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_TO_DECK)
    e1:SetRange(LOCATION_SZONE)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con)
    e1:SetTarget(s.sstg)
    e1:SetOperation(s.ssop)
    c:RegisterEffect(e1)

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

function s.con(e, tp, eg, ep, ev, re, r, rp)
    return eg ~= nil and eg:IsExists(s.cfilter, 1, nil, tp)
end

function s.lvfilter(c, e, tp)
    return c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
        and c:IsLevelBelow(Duel.GetTurnCount())
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

function s.sstg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and Duel.IsExistingMatchingCard(s.lvfilter, tp, LOCATION_DECK, 0, 1, nil, e, tp)
    end
    Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, nil, 1, tp, LOCATION_DECK)
end

function s.ssop(e, tp, eg, ep, ev, re, r, rp)
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
    local g = Duel.SelectMatchingCard(tp, s.lvfilter, tp, LOCATION_DECK, 0, 1, 1, nil, e, tp)
    if #g > 0 then
        Duel.SpecialSummon(g, 0, tp, tp, false, false, POS_FACEUP)
    end
end
