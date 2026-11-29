local s,id=GetID()
local id_inf = 58850000
function s.initial_effect(c)
    aux.AddCodeList(c, id_inf)
    
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_SINGLE)
    e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
    e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e0:SetCondition(s.actcon)
    c:RegisterEffect(e0)

    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1, id)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
    e2:SetHintTiming(0, TIMING_DRAW_PHASE+TIMING_STANDBY_PHASE+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_DAMAGE_STEP+TIMING_END_PHASE)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.rmcon)
    e2:SetTarget(s.rmtg)
    e2:SetOperation(s.rmop)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_CHAINING)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCountLimit(1,id+2)
    e3:SetCondition(s.negcon)
    e3:SetTarget(s.negtg)
    e3:SetOperation(s.negop)
    c:RegisterEffect(e3)
end

function s.actcon(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and aux.IsCodeListed(c, id_inf) end,tp,LOCATION_MZONE,0,nil)
    return g:GetCount()>=2
end

function s.spfilter(c,e,tp)
    return aux.IsCodeListed(c, id_inf) and c:IsType(TYPE_MONSTER) and (c:IsAbleToHand() or c:IsCanBeSpecialSummoned(e,0,tp,false,false))
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
    if #g==0 then return end
    if not Duel.SelectYesNo(tp, aux.Stringid(id, 3)) then return end
    
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local sg=g:Select(tp,1,1,nil)
    local tc=sg:GetFirst()
    if not tc then return end
    local b1=tc:IsAbleToHand()
    local b2=tc:IsCanBeSpecialSummoned(e,0,tp,false,false) and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0)
    local op=0
    if b1 and b2 then op=Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))
    elseif b2 then op=1 end
    if op==0 then
        Duel.SendtoHand(tc,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,tc)
    else
        local targetp=tp
        if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 then
            if Duel.SelectOption(tp,aux.Stringid(id,6),aux.Stringid(id,7))==1 then targetp=1-tp end
        elseif Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 then targetp=1-tp end
        Duel.SpecialSummon(tc,0,tp,targetp,false,false,POS_FACEUP)
    end
end

function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and aux.IsCodeListed(c, id_inf) end,tp,LOCATION_MZONE,0,nil)
    return g:GetCount()>=3
end

function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_ONFIELD)
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    local g=Group.CreateGroup()
    
    if Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD) > 0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 8)) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
            local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
            g:Merge(sg)
        end
    end
    
    if Duel.GetFieldGroupCount(tp,0,LOCATION_GRAVE) > 0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 9)) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
            local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
            g:Merge(sg)
        end
    end
    
    if Duel.GetFieldGroupCount(tp,0,LOCATION_EXTRA) > 0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 10)) then
            local eg=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA):RandomSelect(tp,1)
            g:Merge(eg)
        end
    end
    
    g:AddCard(c)
    Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    if rp==tp then return false end
    if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
    local f1=Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(id_inf) end,tp,LOCATION_ONFIELD,0,1,nil)
    local f2=Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and aux.IsCodeListed(c, id_inf) end,tp,LOCATION_ONFIELD,0,1,nil)
    return f1 and f2 and Duel.IsChainNegatable(ev)
end

function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.NegateEffect(ev)~=0 then
        local g2=Duel.GetMatchingGroup(Card.IsDestructable,tp,0,LOCATION_SZONE,nil)
        if g2:GetCount()>0 then
            if Duel.SelectYesNo(tp, aux.Stringid(id, 11)) then
                local g1=Duel.GetMatchingGroup(Card.IsDestructable,tp,LOCATION_SZONE,0,nil)
                local sg=Group.CreateGroup()
                if g1:GetCount()>0 then
                    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
                    sg:Merge(g1:Select(tp,1,1,nil))
                end
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
                sg:Merge(g2:Select(tp,1,1,nil))
                Duel.Destroy(sg,REASON_EFFECT)
            end
        end
    end
end