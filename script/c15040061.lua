-- 神使 壹诏
-- ID: 15040061
-- 暗属性 / 天使族 / 连接怪兽
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 连接召唤：包含天使族灵摆怪兽的怪兽2只
    aux.AddLinkProcedure(c, nil, 2, 2, s.lcheck)

    -- 对这张卡1回合只能有1次特殊召唤
    c:SetSPSummonOnce(id)

    -- ① 这张卡连接召唤的场合，丢弃1张手卡才能发动。选自己额外卡组（表侧）·墓地·除外状态1只天使族灵摆怪兽加入手卡。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.thcon)
    e1:SetCost(s.thcost)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    -- ② 这张卡所连接区的从额外卡组特殊召唤的超量·灵摆·连接怪兽不会成为对方效果的对象。
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(LOCATION_MZONE, 0)
    e2:SetTarget(s.tgtfilter)
    e2:SetValue(aux.tgoval)
    c:RegisterEffect(e2)
end

-- 连接素材检查：至少包含1只天使族灵摆怪兽
function s.lcheck(g)
    return g:IsExists(s.matfilter, 1, nil)
end
function s.matfilter(c)
    return c:IsRace(RACE_FAIRY) and c:IsType(TYPE_PENDULUM)
end

-- ① 条件：连接召唤
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

-- ① Cost：丢弃1张手卡
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
    Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end

-- ① 目标：额外卡组表侧·墓地·除外状态的天使族灵摆怪兽
function s.thfilter(c)
    return c:IsRace(RACE_FAIRY) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED)
end

-- ① 操作：加入手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    -- 在额外卡组选卡时，必须要求是表侧表示
    local g=Duel.GetMatchingGroup(function(c) 
        if c:IsLocation(LOCATION_EXTRA) then
            return c:IsFaceup() and s.thfilter(c)
        end
        return s.thfilter(c)
    end, tp, LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED, 0, nil)
    
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=g:Select(tp,1,1,nil)
        if #sg>0 then
            Duel.SendtoHand(sg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,sg)
        end
    end
end

-- ② 过滤：所连接区，从额外卡组特召的超量·灵摆·连接怪兽
function s.tgtfilter(e, c)
    local c_handler = e:GetHandler()
    -- 判断是否在连接区
    if not c_handler:GetLinkedGroup():IsContains(c) then return false end
    -- 判断是否从额外卡组特殊召唤
    if not c:IsSummonLocation(LOCATION_EXTRA) then return false end
    -- 判断类型
    return c:IsType(TYPE_XYZ) or c:IsType(TYPE_PENDULUM) or c:IsType(TYPE_LINK)
end

-- ② 抗性判断（仅限对方效果）
function s.tgval(e,re,rp)
    return rp~=e:GetHandlerPlayer()
end