-- 幽闻诡录 黑眼小孩
-- ID: 26052081
-- 字段：幽闻诡录 0x917
local s,id=GetID()
function s.initial_effect(c)
    -- ①：展示手卡，自身和卡组/手卡1只本家当永续魔法放置，丢1手卡
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOGRAVE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tgtg1)
    e1:SetOperation(s.tgop1)
    c:RegisterEffect(e1)

    -- ②：把当作永续魔法卡使用的这张卡送墓，从卡组·额外卡组本家送墓
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOGRAVE)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1,id+1000)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tgtg2)
    e2:SetOperation(s.tgop2)
    c:RegisterEffect(e2)
end

function s.splimit(e,c) return not c:IsRace(RACE_ILLUSION) end
function s.reglimit(tp,ec)
    local e1=Effect.CreateEffect(ec)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetTargetRange(1,0)
    e1:SetTarget(s.splimit)
    e1:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e1,tp)
    local e2=e1:Clone()
    e2:SetCode(EFFECT_CANNOT_SUMMON)
    Duel.RegisterEffect(e2,tp)
end

-- ① Cost：展示自身，且手卡必须有至少1张可丢弃的卡
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToHand() and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,c) end
    Duel.ConfirmCards(1-tp,c)
end

-- ① 目标过滤
function s.plfilter1(c) 
    return c:IsSetCard(0x917) and c:IsType(TYPE_MONSTER) and not c:IsCode(id) 
end
function s.tgtg1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    -- 需要场上有至少2个魔陷区空位（一个贴自己，一个贴检索的怪兽）
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>=2
        and Duel.IsExistingMatchingCard(s.plfilter1,tp,LOCATION_HAND+LOCATION_DECK,0,1,c) end
end

-- ① 处理：放置自己 -> 放置检索卡 -> 丢1手卡
function s.tgop1(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<2 then return end
    
    -- 放置自己
    if Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
        local e1=Effect.CreateEffect(c)
        e1:SetCode(EFFECT_CHANGE_TYPE)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
        e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
        c:RegisterEffect(e1)
        
        -- 从手卡/卡组选并放置另一只
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
        local g=Duel.SelectMatchingCard(tp,s.plfilter1,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,c)
        local tc=g:GetFirst()
        if tc and Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
            local e2=Effect.CreateEffect(c)
            e2:SetCode(EFFECT_CHANGE_TYPE)
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
            e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
            e2:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
            tc:RegisterEffect(e2)
        end
    end
    
    -- 那之后，自己选1张手卡丢弃
    if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
        local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil)
        if #dg>0 then Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD) end
    end
    
    s.reglimit(tp,c)
end

-- ② Cost：送墓自身
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
    Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end

-- ② 过滤：卡组+额外卡组的本家怪兽
function s.tgfilter2(c) 
    return c:IsSetCard(0x917) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave() 
end

-- ② 判定：【修复】增加 LOCATION_EXTRA
function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter2,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end

-- ② 处理：【修复】增加 LOCATION_EXTRA
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.tgfilter2,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil)
    if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end