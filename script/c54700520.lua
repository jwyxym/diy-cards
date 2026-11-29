-- 魔恋的爱慕·希姆 54700520
local s,id,o=GetID()
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    aux.AddCodeList(c,54700500)

    -- ① 召唤·特殊召唤
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_TOKEN+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e1b)

    -- ② 融合
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetHintTiming(0,TIMING_MAIN_END)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.fuscon)
    e2:SetTarget(s.fustg)
    e2:SetOperation(s.fusop)
    c:RegisterEffect(e2)
end

function s.thfilter(c)
    return c:IsType(TYPE_MONSTER) and not c:IsLevel(3)
        and (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500))
        and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,0,1,nil,TYPE_TOKEN)
        and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK) then
        if Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
            local token=Duel.CreateToken(tp,TOKEN_CODE)
            if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)~=0 then
                Duel.RegisterFlagEffect(tp,54700502,RESET_NEVER,0,1)
            end
        end
    end
end

function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
    local ph=Duel.GetCurrentPhase()
    return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
function s.filter1(c,e)
    return not c:IsImmuneToEffect(e)
end
function s.filter2(c,e,tp,m,f,chkf)
    return c:IsType(TYPE_FUSION) and (c:IsRace(RACE_SPELLCASTER) or c:IsRace(RACE_ILLUSION)) and (not f or f(c))
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
function s.gravefusfilter(c)
    return c:IsRace(RACE_SPELLCASTER) and c:IsAbleToRemove()
end

function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local chkf=tp
        local mg1=Duel.GetFusionMaterial(tp)
        local c=e:GetHandler()
        -- 如果把自身作为融合素材，允许使用墓地的魔法师族
        if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_MZONE) then
            mg1:Merge(Duel.GetMatchingGroup(s.gravefusfilter,tp,LOCATION_GRAVE,0,nil))
        end
        return Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.fusop(e,tp,eg,ep,ev,re,r,rp)
    local chkf=tp
    local c=e:GetHandler()
    local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
    if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_MZONE) then
        mg1:Merge(Duel.GetMatchingGroup(s.gravefusfilter,tp,LOCATION_GRAVE,0,nil))
    end
    
    local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
    if #sg1>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local tc=sg1:Select(tp,1,1,nil):GetFirst()
        
        -- 官方标准选材函数，5个参数，绝对不报错
        local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
        if #mat1>0 then
            -- 区分场上·手卡（送墓）和墓地（除外）
            local rm=mat1:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
            local gm=mat1:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_MZONE)
            
            if #rm>0 then Duel.Remove(rm,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION) end
            if #gm>0 then Duel.SendtoGrave(gm,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION) end
            
            Duel.BreakEffect()
            Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
            tc:CompleteProcedure()
        end
    end
end