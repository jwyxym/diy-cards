-- 天晶授予 54700515
local s,id,o=GetID()
local FLAG_RELEASE=54700501
local RACE_ILLUSION=RACE_ILLUSION or 0x1000000
local TOKEN_CODE=54700600

function s.initial_effect(c)
    aux.AddCodeList(c,54700500)

    -- ①-选项1：检索怪兽
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    -- ①-选项2：特召最多2只衍生物
    local e2=Effect.CreateEffect(c)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
    e2:SetType(EFFECT_TYPE_ACTIVATE)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetCountLimit(1,id+1)
    e2:SetTarget(s.tktg)
    e2:SetOperation(s.tkop)
    c:RegisterEffect(e2)

    -- ② 墓地回手
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_TOHAND)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_GRAVE)
    e3:SetCountLimit(1,id+2)
    e3:SetCondition(s.gycon) -- 新增：当回合送墓不能发动
    e3:SetCost(s.cost3)
    e3:SetTarget(s.tg3)
    e3:SetOperation(s.op3)
    c:RegisterEffect(e3)
end

-- 当回合送墓不能发动
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():GetTurnID() ~= Duel.GetTurnCount()
end

function s.thfilter(c)
    return c:IsType(TYPE_MONSTER)
        and (c:IsCode(54700500) or c:IsCode(TOKEN_CODE) or aux.IsCodeListed(c,54700500))
        and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,0))
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end

function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_CODE,0,TYPE_TOKEN+TYPE_MONSTER+TYPE_EFFECT,500,500,1,RACE_ILLUSION,ATTRIBUTE_DARK)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,0,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,0,tp,0)
end
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
    for i=1,2 do
        if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then break end
        local token=Duel.CreateToken(tp,TOKEN_CODE)
        if Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP) then
            Duel.RegisterFlagEffect(tp,54700502,RESET_NEVER,0,1)
        end
    end
    Duel.SpecialSummonComplete()
end

function s.cost3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsType,1,nil,TYPE_TOKEN) end
    local g=Duel.SelectReleaseGroup(tp,Card.IsType,1,1,nil,TYPE_TOKEN)
    Duel.Release(g,REASON_COST)
    Duel.RegisterFlagEffect(tp,FLAG_RELEASE,RESET_NEVER,0,1)
end
function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        if e:GetHandler():GetTurnID() == Duel.GetTurnCount() then return false end
        return e:GetHandler():IsAbleToHand()
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function s.op3(e,tp,eg,ep,ev,re,r,rp)
    Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
end