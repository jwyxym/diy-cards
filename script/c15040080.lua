-- 重返伦敦 千早爱音
-- ID: 15040080
-- 暗属性 / 天使族 / 8星 / 同调怪兽 / 调整
-- 「千早爱音」字段：0xb12
-- 「无休止的噩梦」(15040030)
-- 「千早爱音的伦敦行」(15040006)
local s,id=GetID()
function s.initial_effect(c)
    -- 同调召唤限制：千早爱音调整 + 调整以外的怪兽1只以上
    c:EnableReviveLimit()
    aux.AddSynchroProcedure(c, function(tc) return tc:IsType(TYPE_TUNER) and tc:IsSetCard(0xb12) end, aux.NonTuner(nil), 1)

    -- 声明记述关系
    aux.AddCodeList(c, 15040030, 15040006)

    -- ①-1 这张卡同调召唤的场合才能发动
    local e1a=Effect.CreateEffect(c)
    e1a:SetDescription(aux.Stringid(id,0))
    e1a:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE)
    e1a:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1a:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1a:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e1a:SetCountLimit(1,id)
    e1a:SetCondition(s.con1)
    e1a:SetCost(s.cost1)
    e1a:SetTarget(s.tg1)
    e1a:SetOperation(s.op1)
    c:RegisterEffect(e1a)

    -- ①-2 有卡被除外的场合才能发动
    local e1b=Effect.CreateEffect(c)
    e1b:SetDescription(aux.Stringid(id,0))
    e1b:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE)
    e1b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e1b:SetCode(EVENT_REMOVE)
    e1b:SetRange(LOCATION_MZONE)
    e1b:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e1b:SetCountLimit(1,id)
    e1b:SetCost(s.cost1)
    e1b:SetTarget(s.tg1)
    e1b:SetOperation(s.op1)
    c:RegisterEffect(e1b)

    -- ② 自己主要阶段，从卡组选1只记述怪兽或1张伦敦行加入手卡或除外
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE+CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1000)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- ①-1 条件：同调召唤
function s.con1(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end

-- ① Cost：把自己墓地1只有「无休止的噩梦」记述的怪兽除外
function s.costfilter(c)
    return aux.IsCodeListed(c, 15040030) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end

-- ① 目标：场上1只怪兽
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
    if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end

-- ① 操作：攻击力0、效果无效、不会被战斗破坏
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
        -- 攻击力变成0
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK_FINAL)
        e1:SetValue(0)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
        
        -- 效果无效
        local e2=Effect.CreateEffect(e:GetHandler())
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_DISABLE)
        e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e2)
        local e3=Effect.CreateEffect(e:GetHandler())
        e3:SetType(EFFECT_TYPE_SINGLE)
        e3:SetCode(EFFECT_DISABLE_EFFECT)
        e3:SetValue(RESET_TURN_SET)
        e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e3)
        
        -- 不会被战斗破坏
        local e4=Effect.CreateEffect(e:GetHandler())
        e4:SetType(EFFECT_TYPE_SINGLE)
        e4:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
        e4:SetValue(1)
        e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e4)
    end
end

-- ② 目标过滤
function s.thfilter(c)
    return c:IsCode(15040006) or (c:IsType(TYPE_MONSTER) and aux.IsCodeListed(c, 15040030))
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
end

-- ② 操作
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    local tc=g:GetFirst()
    if not tc then return end
    
    local op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
    if op==0 then
        Duel.SendtoHand(tc,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,tc)
    else
        Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
    end
end