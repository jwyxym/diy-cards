-- 霸王宝库·金苹果
-- id: 71000393
-- setcode: 0x3e15
-- ① 自己场上只能有1张表侧表示存在

local s, id = GetID()
local COUNTER_EXP = 0x3e18 -- 经验指示物（对应 strings.conf 的 !counter 0x3e18）

function s.initial_effect(c)
    -- 【关键】永续魔法必须有这段“发动”效果，否则很多客户端整张卡都是灰的、点不动
    local e0 = Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- ① 自己场上只能有1张表侧表示的「霸王宝库·金苹果」存在
    -- 用场上的规则效果来挡，只挡“另一张”，不会锁住自己的③
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_ACTIVATE)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetRange(LOCATION_SZONE)
    e1:SetTargetRange(1, 1)
    e1:SetValue(s.actlimit)
    c:RegisterEffect(e1)

    -- ② 怪兽被破坏/除外时放置1个经验指示物
    local e2 = Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD + EFFECT_TYPE_CONTINUOUS)
    e2:SetCode(EVENT_DESTROYED)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCondition(s.countercon)
    e2:SetOperation(s.counterop)
    c:RegisterEffect(e2)

    local e2b = e2:Clone()
    e2b:SetCode(EVENT_REMOVE)
    c:RegisterEffect(e2b)

    -- ③ 取除1个指示物，选自己场上1只怪兽加攻守/升级
    local e3 = Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id, 0))
    e3:SetCategory(CATEGORY_ATKCHANGE + CATEGORY_DEFCHANGE)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_SZONE)
    e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e3:SetCost(s.cost)
    e3:SetTarget(s.target)
    e3:SetOperation(s.operation)
    c:RegisterEffect(e3)
end

-- 只挡另一张金苹果；这张卡自己的③不受影响
function s.actlimit(e, re, rp)
    local h = e:GetHandler()
    local rh = re and re:GetHandler()
    return rh ~= nil and rh ~= h and rh:IsCode(id)
end

function s.cfilter(c)
    return c:IsPreviousLocation(LOCATION_MZONE) and c:IsType(TYPE_MONSTER)
end

function s.countercon(e, tp, eg, ep, ev, re, r, rp)
    return eg:IsExists(s.cfilter, 1, nil)
end

function s.counterop(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    if c:IsFaceup() and c:IsLocation(LOCATION_SZONE) then
        c:AddCounter(COUNTER_EXP, 1)
    end
end

function s.cost(e, tp, eg, ep, ev, re, r, rp, chk)
    local c = e:GetHandler()
    if chk == 0 then return c:GetCounter(COUNTER_EXP) > 0 end
    c:RemoveCounter(tp, COUNTER_EXP, 1, REASON_COST)
end

function s.target(e, tp, eg, ep, ev, re, r, rp, chk, chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
    if chk == 0 then
        return Duel.IsExistingTarget(Card.IsFaceup, tp, LOCATION_MZONE, 0, 1, nil)
    end
    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TARGET)
    Duel.SelectTarget(tp, Card.IsFaceup, tp, LOCATION_MZONE, 0, 1, 1, nil)
end

function s.operation(e, tp, eg, ep, ev, re, r, rp)
    local tc = Duel.GetFirstTarget()
    if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
        local e1 = Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(100)
        e1:SetReset(RESET_EVENT + RESETS_STANDARD)
        tc:RegisterEffect(e1)

        local e2 = Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_UPDATE_DEFENSE)
        e2:SetValue(100)
        e2:SetReset(RESET_EVENT + RESETS_STANDARD)
        tc:RegisterEffect(e2)

        if not tc:IsType(TYPE_XYZ) and tc:IsLevelBelow(11) then
            local e3 = Effect.CreateEffect(e:GetHandler())
            e3:SetType(EFFECT_TYPE_SINGLE)
            e3:SetCode(EFFECT_UPDATE_LEVEL)
            e3:SetValue(1)
            e3:SetReset(RESET_EVENT + RESETS_STANDARD)
            tc:RegisterEffect(e3)
        end
    end
end
