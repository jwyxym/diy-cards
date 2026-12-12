-- 神之宣告
-- ID: 15049991
-- 反击陷阱卡
local s,id=GetID()
function s.initial_effect(c)
    -- ① 魔法·陷阱卡发动时才能发动
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_CHAINING)
    e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e1:SetCondition(s.negcon)
    e1:SetCost(s.negcost)
    e1:SetTarget(s.negtg)
    e1:SetOperation(s.negop)
    c:RegisterEffect(e1)

    -- ② 自己或对方把怪兽召唤·反转召唤·特殊召唤之际才能发动
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
    e2:SetType(EFFECT_TYPE_ACTIVATE)
    e2:SetCode(EVENT_SUMMON)
    e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
    e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e2:SetCondition(s.sumcon)
    e2:SetCost(s.negcost)
    e2:SetTarget(s.sumtg)
    e2:SetOperation(s.sumop)
    c:RegisterEffect(e2)

    -- 复制效果以应对反转召唤与特殊召唤
    local e3=e2:Clone()
    e3:SetCode(EVENT_FLIP_SUMMON)
    c:RegisterEffect(e3)

    local e4=e2:Clone()
    e4:SetCode(EVENT_SPSUMMON)
    c:RegisterEffect(e4)
end

-- ① 魔陷无效的条件：必须是魔陷卡的效果发动，且可被无效
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainNegatable(ev)
end

-- ② 怪兽无效的条件：必须在召唤/反转/特召之际，且不在连锁中
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetCurrentChain()==0
end

-- 支付一半基本分作为发动Cost
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckLPCost(tp, math.ceil(Duel.GetLP(tp)/2)) end
    Duel.PayLPCost(tp, math.ceil(Duel.GetLP(tp)/2))
end

-- ① 目标：魔陷卡
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    local tc=re:GetHandler()
    if tc and tc:IsDestructable() and tc:IsRelateToEffect(re) then
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
    end
end

-- ② 目标：怪兽
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    if eg:GetFirst():IsDestructable() then
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,eg:GetCount(),0,0)
    end
end

-- ① 操作：无效并破坏魔陷
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.NegateActivation(ev) then
        local tc=re:GetHandler()
        if tc and tc:IsRelateToEffect(re) and tc:IsDestructable() then
            Duel.Destroy(tc,REASON_EFFECT)
        end
    end
end

-- ② 操作：无效怪兽的召唤/特召并破坏
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
    local g=eg:Filter(Card.IsDestructable,nil)
    if Duel.NegateSummon(eg)~=0 then
        if #g>0 then
            Duel.Destroy(g,REASON_EFFECT)
        end
    end
end