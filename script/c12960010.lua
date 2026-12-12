-- ENIS·矩阵
-- ID: 12960010
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
    e2:SetRange(LOCATION_SZONE)
    e2:SetTargetRange(0,LOCATION_MZONE)
    e2:SetValue(s.atktg)
    e2:SetCondition(s.atkcon)
    c:RegisterEffect(e2)
    -- 配合不能直接攻击
    local e2b=e2:Clone()
    e2b:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
    e2b:SetValue(1)
    c:RegisterEffect(e2b)

    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,0))
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCountLimit(1,id)
    e3:SetTarget(s.tgtg)
    e3:SetOperation(s.tgop)
    c:RegisterEffect(e3)

    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,1))
    e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e4:SetProperty(EFFECT_FLAG_DELAY)
    e4:SetCode(EVENT_REMOVE)
    e4:SetRange(LOCATION_REMOVED)
    e4:SetCountLimit(1,id+1000)
    e4:SetTarget(s.tgtg2)
    e4:SetOperation(s.tgop2)
    c:RegisterEffect(e4)
end

function s.atkcon(e)
    return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) end,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 【修复】使用 GetMaxGroup 判定最高攻击力
function s.atktg(e,c)
    local tp=e:GetHandlerPlayer()
    local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
    local tg=mg:GetMaxGroup(Card.GetAttack)
    return not tg:IsContains(c)
end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local b1=Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,nil)
    local b2=Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToDeck() end,tp,LOCATION_GRAVE,0,1,nil)
    if chk==0 then return b1 or b2 end
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local b1=Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,nil)
    local b2=Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToDeck() end,tp,LOCATION_GRAVE,0,1,nil)
    local op=0
    if b1 and b2 then op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
    elseif b2 then op=1 end
    if op==0 then
        local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,3,nil)
        if #g>0 then
            Duel.SendtoGrave(g,REASON_EFFECT)
            if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
                and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND,0,1,nil)
                and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
                local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND,0,1,1,nil)
                if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
            end
        end
    else
        local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsAbleToDeck() end,tp,LOCATION_GRAVE,0,1,3,nil)
        if #g>0 then
            Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
            if Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) end,tp,LOCATION_DECK,0,1,nil) 
                and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
                local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) end,tp,LOCATION_DECK,0,1,1,nil)
                if #sg>0 then Duel.Remove(sg,POS_FACEUP,REASON_EFFECT) end
            end
        end
    end
end

function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND,0,1,nil) end
end
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND,0,1,1,nil)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
        local dg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,1,nil)
        if #dg>0 then Duel.Remove(dg,POS_FACEUP,REASON_EFFECT) end
    end
end