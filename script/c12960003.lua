-- ENIS·艾凯娜
-- ID: 12960003
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW+CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_QUICK_O)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetRange(LOCATION_MZONE)
    e1:SetHintTiming(0,TIMING_MAIN_END+TIMING_BATTLE_START)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1000)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tgtg2)
    e2:SetOperation(s.tgop2)
    c:RegisterEffect(e2)
end

function s.splimit(e,c)
    if not c:IsLocation(LOCATION_EXTRA) then return false end
    return not (c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsType(TYPE_FUSION) and (c:IsRace(RACE_DRAGON) or c:IsRace(RACE_INSECT)))
end

-- 【修复】全部改为外部定义带参函数，绝不用闭包
function s.monster_filter(c)
    return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER)
end
function s.spell_filter(c)
    return c:IsCode(12960006)
end
function s.chkfilter(c,tp)
    local typ = c:GetType()
    if typ & TYPE_MONSTER ~= 0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.monster_filter,tp,LOCATION_DECK,0,1,nil)
    elseif typ & TYPE_SPELL ~= 0 then
        return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.spell_filter,tp,LOCATION_DECK,0,1,nil)
    end
    return true
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.chkfilter,tp,LOCATION_HAND,0,1,nil,tp) end
    local g = Duel.GetMatchingGroup(s.chkfilter, tp, LOCATION_HAND, 0, nil, tp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local tc = g:Select(tp,1,1,nil):GetFirst()
    if tc then
        e:SetLabel(tc:GetType())
        Duel.ConfirmCards(1-tp,tc)
        local ee=Effect.CreateEffect(e:GetHandler())
        ee:SetType(EFFECT_TYPE_FIELD)
        ee:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
        ee:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        ee:SetTargetRange(1,0)
        ee:SetTarget(s.splimit)
        ee:SetReset(RESET_PHASE+PHASE_END)
        Duel.RegisterEffect(ee,tp)
    end
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end

function s.spfilter(c,e,tp)
    return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local typ=e:GetLabel()
    if typ & TYPE_MONSTER ~= 0 then
        local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
        if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    elseif typ & TYPE_SPELL ~= 0 then
        local g=Duel.SelectMatchingCard(tp,s.spell_filter,tp,LOCATION_DECK,0,1,1,nil)
        Duel.SSet(tp,g)
    elseif typ & TYPE_TRAP ~= 0 then
        if c:IsRelateToEffect(e) then Duel.Remove(c,POS_FACEUP,REASON_EFFECT) end
        if Duel.Draw(tp,2,REASON_EFFECT)>0 then
            if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 then
                local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_HAND,0,1,1,nil)
                Duel.Remove(dg,POS_FACEUP,REASON_EFFECT)
            end
        end
    end
end

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
    Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
end
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)<=0 then return end
    local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
    Duel.SendtoHand(g,nil,REASON_EFFECT)
end