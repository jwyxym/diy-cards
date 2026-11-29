-- 女神的魔法·天之力
-- id: 71000369
-- setcode: 0x3e13

local s, id = GetID()

function s.initial_effect(c)
    -- ①：自己场上有12星或12阶怪兽存在的场合，以场上1只怪兽为对象才能发动。那只怪兽的攻击力·守备力直到回合结束时上升那只怪兽的原本攻击力·守备力一半的数值。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_ATKCHANGE + CATEGORY_DEFCHANGE) -- 攻守变化
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET) -- 取对象
    e1:SetCountLimit(1, id) -- 1回合只能发动1张
    e1:SetCondition(s.con)
    e1:SetTarget(s.tg)
    e1:SetOperation(s.op)
    c:RegisterEffect(e1)
end

-- 检查自己场上是否有 12星/12阶 怪兽
function s.cfilter(c)
    return c:IsFaceup() and (c:IsLevel(12) or c:IsRank(12))
end

-- 发动条件
function s.con(e, tp, eg, ep, ev, re, r, rp)
    return Duel.IsExistingMatchingCard(s.cfilter, tp, LOCATION_MZONE, 0, 1, nil)
end

-- 目标选择：场上任意1只表侧怪兽
function s.tg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chk == 0 then
        return Duel.IsExistingTarget(Card.IsFaceup, tp, LOCATION_MZONE, LOCATION_MZONE, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    Duel.SelectTarget(tp, Card.IsFaceup, tp, LOCATION_MZONE, LOCATION_MZONE, 1, 1, nil)
end

-- 效果处理：加攻防
function s.op(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
        -- 获取怪兽原本的攻防
        local batk = tc:GetBaseAttack()
        local bdef = tc:GetBaseDefense()
        
        -- 原本攻击力大于0时，提升一半
        if batk > 0 then
            local e1 = Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(math.floor(batk / 2))
            e1:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
            tc:RegisterEffect(e1)
        end
        
        -- 原本守备力大于0时，提升一半
        if bdef > 0 then
            local e2 = Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_UPDATE_DEFENSE)
            e2:SetValue(math.floor(bdef / 2))
            e2:SetReset(RESET_EVENT + RESETS_STANDARD + RESET_PHASE + PHASE_END)
            tc:RegisterEffect(e2)
        end
    end
end