--阿尔戈☆群星-战术休整
local s,id,o=GetID()
local SET_ALGO_STARS=0x01C1

function s.initial_effect(c)
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tdtg)
    e1:SetOperation(s.tdop)
    c:RegisterEffect(e1)

    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1,id+o)
    e2:SetCondition(s.sumcon)
    e2:SetTarget(s.sumtg)
    e2:SetOperation(s.sumop)
    c:RegisterEffect(e2)

    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_TODECK+CATEGORY_RECOVER)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_SZONE)
    e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e3:SetCountLimit(1,id+o*2)
    e3:SetTarget(s.retg)
    e3:SetOperation(s.reop)
    c:RegisterEffect(e3)
end

function s.tdfilter(c)
    return c:IsSetCard(SET_ALGO_STARS) and c:IsType(TYPE_TRAP) and c:IsType(TYPE_CONTINUOUS)
        and c:IsAbleToDeck()
end

function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

function s.tdop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_HAND,0,nil)
    if #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local sg=g:Select(tp,1,#g,nil)
    if #sg==0 then return end
    local ct=Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
    if ct==0 then return end
    Duel.BreakEffect()
    Duel.Draw(tp,ct,REASON_EFFECT)
end

function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
    local ph=Duel.GetCurrentPhase()
    return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end

function s.sumfilter(c)
    return c:IsSetCard(SET_ALGO_STARS) and c:IsType(TYPE_MONSTER) and c:IsSummonable(true,nil)
end

function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,tp,LOCATION_HAND)
end

function s.sumop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
    local g=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        Duel.Summon(tp,tc,true,nil)
    end
end

function s.refilter(c)
    return c:IsSetCard(SET_ALGO_STARS) and c:IsAbleToDeck()
end

function s.retg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.refilter(chkc) end
    if chk==0 then
        return Duel.IsExistingTarget(s.refilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectTarget(tp,s.refilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,3,nil)
    Duel.SetOperationInfo(0,CATEGORY_TODECK,g,3,tp,0)
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1500)
end

function s.reop(e,tp,eg,ep,ev,re,r,rp)
    local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
    if not tg or #tg<3 then return end

    local sg=Group.CreateGroup()
    local cg=tg:Clone()
    for i=1,3 do
        if #cg==0 then break end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
        local tc=cg:Select(tp,1,1,nil):GetFirst()
        if not tc then break end
        sg:AddCard(tc)
        cg:RemoveCard(tc)
    end
    if #sg<3 then return end

    local ct=Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
    if ct==0 then return end

    Duel.BreakEffect()
    Duel.Recover(tp,1500,REASON_EFFECT)
end