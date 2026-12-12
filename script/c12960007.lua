-- ENIS·爆发
-- ID: 12960007
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_SZONE)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e2:SetCountLimit(1,id)
    e2:SetTarget(s.tgtg1)
    e2:SetOperation(s.tgop1)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCode(EVENT_REMOVE)
    e3:SetRange(LOCATION_REMOVED)
    e3:SetCountLimit(1,id+1000)
    e3:SetTarget(s.tgtg2)
    e3:SetOperation(s.tgop2)
    c:RegisterEffect(e3)
end

function s.tgtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil)
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToHand() end,tp,LOCATION_REMOVED,0,1,nil) end
end
function s.tgop1(e,tp,eg,ep,ev,re,r,rp)
    local g1=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,1,1,nil)
    local g2=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsAbleToHand() end,tp,LOCATION_REMOVED,0,1,1,nil)
    g1:Merge(g2)
    if #g1>0 then
        Duel.SendtoHand(g1,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g1)
        -- 【修复】加上 SelectYesNo
        if Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,nil) 
            and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            local dg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,1,nil)
            if #dg>0 then Duel.Remove(dg,POS_FACEUP,REASON_EFFECT) end
        end
    end
end

function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) end,tp,LOCATION_DECK,0,1,nil) end
end
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
    end
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) end,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
        -- 【修复】加上 SelectYesNo
        if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
            and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_REMOVED,0,1,nil)
            and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
            local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_REMOVED,0,1,1,nil)
            if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
        end
    end
end