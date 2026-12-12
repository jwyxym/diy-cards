-- ENIS·闪耀
-- ID: 12960006
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetRange(LOCATION_FZONE)
    e2:SetTargetRange(LOCATION_MZONE,0)
    e2:SetTarget(aux.TargetBoolFunction(Card.IsAttribute,ATTRIBUTE_LIGHT))
    e2:SetValue(s.atkval)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,0))
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_FZONE)
    e3:SetCountLimit(1,id)
    e3:SetTarget(s.tgtg)
    e3:SetOperation(s.tgop)
    c:RegisterEffect(e3)

    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F) -- 【修复】改为必发
    e4:SetCode(EVENT_PHASE+PHASE_END)
    e4:SetRange(LOCATION_FZONE)
    e4:SetCountLimit(1,id+1000)
    e4:SetCondition(s.recvcon)
    e4:SetTarget(s.recvtg)
    e4:SetOperation(s.recvop)
    c:RegisterEffect(e4)
end

function s.atkval(e,c)
    local tp = e:GetHandlerPlayer()
    return Duel.GetMatchingGroupCount(function(mc) return mc:IsSetCard(0x918) and mc:IsType(TYPE_MONSTER) end,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)*300
end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_SPELL+TYPE_TRAP) end,tp,LOCATION_DECK,0,1,nil)
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) end,tp,LOCATION_DECK,0,1,nil) end
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_SPELL+TYPE_TRAP) end,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
    local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) end,tp,LOCATION_DECK,0,1,1,nil)
    if #sg>0 then
        local tc=sg:GetFirst()
        local b1=tc:IsAbleToHand()
        -- 【修复】必须对方场上有怪兽才能特召
        local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
        local b3=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
        local op=0
        if b1 and b2 and b3 then
            op=Duel.SelectOption(tp,1190,1152)
            if op==1 then op=2 end
        elseif b1 then op=0
        elseif b2 and b3 then op=2
        end
        if op==0 then
            Duel.SendtoHand(tc,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,tc)
        elseif op==2 then
            Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK)
        end
    end
end

function s.recvcon(e,tp,eg,ep,ev,re,r,rp) return true end
function s.recvtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end
function s.recvop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) end,tp,LOCATION_REMOVED,0,1,nil) then
        local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) end,tp,LOCATION_REMOVED,0,1,2,nil)
        if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end
    end
end