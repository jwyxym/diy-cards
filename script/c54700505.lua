-- 古旧天晶·卡卢基典瑟拉 54700505
local s,id,o=GetID()
local FLAG_TOKEN_SUMMON=54700502
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    c:EnableReviveLimit()
    aux.AddCodeList(c,54700500)
    
    -- 素材要求：本家/衍生物 合计 3 只
    aux.AddFusionProcFunRep(c, s.anyfilter, 3, true, true)

    -- ① 特殊召唤成功时
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN+CATEGORY_SEARCH+CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 墓地天晶除外，无效并除外对方1张卡
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.descon)
    e2:SetCost(s.descost)
    e2:SetTarget(s.destg)
    e2:SetOperation(s.desop)
    c:RegisterEffect(e2)

    -- ③ 破坏·除外时检索
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_TOHAND)
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCode(EVENT_LEAVE_FIELD)
    e3:SetCountLimit(1,id+2)
    e3:SetCondition(s.thcon3)
    e3:SetTarget(s.thtg3)
    e3:SetOperation(s.thop3)
    c:RegisterEffect(e3)
end

function s.anyfilter(c)
    return (c:IsType(TYPE_EFFECT) and (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500)))
        or c:IsType(TYPE_TOKEN)
end

-- ① 效果处理
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK) end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local ct=math.min(2, Duel.GetLocationCount(tp,LOCATION_MZONE))
    for i=1,ct do
        local token=Duel.CreateToken(tp,TOKEN_CODE)
        Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
    end
    Duel.SpecialSummonComplete()
    if ct>0 then Duel.RegisterFlagEffect(tp,FLAG_TOKEN_SUMMON,RESET_NEVER,0,ct) end
    
    local count=Duel.GetFlagEffect(tp,FLAG_TOKEN_SUMMON)
    local c=e:GetHandler()
    
    -- 3只以上：加攻防
    if count>=3 and c:IsRelateToEffect(e) and c:IsFaceup() then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 0)) then
            local e1=Effect.CreateEffect(c)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(count*300)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD)
            c:RegisterEffect(e1)
            local e2=e1:Clone()
            e2:SetCode(EFFECT_UPDATE_DEFENSE)
            c:RegisterEffect(e2)
        end
    end
    
    -- 5只以上：手卡·墓地特召魔法师族
    if count>=5 then
        if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
            -- 安全过滤，杜绝报错
            local g=Duel.GetMatchingGroup(Card.IsRace,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,RACE_SPELLCASTER)
            g=g:Filter(Card.IsCanBeSpecialSummoned,nil,e,0,tp,false,false)
            if #g>0 then
                if Duel.SelectYesNo(tp, aux.Stringid(id, 7)) then
                    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
                    local sg=g:Select(tp,1,1,nil)
                    if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
                end
            end
        end
    end
    
    -- 7只以上：检索本家
    if count>=7 then
        local g1=Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_DECK,0,nil,54700500)
        local g2=Duel.GetMatchingGroup(s.thfilter_7,tp,LOCATION_DECK,0,nil)
        if #g1>0 and #g2>0 then
            if Duel.SelectYesNo(tp, aux.Stringid(id, 1)) then
                Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id, 3))
                local sg1=g1:Select(tp,1,1,nil)
                local sg2=g2:Select(tp,1,1,nil)
                if #sg1>0 and #sg2>0 then
                    Duel.SendtoHand(sg1,nil,REASON_EFFECT)
                    Duel.SendtoHand(sg2,nil,REASON_EFFECT)
                    Duel.ConfirmCards(1-tp,sg1)
                    Duel.ConfirmCards(1-tp,sg2)
                end
            end
        end
    end
    
    -- 10只以上：赋予抗性
    if count>=10 and c:IsRelateToEffect(e) and c:IsFaceup() then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 2)) then
            local e3=Effect.CreateEffect(c)
            e3:SetType(EFFECT_TYPE_FIELD)
            e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
            e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
            e3:SetTargetRange(LOCATION_MZONE,0)
            e3:SetTarget(s.indesfilter)
            e3:SetValue(1)
            e3:SetReset(RESET_EVENT+RESETS_STANDARD)
            c:RegisterEffect(e3)
            
            local e4=Effect.CreateEffect(c)
            e4:SetType(EFFECT_TYPE_FIELD)
            e4:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
            e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
            e4:SetTargetRange(LOCATION_MZONE,0)
            e4:SetTarget(s.indesfilter)
            e4:SetValue(aux.tgoval)
            e4:SetReset(RESET_EVENT+RESETS_STANDARD)
            c:RegisterEffect(e4)
        end
    end
end

function s.thfilter_7(c)
    return aux.IsCodeListed(c,54700500) and not c:IsCode(54700500) and c:IsAbleToHand()
end
function s.indesfilter(e,c) return c:IsRace(RACE_SPELLCASTER) or c:IsRace(RACE_ILLUSION) end

-- ②
function s.descon(e,tp,eg,ep,ev,re,r,rp) return Duel.GetFlagEffect(tp,54700500)>0 end
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,54700500) end
    Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id, 4))
    local g=Duel.SelectMatchingCard(tp,Card.IsCode,tp,LOCATION_GRAVE,0,1,1,nil,54700500)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
    if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id, 5))
    local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.NegateRelatedChain(tc,RESET_TURN_SET)
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_DISABLE)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e1)
        local e2=Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_DISABLE_EFFECT)
        e2:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e2)
        Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
    end
end

-- ③
function s.thcon3(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsReason(REASON_DESTROY) or c:IsPreviousLocation(LOCATION_REMOVED)
end
function s.thtg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,54700500) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.thop3(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id, 6))
    local g=Duel.SelectMatchingCard(tp,Card.IsCode,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,54700500)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end