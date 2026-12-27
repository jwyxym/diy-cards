-- X-Tale Gaster
-- ID: 26052074 (异画)
-- 字段：X-Tale 0x916
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    -- ① 除外区有 4 张以上「X-Tale」卡特召（入连锁起动效果）
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon1)
    e1:SetTarget(s.sptg1)
    e1:SetOperation(s.spop1)
    c:RegisterEffect(e1)

    -- ② 对方发动的「X-Tale」卡的效果无效
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_DISABLE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(0,LOCATION_ONFIELD)
    e2:SetTarget(s.distg)
    c:RegisterEffect(e2)
    local e2b=Effect.CreateEffect(c)
    e2b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e2b:SetCode(EVENT_CHAIN_SOLVING)
    e2b:SetRange(LOCATION_MZONE)
    e2b:SetOperation(s.disop)
    c:RegisterEffect(e2b)

    -- ③ 根据原本种类改变卡的性质（不直接无效，只变卡）
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_POSITION)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_CHAINING)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1,id)
    e3:SetCondition(s.negcon)
    e3:SetTarget(s.negtg)
    e3:SetOperation(s.negop)
    c:RegisterEffect(e3)
end

function s.spfilter1(c)
    return c:IsLocation(LOCATION_REMOVED) and (c:IsSetCard(0x916) or c:IsFusionSetCard(0x916))
end
function s.spcon1(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetMatchingGroupCount(s.spfilter1,tp,LOCATION_REMOVED,0,nil)>=4
end
function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop1(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end

function s.distg(e,c)
    return c:IsSetCard(0x916) or c:IsFusionSetCard(0x916)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
    local p=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_PLAYER)
    if p~=1-tp then return end
    local rc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CARD)
    if not rc then rc=re:GetHandler() end
    if not rc or not (rc:IsSetCard(0x916) or rc:IsFusionSetCard(0x916)) then return end
    Duel.NegateEffect(ev)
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
    
    if re:IsActiveType(TYPE_MONSTER) then
        -- 怪兽变魔陷（永续魔法）
        Duel.MoveToField(tc,tp,1-tp,LOCATION_SZONE,POS_FACEUP,true)
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_CHANGE_TYPE)
        e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e1)
        local e2=Effect.CreateEffect(e:GetHandler())
        e2:SetDescription(aux.Stringid(id,15))
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_ADD_SETCODE)
        e2:SetValue(0x916)
        e2:SetProperty(EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_SINGLE_RANGE)
        e2:SetRange(LOCATION_MZONE+LOCATION_SZONE)
        e2:SetReset(RESET_PHASE+PHASE_END)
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
        e4:SetDescription(aux.Stringid(id,15))
        e4:SetType(EFFECT_TYPE_SINGLE)
        e4:SetCode(EFFECT_ADD_SETCODE)
        e4:SetValue(0x916)
        e4:SetProperty(EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_SINGLE_RANGE)
        e4:SetRange(LOCATION_MZONE+LOCATION_SZONE)
        e4:SetReset(RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e4)
    end
end