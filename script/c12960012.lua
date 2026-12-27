-- ENIS·玛特罗娜
-- ID: 12960012
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    
    -- 手写特召手续
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCondition(s.spcon)
    e0:SetTarget(s.sptg)
    e0:SetOperation(s.spop)
    c:RegisterEffect(e0)
    
    -- 防死苏拦截
    local e00=Effect.CreateEffect(c)
    e00:SetType(EFFECT_TYPE_SINGLE)
    e00:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e00:SetCode(EFFECT_SPSUMMON_CONDITION)
    e00:SetValue(s.splimit) 
    c:RegisterEffect(e00)

    -- ① 特召成功
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tgtg1)
    e1:SetOperation(s.tgop1)
    c:RegisterEffect(e1)

    -- ② 墓地除外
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

function s.splimit(e,se,sp,st)
    return not e:GetHandler():IsLocation(LOCATION_EXTRA)
end

function s.matfilter(c) 
    return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) 
end

function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetMatchingGroupCount(s.matfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,nil) >= 2
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    if chk==0 then return true end
    local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,nil)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg=g:Select(tp,2,99,nil)
    if #sg>=2 then
        sg:KeepAlive()
        e:SetLabelObject(sg)
        return true
    end
    return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if g then
        Duel.Release(g,REASON_COST+REASON_MATERIAL+REASON_FUSION)
        g:DeleteGroup()
    end
end

-- ①
function s.setfilter(c)
    return c:IsSetCard(0x918) and c:IsType(TYPE_CONTINUOUS) and (c:IsType(TYPE_SPELL) or c:IsType(TYPE_TRAP))
end

function s.tgtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end

function s.tgop1(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
    local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
    local tc=g:GetFirst()
    if tc then
        Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
    end
    
    -- 【核心修复】战破抗性必须用闭包，才能准确读出场上卡属性
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e1:SetTargetRange(1,0)
    e1:SetTarget(function(e,c) return c:IsAttribute(ATTRIBUTE_LIGHT) end) 
    e1:SetValue(1)
    e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN, 1)
    Duel.RegisterEffect(e1,tp)

    -- 战伤减半
    local e2=Effect.CreateEffect(e:GetHandler())
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e2:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
    e2:SetTargetRange(1,0)
    e2:SetValue(HALF_DAMAGE)
    e2:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN, 1)
    Duel.RegisterEffect(e2,tp)
end

-- ② 
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
    Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and not c:IsCode(id) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,nil) end
end
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and not c:IsCode(id) and c:IsAbleToGrave() end,tp,LOCATION_REMOVED,0,1,3,nil)
    if #g>0 then
        Duel.SendtoGrave(g,REASON_EFFECT)
        if Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsAbleToHand() end,tp,LOCATION_REMOVED,0,1,nil) 
            and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsAbleToHand() end,tp,LOCATION_REMOVED,0,1,1,nil)
            if #sg>0 then
                Duel.SendtoHand(sg,nil,REASON_EFFECT)
                Duel.ConfirmCards(1-tp,sg)
            end
        end
    end
end