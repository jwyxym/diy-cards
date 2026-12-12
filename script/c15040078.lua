-- 轮回的“噩梦” 千早爱音
-- ID: 15040078
-- 千早爱音字段：0xb12
-- 「无休止的噩梦」(15040030) 卡名记述
local s,id=GetID()
function s.initial_effect(c)
    -- 声明「无休止的噩梦」的记述关系
    aux.AddCodeList(c, 15040030)

    -- ① 自己场上·墓地·除外状态没有光属性怪兽的场合，这张卡可以从手卡特殊召唤。
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetRange(LOCATION_HAND)
    -- 限制：这张卡以①方法的特殊召唤1回合只能有1次
    e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
    e1:SetCondition(s.spcon)
    c:RegisterEffect(e1)

    -- ② 这张卡召唤·特殊召唤的场合，展示手卡·卡组1张「无休止的噩梦」才能发动，检索记述的魔陷。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1000) -- 1回合1次
    e2:SetCost(s.thcost)
    e2:SetTarget(s.thtg)
    e2:SetOperation(s.thop)
    c:RegisterEffect(e2)
    local e3=e2:Clone()
    e3:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e3)
end

-- ① 特召条件：场上·墓地·除外区没有光属性怪兽，且有格子
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    -- 检查场上、墓地、除外区是否存在光属性怪兽
    local g=Duel.GetMatchingGroup(aux.FilterBoolFunction(Card.IsAttribute, ATTRIBUTE_LIGHT), tp, LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED, 0, nil)
    return g:GetCount()==0 and Duel.GetLocationCount(tp, LOCATION_MZONE)>0
end

-- ② Cost：展示手卡或卡组的「无休止的噩梦」
function s.cfilter(c)
    return c:IsCode(15040030)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
    Duel.ConfirmCards(1-tp,g)
    -- 如果是从手卡展示的，展示后需要洗切手卡
    if g:GetFirst():IsLocation(LOCATION_HAND) then
        Duel.ShuffleHand(tp)
    end
end

-- ② 检索对象：记述「无休止的噩梦」的魔法·陷阱卡
function s.thfilter(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP) and (c:IsCode(15040030) or aux.IsCodeListed(c, 15040030)) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

-- ② 操作：加入手卡，并适用额外特召自肃
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end

    -- 增加自肃：这个回合，自己不是「千早爱音」怪兽或光·暗属性怪兽不能从额外卡组特殊召唤
    local e1=Effect.CreateEffect(e:GetHandler())
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetTargetRange(1,0)
    e1:SetTarget(s.splimit)
    e1:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e1,tp)
end

-- ② 额外卡组特召自肃条件
function s.splimit(e,c)
    if c:IsLocation(LOCATION_EXTRA) then
        -- 如果不是「千早爱音」字段，且不是光属性，且不是暗属性，则禁止
        return not (c:IsSetCard(0xb12) or c:IsAttribute(ATTRIBUTE_LIGHT) or c:IsAttribute(ATTRIBUTE_DARK))
    end
    return false
end