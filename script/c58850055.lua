local s,id=GetID()
local id_inf = 58850000
local id_rabbit = 58850200

function s.initial_effect(c)
    aux.AddCodeList(c, id_inf, id_rabbit)

    -- ①：手卡把1只手卡·墓地兔子洞记述卡除外（COST），卡组盖放兔子洞或记述魔陷，之后自身特召
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SSET+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ②：墓地存在，魔陷效果发动时，包含自身从卡组顶·墓地合计5张除外（COST），效果无效；若梦想无限大被除外，再把那张卡除外
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id+1)
    e2:SetCondition(s.con2)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

function s.rmcostfilter(c)
    return c:IsAbleToRemoveAsCost() and aux.IsCodeListed(c, id_rabbit)
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.rmcostfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,e:GetHandler())
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmcostfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,e:GetHandler())
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.setfilter(c)
    return (c:IsCode(id_rabbit) or aux.IsCodeListed(c, id_rabbit))
        and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
            and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 and Duel.SSet(tp,g)>0 then
        local c=e:GetHandler()
        if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
            Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
        end
    end
end

function s.con2(e,tp,eg,ep,ev,re,r,rp)
    return rp==1-tp and re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    local gy_able=Duel.GetMatchingGroup(Card.IsAbleToRemoveAsCost,tp,LOCATION_GRAVE,0,c)
    local deck_cnt=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
    if chk==0 then return #gy_able+deck_cnt>=4 end

    -- 包含自身，再选墓地和卡组顶合计4张（墓地明选，卡组顶盲选补齐）
    local g=Group.FromCards(c)
    local max_gy=math.min(4,#gy_able)
    local min_gy=math.max(0,4-deck_cnt)
    local sel_gy=Group.CreateGroup()
    if max_gy>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
        sel_gy=Duel.SelectMatchingCard(tp,Card.IsAbleToRemoveAsCost,tp,LOCATION_GRAVE,0,min_gy,max_gy,c)
        g:Merge(sel_gy)
    end
    local need_deck=4-#sel_gy
    if need_deck>0 then
        local dg=Duel.GetDecktopGroup(tp,need_deck)
        g:Merge(dg)
    end
    Duel.Remove(g,POS_FACEUP,REASON_COST)
    e:SetLabelObject(g)
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
    if re:GetHandler():IsAbleToRemove() then
        Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
    end
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    Duel.NegateEffect(ev)
    local g=e:GetLabelObject()
    if g then
        local has_inf=false
        for tc in aux.Next(g) do
            if tc:IsCode(id_inf) then
                has_inf=true
                break
            end
        end
        if has_inf then
            local rc=re:GetHandler()
            if rc and rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
                Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
            end
        end
    end
end