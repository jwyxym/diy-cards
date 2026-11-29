local s,id=GetID()

function s.initial_effect(c)
    -- ① 手卡特殊召唤
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ② 送墓检索或特召
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+100)
    e2:SetCost(s.cost)
    e2:SetTarget(s.tg)
    e2:SetOperation(s.op)
    c:RegisterEffect(e2)
end

-- ① 效果函数
function s.spcon(e,c)
    if c==nil then return true end
    return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(Card.IsFaceup,c:GetControler(),LOCATION_SZONE,0,1,nil)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- ② 效果函数
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_ONFIELD,0,1,nil) end
    
    local cg = Group.CreateGroup()
    local g = Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_ONFIELD,0,nil)
    local mg = g:Filter(Card.IsType,nil,TYPE_MONSTER)
    local sg = g:Filter(Card.IsType,nil,TYPE_SPELL)
    local tg = g:Filter(Card.IsType,nil,TYPE_TRAP)
    
    if #mg>0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 2)) then
            Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TOGRAVE)
            local sc = mg:Select(tp, 1, 1, nil)
            cg:Merge(sc)
        end
    end
    if #sg>0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 3)) then
            Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TOGRAVE)
            local sc = sg:Select(tp, 1, 1, nil)
            cg:Merge(sc)
        end
    end
    if #tg>0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 4)) then
            Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TOGRAVE)
            local sc = tg:Select(tp, 1, 1, nil)
            cg:Merge(sc)
        end
    end
    
    if #cg==0 then
        local all_g = mg:Clone()
        all_g:Merge(sg)
        all_g:Merge(tg)
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_TOGRAVE)
        local sc = all_g:Select(tp, 1, 1, nil)
        cg:Merge(sc)
    end
    
    Duel.SendtoGrave(cg, REASON_COST)
    e:SetLabel(#cg)
end

function s.thfilter(c,lv)
    return c:IsRace(RACE_BEASTWARRIOR) and c:GetLevel()==lv and c:IsAbleToHand()
end

function s.spfilter(c,e,tp,lv)
    return c:IsRace(RACE_BEASTWARRIOR) and c:GetLevel()==lv and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    local lv = e:GetLabel() * 2
    if chk==0 then
        local b1 = Duel.IsExistingMatchingCard(s.thfilter, tp, LOCATION_DECK, 0, 1, nil, lv)
        local b2 = e:GetLabel() == 3 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
            and Duel.IsExistingMatchingCard(s.spfilter, tp, LOCATION_DECK, 0, 1, nil, e, tp, lv)
        return b1 or b2
    end
end

function s.op(e,tp,eg,ep,ev,re,r,rp)
    local lv = e:GetLabel() * 2
    local b1 = Duel.IsExistingMatchingCard(s.thfilter, tp, LOCATION_DECK, 0, 1, nil, lv)
    local b2 = e:GetLabel() == 3 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
        and Duel.IsExistingMatchingCard(s.spfilter, tp, LOCATION_DECK, 0, 1, nil, e, tp, lv)
    
    if not b1 and not b2 then return end
    local op = 0
    if b1 and b2 then
        op = Duel.SelectOption(tp, aux.Stringid(id,5), aux.Stringid(id,6)) + 1
    elseif b1 then
        op = 1
    elseif b2 then
        op = 2
    end
    
    if op == 1 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_ATOHAND)
        local g = Duel.SelectMatchingCard(tp, s.thfilter, tp, LOCATION_DECK, 0, 1, 1, nil, lv)
        if #g>0 then
            Duel.SendtoHand(g, nil, REASON_EFFECT)
            Duel.ConfirmCards(1-tp, g)
        end
    elseif op == 2 then
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
        local g = Duel.SelectMatchingCard(tp, s.spfilter, tp, LOCATION_DECK, 0, 1, 1, nil, e, tp, lv)
        if #g>0 then
            Duel.SpecialSummon(g, 0, tp, tp, false, false, POS_FACEUP)
        end
    end
end