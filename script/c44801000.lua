-- 沉睡百年的黑龙 费洛勒
-- ID: 44801000
-- 融合 / 暗属性 / 龙族
-- 「黑龙的本源」：44801010
local s,id=GetID()
local function isroot(c) return c:IsCode(44801010) or aux.IsCodeListed(c,44801010) end
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 增加「黑龙的本源」的卡名记述
    aux.AddCodeList(c, 44801010)

    -- 融合素材：龙族·暗属性怪兽×3
    aux.AddFusionProcFunRep(c, s.matfilter, 3, true)
    
    -- 对这张卡1回合只能有1次特殊召唤
    c:SetSPSummonOnce(id)

    -- ① 修改：用有「黑龙的本源」记述的卡的效果融合召唤的场合才能发动。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.immcon)
    e1:SetOperation(s.immop)
    c:RegisterEffect(e1)

    -- ② 自己主要阶段才能发动。这张卡变成里侧守备表示。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_POSITION)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1000)  -- 与③共享1回合1次
    e2:SetCondition(s.poscon)
    e2:SetOperation(s.posop)
    c:RegisterEffect(e2)

    -- ③ 对方在场上把卡的效果发动时，把里侧表示的这张卡变成表侧守备表示才能发动。那个发动无效。
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_NEGATE+CATEGORY_POSITION)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_CHAINING)
    e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+1000)  -- 与②共享1回合1次
    e3:SetCondition(s.negcon)
    e3:SetCost(s.negcost)
    e3:SetTarget(s.negtg)
    e3:SetOperation(s.negop)
    c:RegisterEffect(e3)
end

-- 融合素材过滤：龙族·暗属性
function s.matfilter(c)
    return c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK)
end

-- ① 条件：用有「黑龙的本源」记述的卡的效果融合召唤
function s.immcon(e,tp,eg,ep,ev,re,r,rp)
    local c = e:GetHandler()
    if not c:IsSummonType(SUMMON_TYPE_FUSION) then return false end
    if not re then return false end
    local rc = re:GetHandler()
    return rc and isroot(rc)
end

-- ① 操作：赋予抗性，之后可以选择将这张卡变成里侧守备表示
function s.immop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_IMMUNE_EFFECT)
    e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e1:SetTargetRange(LOCATION_MZONE,0)
    e1:SetTarget(s.immtg)
    e1:SetValue(s.immval)
    -- 持续时间：直到下个自己回合的结束时
    local ct = Duel.GetTurnPlayer() == tp and 3 or 2
    e1:SetReset(RESET_PHASE+PHASE_END, ct)
    Duel.RegisterEffect(e1,tp)

    -- 那之后，可以把这张卡变成里侧守备表示
    if c:IsRelateToEffect(e) and c:IsFaceup() and c:IsCanTurnSet() then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 3)) then
            Duel.BreakEffect()
            Duel.ChangePosition(c, POS_FACEDOWN_DEFENSE)
        end
    end
end
function s.immtg(e,c)
    return c:IsFacedown()
end
function s.immval(e,te)
    return te:GetOwnerPlayer()~=e:GetOwnerPlayer() and (te:IsActiveType(TYPE_SPELL) or te:IsActiveType(TYPE_TRAP))
end

-- ② 条件与操作
function s.poscon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetCurrentPhase()&(PHASE_MAIN1+PHASE_MAIN2)~=0 and e:GetHandler():IsPosition(POS_FACEUP)
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.ChangePosition(c, POS_FACEDOWN_DEFENSE)
    end
end

-- ③ 条件：使用 GetChainInfo 确保判定准确
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
    local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
    return ep~=tp and (LOCATION_ONFIELD)&loc~=0
        and c:IsFacedown() and Duel.IsChainNegatable(ev)
end

-- ③ Cost：翻转成表侧守备
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.ChangePosition(e:GetHandler(),POS_FACEUP_DEFENSE)
end

-- ③ 目标
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    if re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsCanTurnSet() then
        Duel.SetOperationInfo(0,CATEGORY_POSITION,eg,1,0,0)
    end
end

-- ③ 操作：无效，并可选盖放
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.NegateActivation(ev) then
        if re:IsActiveType(TYPE_MONSTER) then
            local rc=re:GetHandler()
            if rc:IsRelateToChain(ev) and rc:IsFaceup() and rc:IsCanTurnSet() then
                if Duel.SelectYesNo(tp, aux.Stringid(id,4)) then
                    Duel.BreakEffect()
                    Duel.ChangePosition(rc, POS_FACEDOWN_DEFENSE)
                end
            end
        end
    end
end