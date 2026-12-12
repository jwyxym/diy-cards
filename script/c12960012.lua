-- ENIS·玛特罗娜
-- ID: 12960012
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    
    -- 手写特召手续，完美支持手卡和场上解放
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCondition(s.spcon)
    e0:SetTarget(s.sptg)
    e0:SetOperation(s.spop)
    c:RegisterEffect(e0)
    
    -- 严格限制：不能被死苏等其他卡效拉出（只能使用自身手续）
    local e00=Effect.CreateEffect(c)
    e00:SetType(EFFECT_TYPE_SINGLE)
    e00:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e00:SetCode(EFFECT_SPSUMMON_CONDITION)
    e00:SetValue(s.fuslimit) 
    c:RegisterEffect(e00)

    -- ① 展示手卡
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

function s.fuslimit(e,se,sp,st)
    return se and se:GetHandler()==e:GetHandler()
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
        Duel.Release(g,REASON_COST+REASON_MATERIAL)
        g:DeleteGroup()
    end
end

function s.tgtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>=2 end
end

-- 【修复】使用底层的 while 循环提取卡牌种类，并完全手写抗性过滤器
function s.tgop1(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_HAND,0,2,2,nil)
    if #g==2 then
        Duel.ConfirmCards(1-tp,g)
        
        local has_m = false
        local has_s = false
        local has_t = false
        
        local tc = g:GetFirst()
        while tc do
            if tc:IsType(TYPE_MONSTER) then has_m = true end
            if tc:IsType(TYPE_SPELL) then has_s = true end
            if tc:IsType(TYPE_TRAP) then has_t = true end
            tc = g:GetNext()
        end
        
        -- ●怪兽卡：不会被战斗·效果破坏（直到下个自己回合结束）
        if has_m then
            local ee1=Effect.CreateEffect(e:GetHandler())
            ee1:SetType(EFFECT_TYPE_FIELD)
            ee1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            ee1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
            ee1:SetTargetRange(1,0)
            ee1:SetTarget(function(e,c) return c:IsType(TYPE_MONSTER) end)
            ee1:SetValue(1)
            ee1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN, 1)
            Duel.RegisterEffect(ee1,tp)
            
            local ee2=Effect.CreateEffect(e:GetHandler())
            ee2:SetType(EFFECT_TYPE_FIELD)
            ee2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            ee2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
            ee2:SetTargetRange(1,0)
            ee2:SetTarget(function(e,c) return c:IsType(TYPE_MONSTER) end)
            ee2:SetValue(function(e,te) return te:GetOwnerPlayer() ~= e:GetHandlerPlayer() end)
            ee2:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN, 1)
            Duel.RegisterEffect(ee2,tp)
        end
        
        -- ●魔法卡：自己场上表侧魔陷不会被对方效果破坏（直到下个自己回合结束）
        if has_s then
            local ee=Effect.CreateEffect(e:GetHandler())
            ee:SetType(EFFECT_TYPE_FIELD)
            ee:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            ee:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
            ee:SetTargetRange(LOCATION_SZONE,0)
            ee:SetTarget(function(e,c) return c:IsFaceup() end)
            ee:SetValue(function(e,te) return te:GetOwnerPlayer() ~= e:GetHandlerPlayer() end)
            ee:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN, 1)
            Duel.RegisterEffect(ee,tp)
        end
        
        -- ●陷阱卡：受到的战斗伤害变成一半（直到下个自己回合结束）
        if has_t then
            local ee=Effect.CreateEffect(e:GetHandler())
            ee:SetType(EFFECT_TYPE_FIELD)
            ee:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            ee:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
            ee:SetTargetRange(1,0)
            ee:SetValue(HALF_DAMAGE)
            ee:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN, 1)
            Duel.RegisterEffect(ee,tp)
        end
    end
end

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