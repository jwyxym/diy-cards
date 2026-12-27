-- X-Tale Cross
-- ID: 26052064
-- 字段：X-Tale 0x916
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    
    -- 【修复】5星以上的「X-Tale」怪兽×2
    aux.AddFusionProcFunRep(c, s.fusfilter, 2, true)

    -- ① 攻击力上升除外数量×300
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e1:SetRange(LOCATION_MZONE)
    e1:SetValue(s.atkval)
    c:RegisterEffect(e1)

    -- ② 怪兽送墓改为除外
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_TO_GRAVE_REDIRECT)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
    e2:SetValue(LOCATION_REMOVED)
    c:RegisterEffect(e2)

    -- ③ 把对方卡当本家
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,0))
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_FREE_CHAIN)
    e3:SetRange(LOCATION_MZONE)
    e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e3:SetCountLimit(1,id)
    e3:SetTarget(s.tgtg)
    e3:SetOperation(s.tgop)
    c:RegisterEffect(e3)
end

-- 【修复】暴力识别：必须是5星以上，并且字段或卡号匹配
function s.fusfilter(c)
    if not c:IsType(TYPE_MONSTER) or not c:IsLevelAbove(5) then return false end
    if c:IsSetCard(0x916) or c:IsFusionSetCard(0x916) then return true end
    -- 硬编码 X-Tale 系列 5 星以上的怪兽（Undyne、Papyrus、Gaster）
    return c:IsCode(26052059, 26052072, 26052061, 26052062)
end

-- ① 攻击力计算
function s.atkval(e,c)
    return Duel.GetMatchingGroupCount(nil,c:GetControler(),LOCATION_REMOVED,LOCATION_REMOVED,nil)*300
end

-- ③ 对象更改卡名
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
    if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
    Duel.HintSelection(g)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetDescription(aux.Stringid(id,15))
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_ADD_SETCODE)
        e1:SetProperty(EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_SINGLE_RANGE)
        e1:SetRange(LOCATION_MZONE+LOCATION_SZONE)
        e1:SetValue(0x916)
        e1:SetReset(RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
    end
end