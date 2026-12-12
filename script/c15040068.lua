-- RiNG的流浪猫 要乐奈
-- ID: 15040068
-- 有「迷路的乐队」(15040070) 卡名记述
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040070)

    -- 限制：自己对这张卡1回合只能有1次特殊召唤
    c:SetSPSummonOnce(id)

    -- ① 这张卡特殊召唤的场合才能发动。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SUMMON+CATEGORY_DESTROY)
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

-- ① 召唤对象：手卡记述「迷路的乐队」或兽族怪兽
function s.sumfilter(c)
    return c:IsType(TYPE_MONSTER) and (c:IsRace(RACE_BEAST) or aux.IsCodeListed(c, 15040070))
        and c:IsSummonable(true, nil)
end

-- ① 场上条件判断：存在「迷路的乐队」或那个卡名记述的怪兽
function s.field_check(c)
    return c:IsFaceup() and (c:IsCode(15040070) or aux.IsCodeListed(c, 15040070))
end

-- ① 目标检查
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local can_sum = Duel.IsExistingMatchingCard(s.sumfilter, tp, LOCATION_HAND, 0, 1, nil)
        local can_des = Duel.IsExistingMatchingCard(s.field_check, tp, LOCATION_ONFIELD, 0, 1, nil)
                   and Duel.IsExistingMatchingCard(Card.IsDestructable, tp, LOCATION_ONFIELD, LOCATION_ONFIELD, 1, nil)
        return can_sum or can_des
    end
    Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,tp,LOCATION_HAND)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD)
end

-- ① 操作
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local can_sum = Duel.IsExistingMatchingCard(s.sumfilter, tp, LOCATION_HAND, 0, 1, nil)
    local can_des = Duel.IsExistingMatchingCard(s.field_check, tp, LOCATION_ONFIELD, 0, 1, nil)
               and Duel.IsExistingMatchingCard(Card.IsDestructable, tp, LOCATION_ONFIELD, LOCATION_ONFIELD, 1, nil)

    if not (can_sum or can_des) then return end

    local use_des = false
    if can_sum and can_des then
        local op = Duel.SelectOption(tp, aux.Stringid(id,2), aux.Stringid(id,3))
        use_des = (op == 1)
    elseif can_des then
        use_des = true
    end

    if use_des then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local dg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
        if #dg>0 then
            Duel.Destroy(dg, REASON_EFFECT)
        end
    elseif can_sum then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
        local sg=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil)
        if #sg>0 then
            Duel.Summon(tp,sg:GetFirst(),true,nil)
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