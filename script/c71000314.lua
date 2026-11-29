-- 女神的魔法·天外的破晓
-- id: 71000314
-- setcode: 0x3e13

local s, id = GetID()
local SET_MAGIC = 0x3e13

function s.initial_effect(c)
    -- ①：自己场上有12星或12阶怪兽存在的场合，以对方场上1张卡为对象才能发动。那张卡破坏。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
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

-- 发动条件：自己场上有12星或12阶怪兽
function s.con(e, tp, eg, ep, ev, re, r, rp)
    return Duel.IsExistingMatchingCard(s.cfilter, tp, LOCATION_MZONE, 0, 1, nil)
end

-- 目标选择：对方场上1张卡
function s.tg(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chk == 0 then
        -- 检查对方场上是否有卡
        return Duel.IsExistingTarget(nil, tp, 0, LOCATION_ONFIELD, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_DESTROY)
    -- 选择目标（LOCATION_ONFIELD 表示前场和后场都可以选）
    local g = Duel.SelectTarget(tp, nil, tp, 0, LOCATION_ONFIELD, 1, 1, nil)
    Duel.SetOperationInfo(0, CATEGORY_DESTROY, g, 1, 0, 0)
end

-- 操作处理：破坏选择的卡
function s.op(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.Destroy(tc, REASON_EFFECT)
    end
end