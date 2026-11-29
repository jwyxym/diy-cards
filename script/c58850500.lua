local s,id=GetID()
local CARD_GAU_KIRI=58850505

function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.e1tg)
    e1:SetOperation(s.e1op)
    c:RegisterEffect(e1)
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e1b)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,3))
    e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_ATKCHANGE+CATEGORY_TOHAND+CATEGORY_DICE)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_TOSS_DICE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+100)
    e2:SetCondition(s.dicecon)
    e2:SetTarget(s.dicetg)
    e2:SetOperation(s.diceop)
    c:RegisterEffect(e2)
end

function s.e1tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    local c=e:GetHandler()
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc~=c end
    if chk==0 then
        return Duel.IsExistingTarget(function(tc) return tc~=c end,tp,LOCATION_MZONE,LOCATION_MZONE,1,c)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectTarget(tp,function(tc) return tc~=c end,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end

function s.e1op(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) then return end
    local code=tc:GetCode()
    local own_destroyed=tc:IsControler(tp)
    if Duel.Destroy(tc,REASON_EFFECT)==0 then return end
    
    if own_destroyed then
        local g=Duel.GetMatchingGroup(s.thmonster_filter,tp,LOCATION_DECK,0,nil,code)
        if #g>0 then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
            local sg=g:Select(tp,1,1,nil)
            if #sg>0 then
                Duel.SendtoHand(sg,nil,REASON_EFFECT)
                Duel.ConfirmCards(1-tp,sg)
            end
        end
    end
    
    if s.destroyed_monster_count(tp)>=3 then
        local g=Duel.GetMatchingGroup(s.gau_filter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
        if #g>0 then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
            local sg=g:Select(tp,1,1,nil)
            if #sg>0 then
                Duel.SendtoHand(sg,nil,REASON_EFFECT)
                Duel.ConfirmCards(1-tp,sg)
            end
        end
    end
end

function s.thmonster_filter(c,code)
    return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_WARRIOR) and c:GetLevel()<=4 and c:GetCode()~=code and c:IsAbleToHand()
end

function s.gau_filter(c)
    return c:IsCode(CARD_GAU_KIRI) and c:IsAbleToHand()
end

function s.destroyed_this_turn(c)
    return c:IsType(TYPE_MONSTER) and c:IsReason(REASON_DESTROY) and c:GetTurnID()==Duel.GetTurnCount()
end

function s.destroyed_monster_count(tp)
    return Duel.GetMatchingGroupCount(s.destroyed_this_turn,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,nil)
end

function s.dicecon(e,tp,eg,ep,ev,re,r,rp)
    return ep==tp
end

function s.dicetg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end

function s.diceop(e,tp,eg,ep,ev,re,r,rp)
    local res=Duel.GetDiceResult()
    if type(res)~="table" then res={res} end
    
    local dmg_times=0
    local atk_times=0
    local equip_times=0
    
    for _,d in ipairs(res) do
        d=tonumber(d)
        if d==1 or d==2 then
            dmg_times=dmg_times+1
        elseif d==3 or d==4 then
            atk_times=atk_times+1
        elseif d==5 or d==6 then
            equip_times=equip_times+1
        end
    end

    if dmg_times>0 then
        Duel.Damage(tp,750*dmg_times,REASON_EFFECT)
    end

    if atk_times>0 then
        local c=e:GetHandler()
        if c:IsRelateToEffect(e) and c:IsFaceup() then
            local e1=Effect.CreateEffect(c)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(750*atk_times)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            c:RegisterEffect(e1)
        end
    end

    if equip_times>0 then
        for _=1,equip_times do
            local g=Duel.GetMatchingGroup(s.equip_filter,tp,LOCATION_DECK,0,nil)
            if #g==0 then break end
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
            local sg=g:Select(tp,1,1,nil)
            if #sg>0 then
                Duel.SendtoHand(sg,nil,REASON_EFFECT)
                Duel.ConfirmCards(1-tp,sg)
            end
        end
    end
end

function s.equip_filter(c)
    return c:IsType(TYPE_EQUIP) and c:IsAbleToHand()
end