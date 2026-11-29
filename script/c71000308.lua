-- 女神的魔法·错乱的记忆
-- id: 71000308
-- setcode: 0x3e13

local s, id = GetID()
local SET_MAGIC = 0x3e13

function s.initial_effect(c)
    -- ①：自己场上有12星或12阶怪兽存在的场合，对方把以自己场上的怪兽为对象的效果发动时才能发动。那个效果的对象转移给场上的另1只怪兽。
    local e1 = Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id, 0))
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_CHAINING)
    e1:SetCountLimit(1, id)
    e1:SetCondition(s.con)
    e1:SetTarget(s.tg)
    e1:SetOperation(s.op)
    c:RegisterEffect(e1)
end

-- 检查自己场上是否有 12星/12阶 怪兽
function s.cfilter(c)
    return (c:IsLevel(12) or c:IsRank(12)) and c:IsFaceup()
end

-- 替换目标的过滤条件：必须是场上的怪兽，且不能是原目标
function s.tgfilter(c, tg)
    return c:IsType(TYPE_MONSTER) and not tg:IsContains(c)
end

-- 发动条件
function s.con(e, tp, eg, ep, ev, re, r, rp)
    -- 必须是对方发动的效果
    if rp ~= 1 - tp then return false end
    
    -- 自己场上必须有 12星/12阶 怪兽
    if not Duel.IsExistingMatchingCard(s.cfilter, tp, LOCATION_MZONE, 0, 1, nil) then return false end
    
    -- 获取原效果的目标
    local tg = Duel.GetChainInfo(ev, CHAININFO_TARGET_CARDS)
    if not tg then return false end -- 不是取对象效果，不能发
    
    -- 原效果的目标中必须包含自己场上的怪兽
    local tg_p = tg:Filter(Card.IsControler, nil, tp)
    return tg_p:GetCount() > 0
end

-- 目标选择（判断是否满足发动条件）
function s.tg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        local tg = Duel.GetChainInfo(ev, CHAININFO_TARGET_CARDS)
        -- 必须能在场上找到 除原目标外 的另1只怪兽
        return tg and Duel.IsExistingMatchingCard(s.tgfilter, tp, LOCATION_MZONE, LOCATION_MZONE, 1, nil, tg)
    end
end

-- 效果处理（转移目标）
function s.op(e, tp, eg, ep, ev, re, r, rp)
    local tg = Duel.GetChainInfo(ev, CHAININFO_TARGET_CARDS)
    if not tg then return end
    
    -- 让玩家选择新的转移目标
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    local g = Duel.SelectMatchingCard(tp, s.tgfilter, tp, LOCATION_MZONE, LOCATION_MZONE, 1, 1, nil, tg)
    if g:GetCount() > 0 then
        -- 将原效果的对象替换为选中的新目标
        Duel.ChangeTargetCard(ev, g)
    end
end