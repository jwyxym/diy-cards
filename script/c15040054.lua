-- “Now you know my name”
-- ID: 15040054
-- 「千早爱音」字段：0xb12
local s,id=GetID()
function s.initial_effect(c)
    -- 卡的发动
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)  -- 卡名1回合只能发动1张
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- 特召对象：自己墓地·除外状态的「千早爱音」怪兽
function s.spfilter(c,e,tp)
    return c:IsSetCard(0xb12) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- 目标
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
    if Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) then
        Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,0,1-tp,LOCATION_MZONE)
    end
end

-- 操作
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    -- 宣言「我们是冠军！」
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local op = Duel.SelectOption(tp, aux.Stringid(id,1), aux.Stringid(id,2))
    if op == 1 then return end -- 如果选择了“取消/不宣言”，则不处理后续效果

    -- 从墓地·除外状态特召1只「千早爱音」怪兽
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end

    -- 检查自己场上光属性·暗属性合计是否达到6只
    local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
    local ct=0
    local tc=mg:GetFirst()
    while tc do
        if tc:IsAttribute(ATTRIBUTE_LIGHT) or tc:IsAttribute(ATTRIBUTE_DARK) then
            ct=ct+1
        end
        tc=mg:GetNext()
    end

    -- 若达到6只，对面场上全部表侧怪兽效果无效化直到回合结束
    if ct>=6 then
        local og=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
        local tc2=og:GetFirst()
        while tc2 do
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_DISABLE)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            tc2:RegisterEffect(e1)
            local e2=Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_DISABLE_EFFECT)
            e2:SetValue(RESET_TURN_SET)
            e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
            tc2:RegisterEffect(e2)
            tc2=og:GetNext()
        end
    end
end