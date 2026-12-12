-- 乐队的主心骨！ 千早爱音
-- ID: 15040064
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
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetRange(LOCATION_MZONE)  -- 确保特召后正常判定
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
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

-- 检查场上·墓地·除外状态是否存在5种以上不同种族的记述怪兽
function s.races_count(tp)
    local g=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
    local races={}
    local count=0
    local tc=g:GetFirst()
    while tc do
        local r=tc:GetRace()
        if r>0 and not races[r] then
            races[r]=true
            count=count+1
        end
        tc=g:GetNext()
    end
    return count>=5
end
function s.chkfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER)
end

-- ① 检索对象：「迷路的乐队」记述的魔法·陷阱卡
function s.thfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end

-- ① 目标检查
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local can_draw = s.races_count(tp)
        local can_th = Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
        return can_th or can_draw
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

-- ① 操作
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local can_draw = s.races_count(tp)
    local can_th = Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    
    if can_draw and can_th then
        -- 两种方式都可用，让玩家选择
        local op = Duel.SelectOption(tp, aux.Stringid(id, 2), aux.Stringid(id, 3))
        if op==1 then
            Duel.Draw(tp,1,REASON_EFFECT)
            return
        end
    elseif can_draw then
        Duel.Draw(tp,1,REASON_EFFECT)
        return
    end
    
    -- 检索卡片
    if can_th then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
        if #g>0 then
            Duel.SendtoHand(g,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g)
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