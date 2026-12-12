-- 重新开始的旋律 椎名立希
-- ID: 15040067
-- 有「迷路的乐队」(15040070) 卡名记述
-- 「高松灯」字段：0xb18
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040070)

    -- 限制：自己对这张卡1回合只能有1次特殊召唤
    c:SetSPSummonOnce(id)

    -- ① 这张卡特殊召唤的场合才能发动。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tgtg)
    e1:SetOperation(s.tgop)
    c:RegisterEffect(e1)

    -- ② 这张卡是当作永续陷阱卡使用的场合，自己·对方主要阶段才能发动。这张卡特殊召唤。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_SZONE)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e2:SetCountLimit(1,id+1000,EFFECT_COUNT_CODE_CHAIN) -- 同一连锁上最多1次
    e2:SetCondition(s.spcon)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)
end

-- ① 特召对象：墓地·除外状态的记述怪兽
function s.spfilter(c,e,tp)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) 
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- ① 贴场对象：卡组的记述怪兽
function s.setfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end

-- 判断「高松灯」是否存在（兼容前后场情况）
function s.lampfilter(c)
    return c:IsSetCard(0xb18) and c:IsFaceup() and (c:IsType(TYPE_MONSTER) or (c:GetOriginalType()&TYPE_MONSTER~=0))
end

-- ① 目标检查
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        -- 判断是否能特召
        local b1 = Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
        -- 判断是否能贴场（有条件且有空位）
        local b2 = Duel.IsExistingMatchingCard(s.lampfilter,tp,LOCATION_ONFIELD,0,1,nil)
            and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
            and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
        return b1 or b2
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end

-- ① 操作
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local b1 = Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
        and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
    local b2 = Duel.IsExistingMatchingCard(s.lampfilter,tp,LOCATION_ONFIELD,0,1,nil)
        and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
    
    if not (b1 or b2) then return end

    local use_set = false
    if b1 and b2 then
        -- 两种方式都可用，让玩家选择
        local op = Duel.SelectOption(tp, aux.Stringid(id,2), aux.Stringid(id,3))
        use_set = (op == 1)
    elseif b2 then
        use_set = true
    end

    if use_set then
        -- 从卡组贴当作永续陷阱
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
        local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
        local tc=g:GetFirst()
        if tc and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
            Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
            e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
            tc:RegisterEffect(e1)
        end
    else
        -- 从墓地/除外特召
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
        if #g>0 then
            Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
        end
    end
end

-- ② 条件：这张卡在魔陷区且是陷阱卡，且有格子可以特召
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsType(TYPE_TRAP) and c:IsFaceup() 
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.GetCurrentPhase()&(PHASE_MAIN1+PHASE_MAIN2)~=0
end

-- ② 目标
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

-- ② 操作：特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        -- 临时将类型恢复为怪兽类型，确保特召事件被引擎正确记录并触发①效果
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_CHANGE_TYPE)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetValue(TYPE_MONSTER|TYPE_EFFECT)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
        c:RegisterEffect(e1)

        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end