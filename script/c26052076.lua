-- X-Tale Gaster
-- ID: 26052076
-- 字段：X-Tale 0x916
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    -- ① 除外区有 4 张以上「X-Tale」卡特召
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
    e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon1)
    e1:SetOperation(s.spop1)
    c:RegisterEffect(e1)

    -- ② 对方发动的本家效果无效
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_DISABLE)
    e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(0,1)
    e2:SetTarget(s.distg)
    c:RegisterEffect(e2)

    -- ③ 根据原本种类适用效果
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_DISABLE+CATEGORY_POSITION)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_CHAINING)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id+1000)
    e3:SetCondition(s.negcon)
    e3:SetTarget(s.negtg)
    e3:SetOperation(s.negop)
    c:RegisterEffect(e3)
end

-- 【修复】严格检查除外区的卡是否属于「X-Tale」
function s.spfilter1(c)
    return c:IsLocation(LOCATION_REMOVED) and (c:IsSetCard(0x916) or c:IsFusionSetCard(0x916))
end
function s.spcon1(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    -- 4张以上包含4张，完全符合规则
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.GetMatchingGroupCount(s.spfilter1,tp,LOCATION_REMOVED,0,nil)>=4
end
function s.spop1(e,tp,eg,ep,ev,re,r,rp,c)
end

function s.distg(e,c)
    local rc=c:GetHandler()
    return rc:IsSetCard(0x916) and (rc:IsType(TYPE_MONSTER) or rc:IsType(TYPE_SPELL) or rc:IsType(TYPE_TRAP))
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    return rp==1-tp and Duel.IsChainNegatable(ev)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    local tc=re:GetHandler()
    if not tc or not tc:IsRelateToEffect(re) then return end
    if Duel.NegateEffect(ev) then
        if re:IsActiveType(TYPE_MONSTER) then
            -- 怪兽变魔陷
            Duel.MoveToField(tc,tp,1-tp,LOCATION_SZONE,POS_FACEUP,true)
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD)
            tc:RegisterEffect(e1)
            local e2=Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_ADD_SETCODE)
            e2:SetValue(0x916)
            e2:SetReset(RESET_EVENT+RESETS_STANDARD)
            tc:RegisterEffect(e2)
        else
            -- 魔陷变怪兽（通常怪兽）
            tc:CancelToGrave()
            Duel.MoveToField(tc,tp,1-tp,LOCATION_MZONE,POS_FACEUP_DEFENSE,true)
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetValue(TYPE_MONSTER+TYPE_NORMAL)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD)
            tc:RegisterEffect(e1)
            local e2=Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_SET_ATTACK_FINAL)
            e2:SetValue(0)
            e2:SetReset(RESET_EVENT+RESETS_STANDARD)
            tc:RegisterEffect(e2)
            local e3=e2:Clone()
            e3:SetCode(EFFECT_SET_DEFENSE_FINAL)
            tc:RegisterEffect(e3)
            local e4=Effect.CreateEffect(e:GetHandler())
            e4:SetType(EFFECT_TYPE_SINGLE)
            e4:SetCode(EFFECT_ADD_SETCODE)
            e4:SetValue(0x916)
            e4:SetReset(RESET_EVENT+RESETS_STANDARD)
            tc:RegisterEffect(e4)
        end
    end
end