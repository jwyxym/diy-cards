-- 魔恋的天晶 54700025
local s,id,o=GetID()
local FLAG_RELEASE=54700501
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    aux.AddCodeList(c,54700500)

    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_DESTROY+CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tgtg)
    e1:SetOperation(s.tgop)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.gycon) 
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

function s.gycon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():GetTurnID() ~= Duel.GetTurnCount()
end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK)
        local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>1
            and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK)
        return b1 or b2
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,0,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,0)
end

function s.filter1(c,e)
    return not c:IsImmuneToEffect(e)
end
function s.filter2(c,e,tp,m,f,chkf)
    return c:IsType(TYPE_FUSION) and (c:IsRace(RACE_SPELLCASTER) or c:IsRace(RACE_ILLUSION)) and (not f or f(c))
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK)
    local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>1
        and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK)
    local op=0
    if b1 and b2 then
        op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
    elseif not b1 then
        op=1
    end

    if op==0 then
        if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
        local token=Duel.CreateToken(tp,TOKEN_CODE)
        if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)~=0 then
            Duel.RegisterFlagEffect(tp,54700502,RESET_NEVER,0,1)
            local seq=token:GetSequence()
            local g=Duel.GetMatchingGroup(function(c) return c:GetSequence()==seq end, tp, 0, LOCATION_ONFIELD, nil)
            if #g>0 then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
                local sg=g:Select(tp,1,1,nil)
                Duel.Destroy(sg,REASON_EFFECT)
            end
        end
    else
        local ct=math.min(2, Duel.GetLocationCount(tp,LOCATION_MZONE))
        for i=1,ct do
            local token=Duel.CreateToken(tp,TOKEN_CODE)
            if Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP) then
                Duel.RegisterFlagEffect(tp,54700502,RESET_NEVER,0,1)
            end
        end
        Duel.SpecialSummonComplete()
        
        local chkf=tp
        local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
        -- 天晶效果：自己场上·墓地的怪兽作为素材
        mg1:Merge(Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_GRAVE,0,nil,TYPE_MONSTER))
        
        local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
        if #sg1>0 then
            if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
                local tc=sg1:Select(tp,1,1,nil):GetFirst()
                
                -- 官方标准选材函数
                local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
                if #mat1>0 then
                    -- 魔恋的天晶：将素材全部除外
                    Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
                    Duel.BreakEffect()
                    Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
                    tc:CompleteProcedure()
                end
            end
        end
    end
end

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsType,1,nil,TYPE_TOKEN) end
    local g=Duel.SelectReleaseGroup(tp,Card.IsType,1,1,nil,TYPE_TOKEN)
    Duel.Release(g,REASON_COST)
    Duel.RegisterFlagEffect(tp,FLAG_RELEASE,RESET_NEVER,0,1)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        if e:GetHandler():GetTurnID() == Duel.GetTurnCount() then return false end
        return e:GetHandler():IsAbleToHand()
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end

function s.thfilter_sp(c)
    return c:IsType(TYPE_SPELL) and (c:IsCode(54700500) or aux.IsCodeListed(c,54700500)) and c:IsAbleToHand()
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        if Duel.SendtoHand(c,nil,REASON_EFFECT)~=0 then
            Duel.ConfirmCards(1-tp,c)
            local g=Duel.GetMatchingGroup(s.thfilter_sp,tp,LOCATION_REMOVED,0,nil)
            if #g>0 then
                if Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
                    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
                    local sg=g:Select(tp,1,1,nil)
                    if #sg>0 then
                        Duel.BreakEffect()
                        Duel.SendtoHand(sg,nil,REASON_EFFECT)
                        Duel.ConfirmCards(1-tp,sg)
                    end
                end
            end
        end
    end
end