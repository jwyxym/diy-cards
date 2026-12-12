-- 十二星天·卡斯托尔
-- id: 71000375
-- setcode: 0x3e14

local s, id = GetID()
local SET_BAWANG = 0x3e15 -- 霸王宝库系列码

function s.initial_effect(c)
    -- ①：自己或对方受到战斗伤害的场合才能发动。这张卡从手卡特殊召唤。这个效果特殊召唤成功的场合，直到回合结束时自己不是12星怪兽不能从手卡特殊召唤。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_BATTLE_DAMAGE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1, id)
    e1:SetTarget(s.sp_tg)
    e1:SetOperation(s.sp_op)
    c:RegisterEffect(e1)

    -- ②：这张卡向对方怪兽攻击宣言时才能发动。从卡组把1张「霸王宝库」卡加入手卡。
    local e2 = Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id, 1))
    e2:SetCategory(CATEGORY_TOHAND + CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1, id + 1)
    e2:SetCondition(s.th_con)
    e2:SetTarget(s.th_tg)
    e2:SetOperation(s.th_op)
    c:RegisterEffect(e2)
end

-- ========== ① 特召与自肃 ==========
function s.sp_tg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and e:GetHandler():IsCanBeSpecialSummoned(e, 0, tp, false, false)
    end
    Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, e:GetHandler(), 1, 0, 0)
end

function s.sp_op(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
    if c:IsRelateToEffect(e) then
        if Duel.SpecialSummon(c, 0, tp, tp, false, false, POS_FACEUP) > 0 then
            -- 特召成功后，赋予手卡自肃
            local e_restrict = Effect.CreateEffect(c)
            e_restrict:SetType(EFFECT_TYPE_FIELD)
            e_restrict:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
            e_restrict:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            e_restrict:SetTargetRange(1, 0)
            e_restrict:SetTarget(s.splimit)
            e_restrict:SetReset(RESET_PHASE + PHASE_END)
            Duel.RegisterEffect(e_restrict, tp)
        end
    end
end

function s.splimit(e, c, sump, sumtype, sumpos, targetp, se)
    if c:IsLocation(LOCATION_HAND) then
        return not c:IsLevel(12)
    end
    return false
end

-- ========== ② 攻击宣言检索 ==========
function s.th_con(e, tp, eg, ep, ev, re, r, rp)
    local d = Duel.GetAttackTarget()
    -- 必须是对对方怪兽进行攻击宣言
    return d ~= nil and d:GetControler() == 1 - tp and d:IsType(TYPE_MONSTER)
end

function s.thfilter(c)
    return c:IsSetCard(SET_BAWANG) and c:IsAbleToHand()
end

function s.th_tg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsExistingMatchingCard(s.thfilter, tp, LOCATION_DECK, 0, 1, nil)
    end
    Duel.SetOperationInfo(0, CATEGORY_TOHAND, nil, 1, tp, LOCATION_DECK)
end

function s.th_op(e, tp, eg, ep, ev, re, r, rp)
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
    local g = Duel.SelectMatchingCard(tp, s.thfilter, tp, LOCATION_DECK, 0, 1, 1, nil)
    if #g > 0 then
        Duel.SendtoHand(g, nil, REASON_EFFECT)
        Duel.ConfirmCards(1 - tp, g)
    end
end