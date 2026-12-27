-- 夢ノ結唱 Aver
-- ID: 15040087
-- 「赞颂音乐的人偶」(15040037) 关联
local s,id=GetID()
function s.initial_effect(c)
    -- ① 自己·对方回合，把这张卡从手卡丢弃才能发动。场上1只超量怪兽的超量素材全部取除。2张以上取除的场合，再选自己1张手卡回到卡组。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_HANDES+CATEGORY_TODECK)
    e1:SetType(EFFECT_TYPE_QUICK_O)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetRange(LOCATION_HAND)
    e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 这张卡在墓地，自己场上有记述「赞颂音乐的人偶」的怪兽的场合，这张卡回到手卡，选自己1张手牌回到卡组。决斗中只能使用1次。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1000,EFFECT_COUNT_CODE_DUEL) -- 决斗中只能使用1次
    e2:SetCondition(s.con2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- ① Cost：把这张卡从手卡丢弃
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsDiscardable() end
    Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end

-- ① 过滤：场上存在带素材的超量怪兽
function s.ovfilter(c)
    return c:IsType(TYPE_XYZ) and c:GetOverlayCount()>0
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
end

-- ① 操作：取除全部素材，若≥2则手卡回卡组
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    local g=Duel.SelectMatchingCard(tp,s.ovfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
    local tc=g:GetFirst()
    if not tc then return end
    
    local ct=tc:GetOverlayCount()
    if ct>0 then
        local removed=tc:RemoveOverlayCard(tp,ct,ct,REASON_EFFECT)
        if removed>=2 and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
            local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
            local sg=hg:Select(tp,1,1,nil)
            if #sg>0 then
                Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
            end
        end
    end
end

-- ② 条件：自己场上有记述「赞颂音乐的人偶」的怪兽
function s.cfilter(c)
    return c:IsFaceup() and aux.IsCodeListed(c, 15040037)
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end

-- ② 目标与操作：自身回手，手卡回卡组
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,c)
        if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
            local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
            local sg=hg:Select(tp,1,1,nil)
            if #sg>0 then
                Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
            end
        end
    end
end