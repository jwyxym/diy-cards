-- 霸王宝库·不死灵药
-- id: 71000405
-- setcode: 0x3e15

local s, id = GetID()

function s.initial_effect(c)
    -- ①：以自己墓地1只12星或12阶怪兽为对象才能发动。那只怪兽特殊召唤。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1, id) -- 1回合只能发动1张
    e1:SetTarget(s.target)
    e1:SetOperation(s.operation)
    c:RegisterEffect(e1)
end

-- 目标过滤器：墓地里的 12星 或 12阶 怪兽，且可以被特召
function s.spfilter(c, e, tp)
    return c:IsType(TYPE_MONSTER) 
        and (c:IsLevel(12) or c:IsRank(12)) 
        and c:IsCanBeSpecialSummoned(e, 0, tp, false, false)
end

-- 目标选择
function s.target(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chk == 0 then
        return Duel.GetLocationCount(tp, LOCATION_MZONE) > 0
            and Duel.IsExistingTarget(s.spfilter, tp, LOCATION_GRAVE, 0, 1, nil, e, tp)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
    local g = Duel.SelectTarget(tp, s.spfilter, tp, LOCATION_GRAVE, 0, 1, 1, nil, e, tp)
    Duel.SetOperationInfo(0, CATEGORY_SPECIAL_SUMMON, g, 1, 0, 0)
end

-- 效果处理
function s.operation(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        if Duel.GetLocationCount(tp, LOCATION_MZONE) <= 0 then return end
        -- 严格遵守苏生限制，第二个 false 代表不无视召唤条件
        Duel.SpecialSummon(tc, 0, tp, tp, false, false, POS_FACEUP)
    end
end