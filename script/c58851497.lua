local s,id=GetID()

function s.initial_effect(c)
    -- 装备规则：可装备任意怪兽
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_SINGLE)
    e0:SetCode(EFFECT_EQUIP_LIMIT)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetValue(1)
    c:RegisterEffect(e0)

    -- ①：这个卡名的卡1回合只能发动1张。以自己墓地·除外状态1只仪式怪兽为对象才能发动。那只怪兽特殊召唤，把这张卡装备。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)
end

function s.spfilter(c,e,tp)
    return c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED)
            and chkc:IsControler(tp) and s.spfilter(chkc,e,tp)
    end
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
            if c:IsRelateToEffect(e) and Duel.Equip(tp,c,tc) then
                s.addeq(tc,c)
            end
        end
    end
end

-- ②：赋予装备怪兽效果（去掉RESET_EQUIP，兼容老引擎）
function s.addeq(tc,ec)
    -- 防止重复赋予：用effect的label检查
    if tc:GetFlagEffect(id)>0 then return end
    -- 先创建并注册成功，再挂flag，避免中途报错卡死
    local e2=Effect.CreateEffect(ec)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SSET)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START+TIMING_BATTLE_END+TIMING_END_PHASE)
    e2:SetLabelObject(ec)
    e2:SetCondition(s.con2)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    e2:SetReset(RESET_EVENT+RESETS_STANDARD)
    tc:RegisterEffect(e2)
    tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
    local tc=e:GetHandler()
    local ec=e:GetLabelObject()
    return ec and ec:IsFaceup() and ec:GetEquipTarget()==tc
end

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    local ec=e:GetLabelObject()
    if chk==0 then
        return ec and ec:IsFaceup() and ec:IsAbleToGraveAsCost()
    end
    Duel.SendtoGrave(ec,REASON_COST)
end

function s.setfilter(c)
    return (c:IsType(TYPE_QUICKPLAY) or c:IsType(TYPE_TRAP))
        and c:IsSSetable() and aux.IsCodeListed(c,id)
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
            and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        local sc=g:GetFirst()
        if Duel.SSet(tp,sc)>0 then
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            if sc:IsType(TYPE_QUICKPLAY) then
                e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
            else
                e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
            end
            e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD)
            sc:RegisterEffect(e1)
        end
    end
end