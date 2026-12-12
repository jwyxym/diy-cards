-- 想要守护的心跳 椎名立希
-- ID: 15040075
-- Link 2 / 光属性 / 战士族
-- 有「迷路的乐队」(15040070) 卡名记述
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040070)

    -- 连接召唤：包含有「迷路的乐队」记述怪兽的怪兽2只
    aux.AddLinkProcedure(c, nil, 2, 2, s.lcheck)

    -- 限制：自己对这张卡1回合只能有1次连接召唤
    local e0=Effect.CreateEffect(c)
    e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    e0:SetCode(EVENT_SPSUMMON_SUCCESS)
    e0:SetCondition(s.regcon)
    e0:SetOperation(s.regop)
    c:RegisterEffect(e0)

    -- ① 这张卡连接召唤的场合，以自己墓地最多2只记述怪兽为对象，当作永续陷阱表侧放置。那之后，可以丢1手卡破坏对应数量对方魔陷。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ② 对方回合，魔陷区卡在怪兽区特召的场合，用包含这张卡的怪兽进行连接召唤
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,2))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1000)
    e2:SetCondition(s.con2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- 连接召唤限制注册
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1,0)
    e1:SetReset(RESET_PHASE+PHASE_END)
    e1:SetTarget(s.splimit)
    Duel.RegisterEffect(e1,tp)
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
    return c:IsCode(id) and bit.band(sumtype,SUMMON_TYPE_LINK)==SUMMON_TYPE_LINK
end

-- 连接素材检查：至少包含1只「迷路的乐队」记述怪兽
function s.lcheck(g)
    return g:IsExists(aux.IsCodeListed, 1, nil, 15040070)
end

-- ① 条件：连接召唤
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

-- ① 目标过滤：墓地记述怪兽
function s.tgfilter(c,e,tp)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) 
        and not c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tgfilter(chkc,e,tp) end
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_GRAVE,0,1,2,nil,e,tp)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,0,1-tp,LOCATION_ONFIELD) -- 提示可能破坏
end

-- ① 操作：放置并处理后续破坏
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c = e:GetHandler()
    local g = Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
    local placed_count = 0
    
    -- 依次放置到魔陷区
    local tc = g:GetFirst()
    while tc do
        if Duel.GetLocationCount(tp,LOCATION_SZONE) > 0 then
            Duel.MoveToField(tc, tp, tp, LOCATION_SZONE, POS_FACEUP, true)
            local e1=Effect.CreateEffect(c)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
            e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
            tc:RegisterEffect(e1)
            placed_count = placed_count + 1
        end
        tc = g:GetNext()
    end

    -- 如果成功放置了卡，询问是否丢弃手卡破坏对方魔陷
    if placed_count > 0 then
        if Duel.IsExistingMatchingCard(Card.IsDiscardable, tp, LOCATION_HAND, 0, 1, nil)
            and Duel.SelectYesNo(tp, aux.Stringid(id,1)) then
            Duel.BreakEffect()
            Duel.DiscardHand(tp, Card.IsDiscardable, 1, 1, REASON_EFFECT+REASON_DISCARD)
            
            local dg = Duel.GetMatchingGroup(Card.IsType, tp, 0, LOCATION_ONFIELD, nil, TYPE_SPELL+TYPE_TRAP)
            if #dg > 0 then
                local destroy_count = math.min(placed_count, #dg)
                Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_DESTROY)
                local sg = dg:Select(tp, destroy_count, destroy_count, nil)
                if #sg > 0 then
                    Duel.Destroy(sg, REASON_EFFECT)
                end
            end
        end
    end
end

-- ② 条件检查：对方回合，魔陷区卡在怪兽区特召
function s.chkfilter(c,tp)
    return c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()~=tp and eg:IsExists(s.chkfilter,1,nil,tp)
end

-- ② 目标：检查是否有包含这张卡的 Link 怪兽可召唤
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local c=e:GetHandler()
        if not c:IsRelateToEffect(e) or not c:IsFaceup() then return false end
        return Duel.IsExistingMatchingCard(function(sc) 
            return sc:IsType(TYPE_LINK) and aux.IsCodeListed(sc, 15040070) and sc:IsLinkSummonable(nil)
        end, tp, LOCATION_EXTRA, 0, 1, nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

-- ② 操作：执行连接召唤
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,function(sc) 
        return sc:IsType(TYPE_LINK) and aux.IsCodeListed(sc, 15040070) and sc:IsLinkSummonable(nil)
    end, tp, LOCATION_EXTRA, 0, 1, 1, nil)
    local sc=g:GetFirst()
    if sc then
        Duel.LinkSummon(tp,sc,nil)
    end
end