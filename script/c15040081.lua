-- 星月交织的和声
-- ID: 15040081
-- 速攻魔法
-- 「高松灯」字段：0xb18
-- 「三角初华」字段：0xb19
local s,id=GetID()
function s.initial_effect(c)
    -- ① 丢弃1张手卡，从卡组特召「高松灯」或「三角初华」怪兽，并附加光暗自肃
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_HANDES)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id) -- 与②共享1回合1次
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 自己主要阶段，除外墓地的这张卡，以场上1只对象怪兽为对象，使其本回合可攻击2次
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCountLimit(1,id) -- 与①共享1回合1次
    e2:SetCondition(s.con2)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- ① Cost：丢弃1张手卡
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
    Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end

-- ① 特召对象：卡组的「高松灯」或「三角初华」怪兽
function s.thfilter(c,e,tp)
    return c:IsType(TYPE_MONSTER) and (c:IsSetCard(0xb18) or c:IsSetCard(0xb19))
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- ① 目标检查
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end

-- ① 操作：特召，并施加光·暗属性自肃
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    -- 自肃：本回合，自己不是光·暗属性怪兽不能特殊召唤（额外卡组特召不受限）
    local e_limit=Effect.CreateEffect(e:GetHandler())
    e_limit:SetType(EFFECT_TYPE_FIELD)
    e_limit:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e_limit:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e_limit:SetTargetRange(1,0)
    e_limit:SetTarget(s.splimit)
    e_limit:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e_limit,tp)

    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- ① 自肃过滤：非光·暗属性不能特殊召唤，但额外卡组不受影响
function s.splimit(e,c)
    if c:IsLocation(LOCATION_EXTRA) then return false end
    return not (c:IsAttribute(ATTRIBUTE_LIGHT) or c:IsAttribute(ATTRIBUTE_DARK))
end

-- ② 条件：自己主要阶段
function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetCurrentPhase()&(PHASE_MAIN1+PHASE_MAIN2)~=0
end

-- ② Cost：除外墓地的这张卡
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToRemoveAsCost() end
    Duel.Remove(c,POS_FACEUP,REASON_COST)
end

-- ② 目标过滤：自己场上的「高松灯」或「三角初华」怪兽
function s.tgfilter(c)
    return c:IsFaceup() and c:IsType(TYPE_MONSTER) 
        and (c:IsSetCard(0xb18) or c:IsSetCard(0xb19))
end

-- ② 目标
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tgfilter(chkc) end
    if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end

-- ② 操作：赋予本回合2次攻击能力
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_EXTRA_ATTACK)
        e1:SetValue(1) -- 额外攻击1次，合计2次
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
    end
end