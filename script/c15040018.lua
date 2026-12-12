-- “死亡”的子弹
-- ID: 15040018
-- 速攻魔法
-- 「“死亡”的虚影」：15040077
-- 「无休止的噩梦」：15040030
local s,id=GetID()
function s.initial_effect(c)
    -- 声明记述关系（确保「无休止的噩梦」和「“死亡”的虚影」都能识别到这张卡）
    aux.AddCodeList(c, 15040030, 15040077)

    -- ① 只有对方场上有怪兽的场合，丢弃1张手卡才能发动。场上1只怪兽破坏，检索1张「“死亡”的虚影」。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.descon)
    e1:SetCost(s.descost)
    e1:SetTarget(s.destg)
    e1:SetOperation(s.desop)
    c:RegisterEffect(e1)

    -- ② 这张卡为让有「无休止的噩梦」的卡名记述的怪兽的效果发动而被除外的场合，这张卡回到手卡。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_REMOVE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetRange(LOCATION_REMOVED)
    e2:SetCountLimit(1,id+1000)
    e2:SetCondition(s.retcon)
    e2:SetTarget(s.rettg)
    e2:SetOperation(s.retop)
    c:RegisterEffect(e2)
end

-- ① 发动条件：自己场上没有怪兽，且对方场上有怪兽
function s.descon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetFieldGroupCount(tp, LOCATION_MZONE, 0)==0 
        and Duel.GetFieldGroupCount(tp, 0, LOCATION_MZONE)>0
end

-- ① Cost：丢弃1张手卡
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
    Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end

-- ① 检索对象：「“死亡”的虚影」(15040077)
function s.thfilter(c)
    return c:IsCode(15040077) and c:IsAbleToHand()
end

-- ① 目标检查
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.thfilter, tp, LOCATION_DECK, 0, 1, nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

-- ① 操作：破坏场上1只怪兽，然后检索
function s.desop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(Card.IsDestructable,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_DESTROY)
        local sg=g:Select(tp,1,1,nil)
        if #sg>0 then
            Duel.Destroy(sg, REASON_EFFECT)
        end
    end
    
    local tg=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
    if #tg>0 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
        local sg2=tg:Select(tp,1,1,nil)
        if #sg2>0 then
            Duel.SendtoHand(sg2, nil, REASON_EFFECT)
            Duel.ConfirmCards(1-tp, sg2)
        end
    end
end

-- ② 条件：因怪兽效果发动的 Cost 被除外，且来源怪兽有「无休止的噩梦」的记述
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    -- 确认是因为 COST 被除外
    if not c:IsReason(REASON_COST) then return false end
    if not re then return false end
    local rc=re:GetHandler()
    -- 确认除外来源的怪兽记述了「无休止的噩梦」(15040030)
    return rc and aux.IsCodeListed(rc, 15040030)
end

-- ② 目标
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToHand() end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end

-- ② 操作：回到手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end