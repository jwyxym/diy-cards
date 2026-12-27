-- 纪渊骸骨·枯马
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
    e1:SetOperation(s.rmop)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+100)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCost(s.rmcost)
    e2:SetTarget(s.rmtg2)
    e2:SetOperation(s.rmop2)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCondition(s.imcon)
    e3:SetValue(aux.tgoval)
    c:RegisterEffect(e3)
end

s.listed_series={SET_JIYUAN}

function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsPlayerCanRemove(tp)
        and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=2
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    if not s.rmcon(e,tp,eg,ep,ev,re,r,rp) then return end
    local g=Duel.GetDecktopGroup(tp,2)
    if #g<2 then return end
    Duel.ConfirmDecktop(tp,2)
    Duel.DisableShuffleCheck()
    Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end

function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
    c:RemoveOverlayCard(tp,1,1,REASON_COST)
end

function s.rmfilter2(c)
    return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end

function s.rmtg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.rmfilter2(chkc) end
    if chk==0 then
        return Duel.IsPlayerCanRemove(tp)
            and Duel.IsExistingTarget(s.rmfilter2,tp,0,LOCATION_MZONE,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectTarget(tp,s.rmfilter2,tp,0,LOCATION_MZONE,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end

function s.rmop2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
    if not g then return end
    g=g:Filter(Card.IsRelateToEffect,nil,e)
    if #g==0 then return end

    if Duel.Remove(g,POS_FACEUP,REASON_EFFECT+REASON_TEMPORARY)==0 then return end
    local og=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_REMOVED)
    if #og==0 then return end

    local fid=c:GetFieldID()
    for tc in aux.Next(og) do
        tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
    end
    og:KeepAlive()

    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e1:SetCode(EVENT_PHASE+PHASE_END)
    e1:SetReset(RESET_PHASE+PHASE_END)
    e1:SetLabel(fid)
    e1:SetLabelObject(og)
    e1:SetCountLimit(1)
    e1:SetCondition(s.retcon)
    e1:SetOperation(s.retop)
    Duel.RegisterEffect(e1,tp)
end

function s.retfilter(c,fid)
    return c:GetFlagEffectLabel(id)==fid
end

function s.retcon(e,tp,eg,ep,ev,re,r,rp)
    local og=e:GetLabelObject()
    if not og or not og:IsExists(s.retfilter,1,nil,e:GetLabel()) then
        if og then og:DeleteGroup() end
        e:Reset()
        return false
    end
    return true
end

function s.retop(e,tp,eg,ep,ev,re,r,rp)
    local fid=e:GetLabel()
    local g=e:GetLabelObject():Filter(s.retfilter,nil,fid)
    if #g<=0 then return end
    Duel.Hint(HINT_CARD,0,id)
    for tc in aux.Next(g) do
        if tc:IsLocation(LOCATION_REMOVED) and tc:IsFaceup() then
            Duel.ReturnToField(tc)
        end
    end
    e:GetLabelObject():DeleteGroup()
end

function s.imcon(e)
    return e:GetHandler():GetOverlayGroup():IsExists(s.matfilter,1,nil)
end

function s.matfilter(c)
    return c:IsSetCard(SET_JIYUAN)
end