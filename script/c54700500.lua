-- 天晶深渊 54700500
local s,id,o=GetID()
local FLAG_ACTIVATE=54700500
local FLAG_TOKEN_SUMMON=54700502
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_DESTROYED)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.spcon2)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.sptg2)
    e2:SetOperation(s.spop2)
    c:RegisterEffect(e2)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,
                TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.RegisterFlagEffect(tp,FLAG_ACTIVATE,RESET_PHASE+PHASE_END,0,1)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local token=Duel.CreateToken(tp,TOKEN_CODE)
    if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)~=0 then
        -- 记录特召衍生物次数
        Duel.RegisterFlagEffect(tp,FLAG_TOKEN_SUMMON,RESET_NEVER,0,1)
        local count=Duel.GetFlagEffect(tp,FLAG_TOKEN_SUMMON)
        -- 根据累计次数掷骰子
        for i=1,count do
            local dice=Duel.TossDice(tp,1)
            if dice==1 or dice==2 then
                local e1=Effect.CreateEffect(e:GetHandler())
                e1:SetType(EFFECT_TYPE_SINGLE)
                e1:SetCode(EFFECT_UPDATE_ATTACK)
                e1:SetValue(400) -- 数值上调至400
                e1:SetReset(RESET_EVENT+RESETS_STANDARD)
                token:RegisterEffect(e1)
                local e2=e1:Clone()
                e2:SetCode(EFFECT_UPDATE_DEFENSE)
                token:RegisterEffect(e2)
            elseif dice==3 or dice==4 then
                Duel.Recover(tp,400,REASON_EFFECT) -- 数值上调至400
            elseif dice==5 or dice==6 then
                Duel.Damage(1-tp,400,REASON_EFFECT) -- 数值上调至400
            end
        end
    end
end

function s.spfilter(c)
    return c:IsType(TYPE_FUSION)
        and (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500))
end
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
    if not eg then return false end
    return eg:IsExists(function(c)
        return c:IsPreviousLocation(LOCATION_MZONE)
            and c:IsPreviousControler(tp)
            and c:IsReason(REASON_DESTROY)
            and s.spfilter(c)
    end,1,nil)
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
    Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingTarget(function(c)
            return s.spfilter(c) and c:IsAbleToSpecialSummon()
        end,tp,LOCATION_GRAVE,0,1,nil)
    end
    local g=Duel.GetMatchingGroup(function(c)
        return s.spfilter(c) and c:IsAbleToSpecialSummon()
    end,tp,LOCATION_GRAVE,0,nil)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(function(c)
        return s.spfilter(c) and c:IsAbleToSpecialSummon()
    end,tp,LOCATION_GRAVE,0,nil)
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local sg=g:Select(tp,1,1,nil)
        Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
    end
end