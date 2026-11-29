-- 魔醉的教师 54700040
local s,id,o=GetID()
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    aux.AddCodeList(c,54700500)

    -- ① 召唤·特殊召唤
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tktg)
    e1:SetOperation(s.tkop)
    c:RegisterEffect(e1)
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e1b)

    -- ② 衍生物攻击力上升500
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(LOCATION_MZONE,0)
    e2:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_TOKEN))
    e2:SetValue(500)
    c:RegisterEffect(e2)

    -- ③ 墓地除外检索
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_TOHAND)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+1)
    e3:SetCost(s.cost3)
    e3:SetTarget(s.tg3)
    e3:SetOperation(s.op3)
    c:RegisterEffect(e3)
end

function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1
        and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK) end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,0)
end

function s.tkop(e,tp,eg,ep,ev,re,r,rp)
    local ct=math.min(2, Duel.GetLocationCount(tp,LOCATION_MZONE))
    for i=1,ct do
        local token=Duel.CreateToken(tp,TOKEN_CODE)
        if Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP) then
            Duel.RegisterFlagEffect(tp,54700502,RESET_NEVER,0,1)
        end
    end
    Duel.SpecialSummonComplete()
end

function s.costfilter(c)
    return (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500))
end

function s.cost3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,0))
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
    e:SetLabel(g:GetFirst():GetCode())
end

function s.thfilter(c,code)
    return (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500))
        and not c:IsCode(code) and c:IsAbleToHand()
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local code=e:GetLabel()
        return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,code)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op3(e,tp,eg,ep,ev,re,r,rp)
    local code=e:GetLabel()
    Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,code)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end