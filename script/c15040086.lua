-- 羽丘的日月星
-- ID: 15040086
-- Link 3 / 光属性 / 幻想魔族 / ATK 2300
-- 「千早爱音」字段：0xb12
-- 「丰川祥子」字段：0xb10
-- 「高松灯」字段：0xb18
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 连接召唤：种族不同的光属性怪兽2只以上
    aux.AddLinkProcedure(c, nil, 2, 99, s.lcheck)

    -- ① 自己·对方回合，把自己场上1张表侧表示的魔法·陷阱卡送去墓地才能发动。选对方场上·墓地1张怪兽回到手卡。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_QUICK_O)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetRange(LOCATION_MZONE)
    e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
    e1:SetCountLimit(1,id) -- 与②共享1回合1次
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 自己·对方结束阶段，以自己墓地1张「千早爱音」卡、「丰川祥子」卡或「高松灯」卡为对象才能发动。那张卡回到手卡。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_PHASE+PHASE_END)
    e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCountLimit(1,id) -- 与①共享1回合1次
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- 连接素材检查：全部为光属性且种族各不相同，至少2只
function s.lcheck(g)
    if g:GetCount()<2 then return false end
    local races={}
    local tc=g:GetFirst()
    while tc do
        if not tc:IsAttribute(ATTRIBUTE_LIGHT) then return false end
        local r=tc:GetRace()
        if races[r] then return false end
        races[r]=true
        tc=g:GetNext()
    end
    return true
end

-- ① Cost：把自己场上1张表侧表示的魔法·陷阱卡送去墓地
function s.costfilter(c)
    return c:IsFaceup() and c:IsLocation(LOCATION_SZONE)
        and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_SZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_SZONE,0,1,1,nil)
    Duel.SendtoGrave(g,REASON_COST)
end

-- ① 目标过滤：对方场上·墓地1只怪兽
function s.rmfilter(c)
    return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,1-tp,LOCATION_MZONE+LOCATION_GRAVE)
end

-- ① 操作：选对方场上·墓地1张怪兽回到手卡
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
    end
end

-- ② 目标过滤：自己墓地的「千早爱音」/「丰川祥子」/「高松灯」卡
function s.retfilter(c)
    return (c:IsSetCard(0xb12) or c:IsSetCard(0xb10) or c:IsSetCard(0xb18))
        and c:IsAbleToHand()
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.retfilter(chkc) end
    if chk==0 then return Duel.IsExistingTarget(s.retfilter,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectTarget(tp,s.retfilter,tp,LOCATION_GRAVE,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end

-- ② 操作：回到手卡
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.SendtoHand(tc,nil,REASON_EFFECT)
    end
end