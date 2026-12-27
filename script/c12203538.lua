local s,id,o=GetID()
function s.initial_effect(c)
    -- 卡的发动
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)
    -- ① 自己主要阶段（起动效果）
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.cl1con)
    e1:SetTarget(s.cl1tg)
    e1:SetOperation(s.cl1op)
    c:RegisterEffect(e1)
    -- ① 对方把怪兽召唤·特殊召唤：复用 e1 的其余部分
    local e2=e1:Clone()
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCondition(s.cl1con2)
    c:RegisterEffect(e2)
    local e2b=e2:Clone()
    e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2b)
    -- ② 对方把场上的怪兽效果发动时
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_ATKCHANGE)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_CHAINING)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+o)
    e3:SetCondition(s.cl2con)
    e3:SetOperation(s.cl2op)
    c:RegisterEffect(e3)
end

function s.cl1con(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()==tp and Duel.IsMainPhase()
end

function s.cl1con2(e,tp,eg,ep,ev,re,r,rp)
    return ep==1-tp or eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end

function s.cl1filter(c)
    return c:IsSetCard(0xa06) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end

function s.cl1tg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsPlayerCanSpecialSummonMonster(tp,c:GetCode(),0xa06,TYPE_MONSTER+TYPE_EFFECT,2000,0,4,RACE_AQUA,ATTRIBUTE_EARTH)
            and Duel.IsExistingMatchingCard(s.cl1filter,tp,LOCATION_DECK,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.cl1op(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    if not Duel.IsPlayerCanSpecialSummonMonster(tp,c:GetCode(),0xa06,TYPE_MONSTER+TYPE_EFFECT,2000,0,4,RACE_AQUA,ATTRIBUTE_EARTH) then return end
    c:AddMonsterAttribute(TYPE_EFFECT,ATTRIBUTE_EARTH,RACE_AQUA,4,2000,0)
    if Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)~=0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
        local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.cl1filter),tp,LOCATION_DECK,0,1,1,nil)
        if #g>0 then
            Duel.SSet(tp,g)
        end
    end
end

function s.cl2con(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if rp~=1-tp then return false end
    if c:GetSummonType()~=SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF then return false end
    if not re or not re:IsActiveType(TYPE_MONSTER) then return false end
    local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
    return loc==LOCATION_MZONE
end

function s.cl2op(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=re:GetHandler()
    if tc and tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) then
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(-2000)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e1)
    end
    if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_MZONE)
        and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and c:IsCanBePlacedOnField() then
        Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
    end
end