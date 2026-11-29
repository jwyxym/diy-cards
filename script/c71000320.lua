-- 女神的剧本
-- id: 71000320
-- setcode: 0x3e13（女神的魔法）

local s, id = GetID()
local SET_MAGIC = 0x3e13
local LUFAS_ID = 71000242  -- 露法丝·玛法尔
local DINA_ID  = 71000260  -- 露法丝的参谋·迪娜

function s.initial_effect(c)
    -- 规则上视为「女神的魔法」卡
    local e_set = Effect.CreateEffect(c)
    e_set:SetType(EFFECT_TYPE_SINGLE)
    e_set:SetProperty(EFFECT_FLAG_CANNOT_DISABLE + EFFECT_FLAG_UNCOPYABLE)
    e_set:SetCode(EFFECT_ADD_SETCODE)
    e_set:SetValue(SET_MAGIC)
    c:RegisterEffect(e_set)

    -- ① 作为发动时的效果处理：检索1张「女神的魔法」卡，那之后选1张手卡回卡组
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_TOHAND + CATEGORY_SEARCH + CATEGORY_TODECK)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1, id)
    e1:SetTarget(s.thtg1)
    e1:SetOperation(s.thop1)
    c:RegisterEffect(e1)

    -- ② 主要阶段：从卡组·墓地选1只「露法丝·玛法尔」或「露法丝的参谋·迪娜」加入手卡
    -- 之后直到回合结束，自己不是12星怪兽不能从手卡特殊召唤
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TOHAND + CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_FZONE)
    e2:SetCountLimit(1, id + 1)
    e2:SetTarget(s.thtg2)
    e2:SetOperation(s.thop2)
    c:RegisterEffect(e2)
end

-- ========== ① ==========
function s.thfilter1(c)
    return c:IsSetCard(SET_MAGIC) and c:IsAbleToHand()
end

function s.thtg1(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(s.thfilter1, tp, LOCATION_DECK, 0, 1, nil)
    end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK)
end

function s.thop1(e, tp, eg, ep, ev, re, r, rp)
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local g = Duel.SelectMatchingCard(tp, s.thfilter1, tp, LOCATION_DECK, 0, 1, 1, nil)
    if #g > 0 then
        Duel.SendtoHand(g, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, g)
        Duel.ShuffleHand(tp)

        -- 那之后，选1张手卡回到卡组
        if Duel.GetFieldGroupCount(tp, LOCATION_HAND, 0) > 0 then
            Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TODECK)
            local dg = Duel.SelectMatchingCard(tp, Card.IsAbleToDeck, tp, LOCATION_HAND, 0, 1, 1, nil)
            if #dg > 0 then
                Duel.SendtoDeck(dg, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
            end
        end
    end
end

-- ========== ② ==========
function s.thfilter2(c)
    return (c:IsCode(LUFAS_ID) or c:IsCode(DINA_ID)) and c:IsAbleToHand()
end

function s.thtg2(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(s.thfilter2, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, nil)
    end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK + LOCATION_GRAVE)
end

function s.thop2(e, tp, eg, ep, ev, re, r, rp)
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local g = Duel.SelectMatchingCard(tp, s.thfilter2, tp, LOCATION_DECK + LOCATION_GRAVE, 0, 1, 1, nil)
    if #g > 0 then
        Duel.SendtoHand(g, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, g)
        Duel.ShuffleHand(tp)
    end

    -- 誓约：直到回合结束，自己不是12星怪兽不能从手卡特殊召唤
    local e_restrict = Effect.CreateEffect(e:GetHandler())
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
