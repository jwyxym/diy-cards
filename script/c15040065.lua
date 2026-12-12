-- 像姐姐一样的存在 长崎爽世
-- ID: 15040065
-- 有「迷路的乐队」(15040070) 卡名记述
-- 「千早爱音」字段：0xb12
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040070)

    -- 限制：自己对这张卡1回合只能有1次特殊召唤
    c:SetSPSummonOnce(id)

    -- ① 这张卡特殊召唤的场合才能发动。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    -- 修复：移除了不存在的 CATEGORY_TOFIELD
    e1:SetCategory(CATEGORY_DRAW)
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

-- ① 放置对象：「千早爱音」怪兽 (0xb12)
function s.setfilter(c)
    return c:IsSetCard(0xb12) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end

-- ① 场上条件判断：存在「千早爱音」怪兽卡或「迷路的乐队」记述怪兽卡
function s.field_check(c)
    local is_monster = c:IsType(TYPE_MONSTER) or (c:GetOriginalType()&TYPE_MONSTER~=0)
    return is_monster and (c:IsSetCard(0xb12) or aux.IsCodeListed(c, 15040070))
end

-- ① 目标检查
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local can_set = Duel.GetLocationCount(tp, LOCATION_SZONE)>0 
            and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
        local can_draw = Duel.IsExistingMatchingCard(s.field_check,tp,LOCATION_ONFIELD,0,1,nil)
        return can_set or can_draw
    end
    if Duel.GetLocationCount(tp, LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) then
        Duel.SetOperationInfo(0,CATEGORY_TOFIELD,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
    end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

-- ① 操作
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local can_set = Duel.GetLocationCount(tp, LOCATION_SZONE)>0 
        and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
    local can_draw = Duel.IsExistingMatchingCard(s.field_check,tp,LOCATION_ONFIELD,0,1,nil)

    local use_draw = false
    if can_set and can_draw then
        local op = Duel.SelectOption(tp, aux.Stringid(id,2), aux.Stringid(id,3))
        use_draw = (op == 1)
    elseif can_draw then
        use_draw = true
    end

    if use_draw then
        Duel.Draw(tp,1,REASON_EFFECT)
    elseif can_set then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
        local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
        local tc=g:GetFirst()
        if tc then
            Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
            -- 变为永续陷阱
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
            e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
            tc:RegisterEffect(e1)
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