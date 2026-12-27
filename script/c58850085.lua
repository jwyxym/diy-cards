local s,id=GetID()
local id_inf = 58850000

function s.is_dream_mentioned(c)
    return c:IsCode(id_inf) or aux.IsCodeListed(c, id_inf)
end

function s.initial_effect(c)
    aux.AddCodeList(c, id_inf)

    -- ①：速攻魔法发动，二选一
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetHintTiming(0,TIMING_END_PHASE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ②：墓地除外自身，特召同属性怪兽
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1)
    e2:SetCost(aux.bfgcost)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- 选项A：仪式召唤
function s.ritfilter(c,e,tp)
    return c:IsType(TYPE_RITUAL) and c:IsRace(RACE_PSYCHO)
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.matfilter(c)
    return c:IsReleasable() and c:GetLevel()>0
end
function s.check_rit(tp,e)
    local rg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,nil,e,tp)
    if #rg==0 then return false end
    local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
    if #mg==0 then return false end
    return mg:GetSum(Card.GetLevel)>0
end

-- 选项B：同调召唤
function s.synfilter(c,tp)
    return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_PSYCHO)
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
end
function s.check_syn(tp,e)
    local tg=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,tp)
    if #tg==0 then return false end
    local has_req=Duel.IsExistingMatchingCard(function(c)
        return c:IsFaceup() and c:IsControler(tp) and c:IsType(TYPE_SYNCHRO)
            and s.is_dream_mentioned(c)
    end,tp,LOCATION_MZONE,0,1,nil)
    if not has_req then return false end
    local has_tuner=Duel.IsExistingMatchingCard(function(c)
        return c:IsFaceup() and c:IsType(TYPE_TUNER) and c:GetLevel()>0
    end,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
    return has_tuner
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return s.check_rit(tp,e) or s.check_syn(tp,e)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED+LOCATION_EXTRA)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local b_rit=s.check_rit(tp,e)
    local b_syn=s.check_syn(tp,e)
    if not b_rit and not b_syn then return end

    local op=0
    if b_rit and b_syn then
        op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
    elseif b_rit then
        op=0
    else
        op=1
    end

    if op==0 then
        -- 仪式召唤
        local rg=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,nil,e,tp)
        if #rg==0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local rc=rg:Select(tp,1,1,nil):GetFirst()
        if not rc then return end
        local lv=rc:GetLevel()

        local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
        if mg:GetSum(Card.GetLevel)<lv then return end

        local sg=Group.CreateGroup()
        local sum=0
        while sum<lv do
            local fg=mg:Filter(function(c) return c:GetLevel()>0 end,nil)
            if #fg==0 then return end
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
            local sel=fg:Select(tp,1,1,nil):GetFirst()
            if not sel then return end
            sg:AddCard(sel)
            mg:RemoveCard(sel)
            sum=sum+sel:GetLevel()
        end

        if Duel.Release(sg,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)>0 then
            if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
                rc:CompleteProcedure()
            end
        end
    else
        -- 同调召唤
        local tg=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,tp)
        if #tg==0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local rc=tg:Select(tp,1,1,nil):GetFirst()
        if not rc then return end
        local lv=rc:GetLevel()

        local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
        if #mg==0 then return end

        local sg=Group.CreateGroup()
        local sum=0
        while sum<lv do
            local fg=mg:Filter(function(c)
                return c:GetLevel()>0 and sum+c:GetLevel()<=lv
            end,nil)
            if #fg==0 then return end
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SEND)
            local sel=fg:Select(tp,1,1,nil):GetFirst()
            if not sel then return end
            sg:AddCard(sel)
            mg:RemoveCard(sel)
            sum=sum+sel:GetLevel()
        end

        if sg:GetSum(Card.GetLevel)~=lv then return end
        local has_req=sg:IsExists(function(c)
            return c:IsControler(tp) and c:IsType(TYPE_SYNCHRO) and s.is_dream_mentioned(c)
        end,1,nil)
        local has_tuner=sg:IsExists(Card.IsType,1,nil,TYPE_TUNER)
        if not (has_req and has_tuner) then return end

        if Duel.SendtoGrave(sg,REASON_EFFECT+REASON_MATERIAL+REASON_SYNCHRO)>0 then
            if Duel.SpecialSummon(rc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
                rc:CompleteProcedure()
            end
        end
    end
end

-- ②效果：特召同属性怪兽
function s.gyfilter(c,e,tp,attr)
    return c:IsAttribute(attr) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp)
            and chkc:IsRace(RACE_PSYCHO) and chkc:IsType(TYPE_SYNCHRO)
    end
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingTarget(function(c)
                return c:IsFaceup() and c:IsRace(RACE_PSYCHO) and c:IsType(TYPE_SYNCHRO)
            end,tp,LOCATION_MZONE,0,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    local g=Duel.SelectTarget(tp,function(c)
        return c:IsFaceup() and c:IsRace(RACE_PSYCHO) and c:IsType(TYPE_SYNCHRO)
    end,tp,LOCATION_MZONE,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) then return end
    local attr=tc:GetAttribute()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,attr)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end