local s,id=GetID()

function s.initial_effect(c)
    -- ①：自己场上没有怪兽或只有兽战士族怪兽的场合才能发动。这张卡从手卡·墓地特殊召唤。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.con1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ②：将自己场上表侧表示卡任意数量送去墓地才能发动。从卡组将1只等级与送去墓地卡的数量×2相同的兽战士族怪兽加入手卡。送去墓地的卡每种种类只有1张的场合，也可以作为代替特殊召唤。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,2))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1,id+1)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.tg2)
    e2:SetOperation(s.op2)
    c:RegisterEffect(e2)
end

-- ①条件：没有怪兽 或 只有兽战士族怪兽
function s.con1(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 then return true end
    return not Duel.IsExistingMatchingCard(function(c)
        return not c:IsRace(RACE_BEASTWARRIOR)
    end,tp,LOCATION_MZONE,0,1,nil)
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- ②用：计算当前可送墓数量下，哪些送墓数量N对应卡组存在等级2N的兽战士族
function s.get_valid_n(tp,max_n)
    local t={}
    for n=1,max_n do
        if Duel.IsExistingMatchingCard(function(c)
            return c:IsRace(RACE_BEASTWARRIOR) and c:IsLevel(2*n)
        end,tp,LOCATION_DECK,0,1,nil) then
            t[n]=true
        end
    end
    return t
end

function s.gyfilter(c)
    return c:IsFaceup() and c:IsAbleToGraveAsCost()
end

function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local max_n=Duel.GetMatchingGroupCount(s.gyfilter,tp,LOCATION_ONFIELD,0,nil)
        if max_n==0 then return false end
        local t=s.get_valid_n(tp,max_n)
        for _ in pairs(t) do return true end
        return false
    end

    local max_n=Duel.GetMatchingGroupCount(s.gyfilter,tp,LOCATION_ONFIELD,0,nil)
    local t=s.get_valid_n(tp,max_n)
    local max_valid=0
    for n in pairs(t) do
        if n>max_valid then max_valid=n end
    end
    if max_valid==0 then return end

    local sg
    while true do
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
        sg=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_ONFIELD,0,1,max_valid,nil)
        if #sg==0 then return end
        if t[#sg] then break end
        -- 选了不对应任何等级2N的数量，循环让女仆重选
    end

    Duel.SendtoGrave(sg,REASON_COST)
    e:SetLabel(#sg)
    e:SetLabelObject(sg:Clone())
end

function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.op2(e,tp,eg,ep,ev,re,r,rp)
    local n=e:GetLabel()
    local sg=e:GetLabelObject()
    if not n or n<=0 or not sg then return end

    local lv=n*2
    local g=Duel.GetMatchingGroup(function(c)
        return c:IsRace(RACE_BEASTWARRIOR) and c:IsLevel(lv)
    end,tp,LOCATION_DECK,0,nil)
    if #g==0 then return end

    -- 检查送去墓地的卡每种种类是否只有1张
    local unique=true
    if sg:FilterCount(Card.IsType,nil,TYPE_MONSTER)>1 then unique=false end
    if sg:FilterCount(Card.IsType,nil,TYPE_SPELL)>1 then unique=false end
    if sg:FilterCount(Card.IsType,nil,TYPE_TRAP)>1 then unique=false end

    local can_sp = unique
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and g:IsExists(Card.IsCanBeSpecialSummoned,1,nil,e,0,tp,false,false)
    local can_hand = g:IsExists(Card.IsAbleToHand,1,nil)
    if not can_hand and not can_sp then return end

    local op=0
    if can_hand and can_sp then
        op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
    elseif can_sp then
        op=1
    end

    if op==0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local hg=g:Filter(Card.IsAbleToHand,nil)
        local sel=hg:Select(tp,1,1,nil)
        if #sel>0 then
            Duel.SendtoHand(sel,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,sel)
        end
    else
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local spg=g:Filter(Card.IsCanBeSpecialSummoned,nil,e,0,tp,false,false)
        local sel=spg:Select(tp,1,1,nil)
        if #sel>0 then
            Duel.SpecialSummon(sel,0,tp,tp,false,false,POS_FACEUP)
        end
    end
end