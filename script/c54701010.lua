-- 战吼斗士·格托尔 54701010
local s,id,o=GetID()
function s.initial_effect(c)
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_SINGLE)
    e0:SetCode(EFFECT_ADD_SETCODE)
    e0:SetValue(0x15f)
    c:RegisterEffect(e0)

    -- ① 手卡特殊召唤
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon)
    c:RegisterEffect(e1)

    -- ② 伤害计算时：盖放战吼魔陷 + 加攻
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SSET+CATEGORY_ATKCHANGE)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.dmcon)
    e2:SetTarget(s.dmtg)
    e2:SetOperation(s.dmop)
    c:RegisterEffect(e2)

    -- ③-1 对方攻击表示怪兽降攻
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetRange(LOCATION_MZONE)
    e3:SetTargetRange(0,LOCATION_MZONE)
    e3:SetTarget(s.atktgfilter)
    e3:SetValue(s.atkval)
    c:RegisterEffect(e3)

    -- ③-2 战吼怪兽穿防
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetCode(EFFECT_PIERCE)
    e4:SetRange(LOCATION_MZONE)
    e4:SetTargetRange(LOCATION_MZONE,0)
    e4:SetTarget(s.piercefilter)
    e4:SetValue(1)
    c:RegisterEffect(e4)
end

-- ①
function s.spfilter(c)
    return not c:IsRace(RACE_WARRIOR)
end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
    return #g==0 or g:FilterCount(s.spfilter,nil)==0
end

-- ②
function s.dmcon(e,tp,eg,ep,ev,re,r,rp)
    local a,d=Duel.GetBattleMonster(tp)
    return a and d and a:IsAttribute(ATTRIBUTE_EARTH) and a:IsRace(RACE_WARRIOR)
end
function s.dmfilter(c)
    return c:IsSetCard(0x15f) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.atkfilter(c)
    return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.dmtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.dmfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end
function s.dmop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local g=Duel.SelectMatchingCard(tp,s.dmfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        if Duel.SSet(tp,tc)>0 then
            -- 盖放的速攻魔法·陷阱当回合也能发动
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
            e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            tc:RegisterEffect(e1)
            if tc:IsType(TYPE_QUICKPLAY) then
                local e1b=Effect.CreateEffect(e:GetHandler())
                e1b:SetType(EFFECT_TYPE_SINGLE)
                e1b:SetCode(EFFECT_QP_ACT_IN_SET_TURN or EFFECT_TRAP_ACT_IN_SET_TURN)
                e1b:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
                e1b:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
                tc:RegisterEffect(e1b)
            end
            -- 加攻
            local mg=Duel.GetMatchingGroup(s.atkfilter,tp,LOCATION_MZONE,0,nil)
            for tc2 in aux.Next(mg) do
                local e2=Effect.CreateEffect(e:GetHandler())
                e2:SetType(EFFECT_TYPE_SINGLE)
                e2:SetCode(EFFECT_UPDATE_ATTACK)
                e2:SetValue(200)
                e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
                tc2:RegisterEffect(e2)
            end
        end
    end
end

-- ③-1
function s.atktgfilter(e,c)
    return c:IsAttackPos()
end
function s.atkval(e,c)
    local tp=e:GetHandlerPlayer()
    local count=Duel.GetMatchingGroupCount(function(tc)
        return tc:IsFaceup() and tc:IsSetCard(0x15f)
    end,tp,LOCATION_ONFIELD,0,nil)
    return -count*200
end

-- ③-2
function s.piercefilter(e,c)
    return c:IsFaceup() and c:IsSetCard(0x15f)
end