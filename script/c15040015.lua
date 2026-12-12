-- 重演的二月二日
-- ID: 15040015
-- 永续魔法卡
-- 「无休止的噩梦」(15040030)
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040030)

    -- ① 作为这张卡发动时的效果处理，可以从卡组·墓地把1只天使族以外的记述怪兽加入手卡。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH) -- 1回合只能发动1张
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    -- ② 自己场上的记述「无休止的噩梦」的天使族怪兽不会成为对方的效果对象。
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    e2:SetRange(LOCATION_SZONE)
    e2:SetTargetRange(LOCATION_MZONE, 0)
    e2:SetTarget(s.tgfilter)
    e2:SetValue(aux.tgoval) -- 只免疫对方的效果对象
    c:RegisterEffect(e2)

    -- ③ 修改：对方结束阶段发动。自己墓地·除外状态的记述怪兽回到卡组，这张卡回到手卡。
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F) -- 强制发动
    e3:SetCode(EVENT_PHASE+PHASE_END)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCondition(s.retcon)
    e3:SetOperation(s.retop)
    c:RegisterEffect(e3)
end

-- ① 检索对象：记述「无休止的噩梦」且非天使族的怪兽
function s.thfilter(c)
    return aux.IsCodeListed(c, 15040030) and c:IsType(TYPE_MONSTER) 
        and not c:IsRace(RACE_FAIRY) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) then return end
    -- 因为是“可以”，询问玩家是否检索
    if Duel.SelectYesNo(tp, aux.Stringid(id, 2)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
        if #g>0 then
            Duel.SendtoHand(g,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g)
        end
    end
end

-- ② 对象抗性过滤：自己场上的记述「无休止的噩梦」的天使族怪兽
function s.tgfilter(e,c)
    return c:IsFaceup() and c:IsRace(RACE_FAIRY) and aux.IsCodeListed(c, 15040030)
end

-- ③ 条件：对方的结束阶段
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()~=tp
end

-- ③ 待洗回卡组的怪兽过滤
function s.tdfilter(c)
    return aux.IsCodeListed(c, 15040030) and c:IsType(TYPE_MONSTER)
end

-- ③ 操作：洗回卡组，然后自身回到手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    
    -- 处理墓地·除外的记述怪兽回到卡组
    local g=Duel.GetMatchingGroup(s.tdfilter, tp, LOCATION_GRAVE+LOCATION_REMOVED, 0, nil)
    if #g>0 then
        Duel.SendtoDeck(g, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
    
    -- 处理这张卡回到手卡
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end