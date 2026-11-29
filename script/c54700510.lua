-- 正常的侵蚀 54700510
local s,id,o=GetID()
local FLAG_RELEASE=54700501
local TOKEN_CODE=54700600

function s.initial_effect(c)
    aux.AddCodeList(c,54700500)

    -- ① 通常魔法
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 墓地回手
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.gycon) -- 新增：当回合送墓不能发动
    e2:SetCost(s.cost1)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- 当回合送墓不能发动
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():GetTurnID() ~= Duel.GetTurnCount()
end

function s.thfilter(c)
    return (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500)) and c:IsAbleToHand()
end

function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsType,1,nil,TYPE_TOKEN) end
    local g=Duel.SelectReleaseGroup(tp,Card.IsType,1,1,nil,TYPE_TOKEN)
    Duel.Release(g,REASON_COST)
    Duel.RegisterFlagEffect(tp,FLAG_RELEASE,RESET_NEVER,0,1)
end

function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    local can_search=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    local can_draw=Duel.GetFlagEffect(tp,FLAG_RELEASE)>=10
    if chk==0 then return can_search or can_draw end
    if can_search then
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
    end
    if can_draw then
        Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
    end
end

function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local can_search=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    local can_draw=Duel.GetFlagEffect(tp,FLAG_RELEASE)>=10
    local op
    if can_search and can_draw then
        op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
    elseif can_search then op=0
    else op=1 end
    if op==0 then
        local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
        local sg=Group.CreateGroup()
        for i=1,2 do
            if #g==0 then break end
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
            local tc=g:Select(tp,1,1,nil):GetFirst()
            if not tc then break end
            sg:AddCard(tc)
            g:Remove(Card.IsCode,nil,tc:GetCode())
        end
        if #sg>0 then
            Duel.SendtoHand(sg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,sg)
        end
    else
        Duel.Draw(tp,2,REASON_EFFECT)
    end
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        if e:GetHandler():GetTurnID() == Duel.GetTurnCount() then return false end
        return e:GetHandler():IsAbleToHand()
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
end