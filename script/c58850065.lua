local s,id=GetID()
local id_inf = 58850000
local id_rabbit = 58850200

function s.is_rabbit_mentioned(c)
    local code=c:GetCode()
    return code==id_rabbit or aux.IsCodeListed(c, id_rabbit)
        or code==58850065 or code==58850015 or code==58850055
        or code==58850035 or code==58850045 or code==58850075
        or code==58850105 or code==58850025
end
function s.is_dream_mentioned(c)
    local code=c:GetCode()
    -- 严格判断：只有真正记述「梦想无限大！」的卡才返回 true
    return code==id_inf or aux.IsCodeListed(c, id_inf)
        or code==58850065 or code==58850015 or code==58850055
        or code==58850045 or code==58850075 or code==58850105
end

function s.initial_effect(c)
    c:EnableReviveLimit()
    aux.AddCodeList(c, id_inf, id_rabbit)

    -- ①：手卡除外自身（COST），卡组·墓地除外兔子洞或记述卡
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCost(aux.bfgcost)
    e1:SetTarget(s.rmtg1)
    e1:SetOperation(s.rmop1)
    c:RegisterEffect(e1)

    -- ②：仪式召唤成功，卡组除外兔子洞记述卡；若有梦想无限大记述则再除外场上1张其他卡
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.con2)
    e2:SetTarget(s.rmtg2)
    e2:SetOperation(s.rmop2)
    c:RegisterEffect(e2)

    -- ③：双方主要阶段，除外区10张以上，选除外区1张卡加入自己手卡，之后选对方场上·墓地同种类卡除外
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_FREE_CHAIN)
    e3:SetRange(LOCATION_MZONE)
    e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e3:SetCountLimit(1,id+2)
    e3:SetCondition(s.con3)
    e3:SetTarget(s.thtg3)
    e3:SetOperation(s.thop3)
    c:RegisterEffect(e3)
end

function s.rmfilter1(c)
    return c:IsAbleToRemove() and s.is_rabbit_mentioned(c)
end
function s.rmtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.rmop1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
function s.rmtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter1,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
function s.rmop2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter1,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        local is_inf=s.is_dream_mentioned(tc)
        if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)~=0 and is_inf then
            local c=e:GetHandler()
            local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
            if #rg>0 then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
                local dg=rg:Select(tp,1,1,nil)
                Duel.Remove(dg,POS_FACEUP,REASON_EFFECT)
            end
        end
    end
end

function s.con3(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetFieldGroupCount(tp,LOCATION_REMOVED,LOCATION_REMOVED)>=10
end
function s.thtg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE)
end
function s.thop3(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        if Duel.SendtoHand(tc,tp,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
            Duel.ConfirmCards(1-tp,tc)
            local typ=0
            if tc:IsType(TYPE_MONSTER) then typ=TYPE_MONSTER
            elseif tc:IsType(TYPE_SPELL) then typ=TYPE_SPELL
            else typ=TYPE_TRAP end
            local rg=Duel.GetMatchingGroup(function(c)
                return c:IsAbleToRemove() and c:IsType(typ)
            end,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
            if #rg>0 then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
                local dg=rg:Select(tp,1,1,nil)
                Duel.Remove(dg,POS_FACEUP,REASON_EFFECT)
            end
        end
    end
end