--无底沼的幻人
local s,id,o=GetID()
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e0:SetCondition(s.cl_dol_actcon)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_SUMMON+TIMING_SPSUMMON)
	e1:SetTarget(s.cl_dol_tg)
	e1:SetOperation(s.cl_dol_op)
	c:RegisterEffect(e1)
end
function s.cl_dol_actcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsEnvironment(12203172,tp)
end

s.cl_dol_used={}

function s.cl_dol_filter(c,tp,code)
    if not (c:IsSetCard(0xa06) and c:IsType(TYPE_SPELL+TYPE_TRAP)) then return false end
    if not (c:IsType(TYPE_FIELD) or c:IsType(TYPE_CONTINUOUS)) then return false end
    if c:IsCode(code) then return false end
    if s.cl_dol_used[c:GetCode()]==Duel.GetTurnCount() then return false end
    return true
end

function s.cl_dol_tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.cl_dol_filter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp,e:GetHandler():GetCode())
    end
end

function s.cl_dol_copy(e,tp,pc,eg,ep,ev,re,r,rp)
    local te,ceg,cep,cev,cre,cr,crp=pc:CheckActivateEffect(false,true,true)
    if not te then return end
    local tg=te:GetTarget()
    if tg then tg(e,tp,ceg,cep,cev,cre,cr,crp,1) end
    local op=te:GetOperation()
    if op then op(e,tp,eg,ep,ev,re,r,rp) end
end

function s.cl_dol_op(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    c:AddMonsterAttribute(TYPE_NORMAL+TYPE_TRAP,ATTRIBUTE_EARTH,RACE_AQUA,4,0,2000)
    if Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)==0 then return end
    local g=Duel.GetMatchingGroup(s.cl_dol_filter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,tp,c:GetCode())
    if g:GetCount()>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
        local sg=g:Select(tp,1,1,nil)
        local pc=sg:GetFirst()
        if pc then
            local loc=LOCATION_SZONE
            if pc:IsType(TYPE_FIELD) then loc=LOCATION_FZONE end
            if Duel.MoveToField(pc,tp,tp,loc,POS_FACEUP,true) then
                s.cl_dol_used[pc:GetCode()]=Duel.GetTurnCount()
                s.cl_dol_copy(e,tp,pc,eg,ep,ev,re,r,rp)
            end
        end
    end
    local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
    if mg:GetCount()==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local tg=mg:Select(tp,1,1,nil)
    local tc=tg:GetFirst()
    if not tc then return end
    local code=c:GetCode()
    local op=Duel.SelectOption(tp,aux.Stringid(code,2),aux.Stringid(code,3))
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetReset(RESET_EVENT+RESETS_STANDARD)
    if op==0 then
        e2:SetValue(2000)
    else
        e2:SetValue(-2000)
    end
    tc:RegisterEffect(e2)
end
