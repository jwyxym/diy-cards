-- 爱恋的侵蚀·希姆 54700535
local s,id,o=GetID()
local FLAG_RELEASE=54700501
local FLAG_ACTIVATE=54700500
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    aux.AddCodeList(c,54700500)
    c:EnableReviveLimit()
    aux.AddFusionProcFun2(c,s.mf1,s.mf2,false,false)

    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCondition(s.sprcon)
    e0:SetTarget(s.sprtg)
    e0:SetOperation(s.sprop)
    c:RegisterEffect(e0)

    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_TOKEN+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_ATTACK_ANNOUNCE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCondition(s.atkcon)
    e2:SetOperation(s.atkop)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_CHAINING)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+1)
    e3:SetCondition(s.negcon)
    e3:SetCost(s.negcost)
    e3:SetTarget(s.negtg)
    e3:SetOperation(s.negop)
    c:RegisterEffect(e3)

    local e4=Effect.CreateEffect(c)
    e4:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
    e4:SetType(EFFECT_TYPE_QUICK_O)
    e4:SetCode(EVENT_CHAINING)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(1,id+2)
    e4:SetCondition(s.negcon2)
    e4:SetCost(s.negcost)
    e4:SetTarget(s.negtg)
    e4:SetOperation(s.negop)
    c:RegisterEffect(e4)
end

function s.mf1(c)
    return c:IsType(TYPE_EFFECT)
        and (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500))
end
function s.mf2(c)
    return c:IsRace(RACE_ILLUSION) and not c:IsType(TYPE_EFFECT)
end

function s.sprfilter1(c,tp)
    return s.mf1(c) and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
end
function s.sprfilter2(c,tp)
    return s.mf2(c) and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
end
function s.sprcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.IsExistingMatchingCard(s.sprfilter1,tp,LOCATION_MZONE,0,1,nil,tp)
        and Duel.IsExistingMatchingCard(s.sprfilter2,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    if chk==0 then return true end
    local g1=Duel.GetMatchingGroup(s.sprfilter1,tp,LOCATION_MZONE,0,nil,tp)
    local g2=Duel.GetMatchingGroup(s.sprfilter2,tp,LOCATION_MZONE,0,nil,tp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg1=g1:Select(tp,1,1,nil)
    if #sg1==0 then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg2=g2:Select(tp,1,1,nil)
    if #sg2==0 then return false end
    sg1:Merge(sg2)
    sg1:KeepAlive()
    e:SetLabelObject(sg1)
    return true
end
function s.sprop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g then return end
    Duel.Release(g,REASON_COST+REASON_MATERIAL)
    g:DeleteGroup()
end

function s.thfilter(c)
    return (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500)) and c:IsAbleToHand()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,tp,LOCATION_DECK)
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,0,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local can_search=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    local can_token=Duel.GetFlagEffect(tp,FLAG_ACTIVATE)>0
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    local op
    if can_search and can_token then
        op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
    elseif can_search then
        op=0
    elseif can_token then
        op=1
    else
        return
    end
    if op==0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
        if #g>0 then
            Duel.SendtoHand(g,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g)
        end
    else
        local ct=Duel.GetLocationCount(tp,LOCATION_MZONE)
        for i=1,ct do
            if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then break end
            local token=Duel.CreateToken(tp,TOKEN_CODE)
            if Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP) then
                -- 修复：每次特召都记录
                Duel.RegisterFlagEffect(tp,54700502,RESET_NEVER,0,1)
            end
        end
        Duel.SpecialSummonComplete()
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_FIELD)
        e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
        e1:SetTargetRange(1,0)
        e1:SetTarget(s.splimit)
        e1:SetReset(RESET_PHASE+PHASE_END)
        Duel.RegisterEffect(e1,tp)
    end
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp)
    return c and c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetAttacker()
    return tc and tc:IsControler(tp)
        and (tc:IsCode(54700500) or tc:IsCode(TOKEN_CODE) or aux.IsCodeListed(tc,54700500))
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetAttacker()
    if tc and tc:IsFaceup() then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(1000)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
        tc:RegisterEffect(e1)
    end
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    return re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
function s.negcon2(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetFlagEffect(tp,FLAG_RELEASE)>=10
        and s.negcon(e,tp,eg,ep,ev,re,r,rp)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsType,1,nil,TYPE_TOKEN) end
    local g=Duel.SelectReleaseGroup(tp,Card.IsType,1,1,nil,TYPE_TOKEN)
    Duel.Release(g,REASON_COST)
    Duel.RegisterFlagEffect(tp,FLAG_RELEASE,RESET_NEVER,0,1)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    if re:GetHandler():IsAbleToRemove() then
        Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
    end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    Duel.NegateActivation(ev)
    if re:GetHandler():IsRelateToEffect(re) then
        Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)
    end
end