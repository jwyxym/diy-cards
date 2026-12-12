-- 循环的扳机 千早爱音
-- ID: 15040016
-- 暗属性 / 天使族 / 同调
-- 「千早爱音」字段：0xb12
-- 「无休止的噩梦」(15040030) 卡名记述
local s,id=GetID()
function s.initial_effect(c)
    -- 声明「无休止的噩梦」记述
    aux.AddCodeList(c, 15040030)

    -- 同调召唤限制：调整＋调整以外的怪兽1只以上
    c:EnableReviveLimit()
    aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)

    -- ① 这张卡不会被战斗破坏
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e1:SetValue(1)
    c:RegisterEffect(e1)

    -- ② 怪兽的效果发动时，除外1张特定卡才能发动，无效并破坏，ATK+500，5次以上时改变LP
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_ATKCHANGE)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(2,id) -- 1回合最多使用2次
    e2:SetCondition(s.negcon)
    e2:SetCost(s.negcost)
    e2:SetTarget(s.negtg)
    e2:SetOperation(s.negop)
    c:RegisterEffect(e2)

    -- ③ 自己LP为100时，解放自身，回复3900并检索
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_RECOVER+CATEGORY_TOHAND+CATEGORY_SEARCH)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+1,EFFECT_COUNT_CODE_DUEL) -- 决斗中只能使用1次
    e3:SetCondition(s.reccon)
    e3:SetCost(s.reccost)
    e3:SetTarget(s.rectg)
    e3:SetOperation(s.recop)
    c:RegisterEffect(e3)
end

-- ② 条件：怪兽效果的发动
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    return re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
end

-- ② Cost：把手卡1张「千早爱音」卡或有「无休止的噩梦」记述的卡除外
function s.costfilter(c)
    return (c:IsSetCard(0xb12) or c:IsCode(15040030) or aux.IsCodeListed(c, 15040030)) 
        and c:IsAbleToRemoveAsCost()
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end

-- ② 目标
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    if re:GetHandler():IsDestructable() then
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
    end
end

-- ② 操作：无效并破坏，ATK+500，累计5次改变LP
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
        Duel.Destroy(eg,REASON_EFFECT)
    end
    
    if c:IsRelateToEffect(e) and c:IsFaceup() then
        -- ATK+500（永续，持续到离场或重置）
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(500)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        c:RegisterEffect(e1)
    end

    -- 整场决斗累计发动次数
    Duel.RegisterFlagEffect(tp,id,0,0,1)
    local ct=Duel.GetFlagEffect(tp,id)
    
    -- 达到5次以上，改变基本分
    if ct>=5 then
        -- 根据文本“自己或对方”，提供选项
        local p=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
        if p==0 then
            Duel.SetLP(tp,100)
        else
            Duel.SetLP(1-tp,100)
        end
    end
end

-- ③ 条件：自己LP为100
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetLP(tp)==100
end

-- ③ Cost：解放自身
function s.reccost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsReleasable() end
    Duel.Release(e:GetHandler(),REASON_COST)
end

-- ③ 检索对象：记述「无休止的噩梦」的魔法师族怪兽
function s.thfilter(c)
    return aux.IsCodeListed(c,15040030) and c:IsRace(RACE_SPELLCASTER) and c:IsAbleToHand()
end

-- ③ 目标
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,3900)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

-- ③ 操作：回复3900，检索
function s.recop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Recover(tp,3900,REASON_EFFECT)
    local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
    if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
        if #sg>0 then
            Duel.SendtoHand(sg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,sg)
        end
    end
end