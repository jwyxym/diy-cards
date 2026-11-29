-- 十二时辰·卯兔之时
-- id: 71000618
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

local MIN_TURN = 4

function s.initial_effect(c)
    -- ① 双方主要阶段：从手卡特殊召唤（之后本回合不能从额外卡组特召）
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_QUICK_O)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ② 特殊召唤成功的场合：自己场上1只「十二时辰」怪兽攻守上升200
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_ATKCHANGE + CATEGORY_DEFCHANGE)
    e2:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET + EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetTarget(s.bufftg)
    e2:SetOperation(s.buffop)
    c:RegisterEffect(e2)

    -- ③ 双方主要阶段：这张卡回到卡组，追加效果
    local e3 = Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id, 2))
    e3:SetCategory(0)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_FREE_CHAIN)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1, id + 1)
    e3:SetCondition(s.mdcon)
    e3:SetTarget(s.efftg)
    e3:SetOperation(s.effop)
    c:RegisterEffect(e3)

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


function s.mdcon(e, tp)
    local ph = Duel.GetCurrentPhase()
    return ph == PHASE_MAIN1 or ph == PHASE_MAIN2
end

function s.spcon(e, tp)
    if Duel.GetTurnCount() < MIN_TURN then return false end
    return s.mdcon(e, tp)
end

function s.sptg(e, tp, eg, ep, ev, re, r, rp, chk)
    local c = e:GetHandler()
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
    end
    Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, c, 1, 0, 0)
end

-- 这个效果发动后，这个回合自己不是「十二时辰」怪兽不能特殊召唤
function s.zoarlimit(e, c, sump, sumtype, sumpos, targetp, se)
    return not (c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER))
end

function s.spop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1, 0)
    e1:SetTarget(s.zoarlimit)
    e1:SetReset(RESET_PHASE + PHASE_END)
    Duel.RegisterEffect(e1, tp)

    if c:IsRelateToEffect(e) then
        Duel.SpecialSummon(c, 0, tp, tp, false, false, POS_FACEUP)
    end
end

function s.zmon(c)
    return c:IsFaceup() and c:IsSetCard(SET_ZODIAC) and c:IsType(TYPE_MONSTER)
end

function s.bufftg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.zmon(chkc) end
    if chk == 0 then return Duel.IsExistingTarget(s.zmon, tp, LOCATION_MZONE, 0, 1, nil) end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    Duel.SelectTarget(tp, s.zmon, tp, LOCATION_MZONE, 0, 1, 1, nil)
end

function s.buffop(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
    local e1 = Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetValue(200)
    e1:SetReset(RESET_EVENT + RESETS_STANDARD)
    tc:RegisterEffect(e1)
    local e2 = Effect.CreateEffect(e:GetHandler())
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_UPDATE_DEFENSE)
    e2:SetValue(200)
    e2:SetReset(RESET_EVENT + RESETS_STANDARD)
    tc:RegisterEffect(e2)
end

function s.stfilter(c)
    return c:IsSetCard(SET_ZODIAC) and (c:IsType(TYPE_SPELL) or c:IsType(TYPE_TRAP)) and c:IsSSetable()
end

function s.efftg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_SZONE) > 0
            and Duel.IsExistingMatchingCard(s.stfilter, tp, LOCATION_DECK, 0, 1, nil)
    end
end

function s.effop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    if c:IsRelateToEffect(e) and not s.can_skip(tp) then
        Duel.SendtoDeck(c, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
    if Duel.GetLocationCount(tp, LOCATION_SZONE) <= 0 then return end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SET)
    local g = Duel.SelectMatchingCard(tp, s.stfilter, tp, LOCATION_DECK, 0, 1, 1, nil)
    if #g == 0 then return end
    local tc = g:GetFirst()
    Duel.SSet(tp, tc)
    if EFFECT_TRAP_ACT_IN_SET_TURN then
        local e1 = Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
        e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD)
        tc:RegisterEffect(e1)
    end
    if EFFECT_QP_ACT_IN_SET_TURN then
        local e2 = Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
        e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
        e2:SetReset(RESET_EVENT + RESETS_STANDARD)
        tc:RegisterEffect(e2)
    end
end
