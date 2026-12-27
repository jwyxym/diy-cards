local s,id=GetID()
local id_inf = 58850000
local id_rabbit = 58850200

function s.initial_effect(c)
    aux.AddCodeList(c, id_inf, id_rabbit)

    -- ①：场上有兔子洞或记述怪兽，手卡特召
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon1)
    c:RegisterEffect(e1)

    -- ②：召唤·特召成功，破坏自己1卡，检索/除外记述怪兽
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
    local e2b=e2:Clone()
    e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2b)

    -- ③：被除外，卡组除外1只仪式怪兽，盖放那只仪式怪兽记述卡名的魔法卡
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_REMOVE+CATEGORY_SSET)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_REMOVE)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCountLimit(1,id+2)
    e3:SetTarget(s.tg3)
    e3:SetOperation(s.op3)
    c:RegisterEffect(e3)
end

function s.spcon1(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(function(tc)
            return tc:IsFaceup() and (tc:IsCode(id_rabbit) or aux.IsCodeListed(tc, id_rabbit))
        end,tp,LOCATION_ONFIELD,0,1,nil)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,LOCATION_ONFIELD,0,1,nil)
        and Duel.IsExistingMatchingCard(function(c)
            return c:IsType(TYPE_MONSTER) and (c:IsCode(id_rabbit) or aux.IsCodeListed(c, id_rabbit))
                and (c:IsAbleToHand() or c:IsAbleToRemove())
        end,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local dg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,0,1,1,nil)
    if #dg>0 and Duel.Destroy(dg,REASON_EFFECT)~=0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,function(c)
            return c:IsType(TYPE_MONSTER) and (c:IsCode(id_rabbit) or aux.IsCodeListed(c, id_rabbit))
                and (c:IsAbleToHand() or c:IsAbleToRemove())
        end,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
        local tc=g:GetFirst()
        if tc then
            if tc:IsRace(RACE_ILLUSION) then
                Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
            else
                Duel.SendtoHand(tc,nil,REASON_EFFECT)
                Duel.ConfirmCards(1-tp,tc)
            end
        end
    end
end

function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(function(c)
        return c:IsType(TYPE_RITUAL) and c:IsAbleToRemove()
    end,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end

function s.op3(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,function(c)
        return c:IsType(TYPE_RITUAL) and c:IsAbleToRemove()
    end,tp,LOCATION_DECK,0,1,1,nil)
    local tc=g:GetFirst()
    if not tc then return end

    -- 只看被除外仪式怪兽记述了什么卡名（排除前先找魔法，防止老引擎清掉CodeList）
    local sg=Duel.GetMatchingGroup(function(c)
        return c:IsType(TYPE_SPELL) and c:IsSSetable()
            and aux.IsCodeListed(tc, c:GetCode())
    end,tp,LOCATION_DECK,0,nil)

    local sc=nil
    if #sg>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
        sc=sg:Select(tp,1,1,nil):GetFirst()
    end

    if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and sc and sc:IsLocation(LOCATION_DECK) and sc:IsSSetable() then
        Duel.SSet(tp,sc)
    end
end