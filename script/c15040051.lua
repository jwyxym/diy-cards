-- 千面的“墨缇丝”
-- ID: 15040051
-- 连接怪兽
-- 「若叶睦」字段：0xb11
-- 「心之雨」(15040045)
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 连接召唤：包含「若叶睦」怪兽的效果怪兽2只
    aux.AddLinkProcedure(c, nil, 2, 2, s.lcheck)

    -- ① 连接召唤成功时，从卡组把1张「心之雨」表侧表示放置。那之后，若墓地·除外有「若叶睦」怪兽，可以抽1张。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    -- 移除了不存在的 CATEGORY_TOFIELD，仅保留抽卡标记
    e1:SetCategory(CATEGORY_DRAW) 
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.tfcon)
    e1:SetTarget(s.tftg)
    e1:SetOperation(s.tfop)
    c:RegisterEffect(e1)

    -- ② 这张卡被除外的场合，以自己墓地·除外1只连接怪兽以外的「若叶睦」怪兽为对象，这张卡回到额外卡组，对象怪兽特殊召唤。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_REMOVE)
    e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e2:SetRange(LOCATION_REMOVED)
    e2:SetCountLimit(1,id+1000)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)
end

-- 连接素材检查：至少1只「若叶睦」怪兽，且合计2只效果怪兽
function s.lcheck(g)
    return g:IsExists(Card.IsSetCard,1,nil,0xb11) 
        and g:FilterCount(Card.IsType,nil,TYPE_EFFECT)==2
end

-- ① 条件：连接召唤
function s.tfcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

-- ① 放置对象：「心之雨」(15040045)
function s.setfilter(c)
    return c:IsCode(15040045) and not c:IsForbidden()
end
function s.tftg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end

-- ① 操作：放置「心之雨」，之后可选抽1张
function s.tfop(e,tp,eg,ep,ev,re,r,rp)
    -- 从卡组选1张「心之雨」表侧表示放置
    if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
        local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
        if #g>0 then
            Duel.MoveToField(g:GetFirst(),tp,tp,LOCATION_SZONE,POS_FACEUP,true)
        end
    end

    -- 之后检查墓地·除外是否存在「若叶睦」怪兽，若有则可选抽1张
    local yu_filter=function(c) return c:IsSetCard(0xb11) and c:IsType(TYPE_MONSTER) end
    if Duel.IsExistingMatchingCard(yu_filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) then
        if Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            Duel.BreakEffect()
            Duel.Draw(tp,1,REASON_EFFECT)
        end
    end
end

-- ② 对象过滤：墓地·除外1只连接怪兽以外的「若叶睦」怪兽
function s.spfilter(c,e,tp)
    return c:IsSetCard(0xb11) and c:IsType(TYPE_MONSTER) 
        and not c:IsType(TYPE_LINK)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end

-- ② 操作：这张卡回到额外卡组，对象怪兽特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if c:IsRelateToEffect(e) then
        Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
    end
    if tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
    end
end