-- 纪渊骸骨·浊猪
local s,id=GetID()
local SET_JIYUAN=0x487

function s.initial_effect(c)
    c:EnableReviveLimit()
    aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_BEASTWARRIOR),4,2)

    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.rmcon)
    e1:SetTarget(s.rmtg)
    e1:SetOperation(s.rmop)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+100)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
    e2:SetCost(s.damcost)
    e2:SetOperation(s.damop)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCondition(s.atkcon)
    e3:SetTargetRange(0,LOCATION_MZONE)
    e3:SetValue(s.atktarget)
    c:RegisterEffect(e3)
end

s.listed_series={SET_JIYUAN}

function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsPlayerCanRemove(tp)
        and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=2
end

function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsPlayerCanRemove(tp)
            and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=2
    end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_DECK)
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<2 then return end
    if not Duel.IsPlayerCanRemove(tp) then return end
    local g=Duel.GetDecktopGroup(tp,2)
    if #g<2 then return end
    Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end

function s.damcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
    c:RemoveOverlayCard(tp,1,1,REASON_COST)
end

function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1,0)
    e1:SetValue(1)
    e1:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e1,tp)
end

function s.atkcon(e)
    local c=e:GetHandler()
    local mg=c:GetOverlayGroup()
    return mg:IsExists(s.matfilter,1,nil)
end

function s.matfilter(c)
    return c:IsSetCard(SET_JIYUAN)
end

function s.atktarget(e,c)
    return c~=e:GetHandler()
end
