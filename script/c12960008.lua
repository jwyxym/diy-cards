-- ENIS·闪烁
-- ID: 12960008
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
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end,tp,LOCATION_HAND+LOCATION_REMOVED,0,1,nil) end
end
function s.tgop1(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end,tp,LOCATION_HAND+LOCATION_REMOVED,0,1,1,nil)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
        if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            local c=e:GetHandler()
            if c:IsRelateToEffect(e) then
                Duel.SendtoHand(c,nil,REASON_EFFECT)
            end
        end
    end
end

function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
end
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
        if Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) end,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) then
            local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) end,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
            if #sg>0 then Duel.SendtoHand(sg,nil,REASON_EFFECT) end
        end
    end
end