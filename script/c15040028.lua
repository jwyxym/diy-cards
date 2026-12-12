-- 饮泣的“爱人”
-- ID: 15040028
-- 有「春日影」(26062911) 卡名记述
-- 有「无休止的噩梦」(15040030) 卡名记述
-- 「千早爱音」字段：0xb12
-- 「循环的扳机 千早爱音」：15040016
local s,id=GetID()
function s.initial_effect(c)
    aux.AddCodeList(c, 26062911, 15040030)

    -- ① 把这张卡从手卡丢弃才能发动，选1个效果适用
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE+CATEGORY_SSET)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.cost1)
    e1:SetTarget(s.tg1)
    e1:SetOperation(s.op1)
    c:RegisterEffect(e1)

    -- ② 修改：自己场上有记述「无休止的噩梦」的同调怪兽特殊召唤的场合，这张卡从墓地特殊召唤
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1000)
    e2:SetCondition(s.spcon)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)

    -- ③ 这张卡被除外的场合，自己场上的「千早爱音」怪兽各只有1次不会被效果破坏
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_REMOVE)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCountLimit(1,id+2000)
    e3:SetOperation(s.immop)
    c:RegisterEffect(e3)
end

-- ① cost：把这张卡从手卡丢弃
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsDiscardable() end
    Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end

-- ① 选项1：卡组·墓地的暗属性「千早爱音」怪兽
function s.thfilter(c,e,tp)
    return c:IsSetCard(0xb12) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_MONSTER)
        and (c:IsAbleToHand() or c:IsCanBeSpecialSummoned(e,0,tp,false,false))
end
-- ① 选项2：卡组春日影记述魔陷
function s.setfilter(c)
    return aux.IsCodeListed(c, 26062911) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end

-- ① 目标
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
    local b2=Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
    if chk==0 then return b1 or b2 end
    local ops={}
    local opval={}
    if b1 then
        ops[#ops+1]=aux.Stringid(id,3)
        opval[#opval+1]=1
    end
    if b2 then
        ops[#ops+1]=aux.Stringid(id,4)
        opval[#opval+1]=2
    end
    local sel=opval[Duel.SelectOption(tp,table.unpack(ops))+1]
    e:SetLabel(sel)
    if sel==1 then
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
        Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
    else
        Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
    end
end

-- ① 操作
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    local sel=e:GetLabel()
    if sel==1 then
        local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
        if #g==0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
        local tc=g:Select(tp,1,1,nil):GetFirst()
        local b1=tc:IsAbleToHand()
        local b2=tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
        local use_sp=false
        if b1 and b2 then
            use_sp = Duel.SelectOption(tp,aux.Stringid(id,5),aux.Stringid(id,6))==1
        elseif b2 then
            use_sp=true
        elseif not b1 then
            return
        end
        if use_sp then
            Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_DISABLE)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD)
            tc:RegisterEffect(e1)
            local e2=e1:Clone()
            e2:SetCode(EFFECT_DISABLE_EFFECT)
            tc:RegisterEffect(e2)
            Duel.SpecialSummonComplete()
        else
            Duel.SendtoHand(tc,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,tc)
        end

        -- 那之后，自己场上没有「循环的扳机 千早爱音」(15040016) 的场合，选自己手卡·场上1只怪兽除外
        if not Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_ONFIELD,0,1,nil,15040016) then
            local rel=Duel.GetMatchingGroup(s.relfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
            if #rel>0 then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
                local rg=rel:Select(tp,1,1,nil)
                if #rg>0 then
                    Duel.BreakEffect()
                    Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
                end
            end
        end
    else
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
        local sg=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
        if #sg==0 then return end
        Duel.SSet(tp,sg:GetFirst())

        -- 那之后，自己场上没有「春日影」(26062911) 表侧表示的场合，选自己手卡·场上1张魔陷除外
        if not Duel.IsExistingMatchingCard(function(c) return c:IsCode(26062911) and c:IsFaceup() end,tp,LOCATION_ONFIELD,0,1,nil) then
            local rm=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_HAND+LOCATION_SZONE,0,nil)
            if #rm>0 then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
                local rg=rm:Select(tp,1,1,nil)
                if #rg>0 then
                    Duel.BreakEffect()
                    Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
                end
            end
        end
    end
end

function s.relfilter(c)
    return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
function s.rmfilter(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove()
end

-- ② 修改后的条件过滤：必须是记述「无休止的噩梦」(15040030) 的同调怪兽
function s.chkfilter(c,tp)
    return c:IsType(TYPE_SYNCHRO) and aux.IsCodeListed(c, 15040030) and c:IsControler(tp)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(s.chkfilter,1,nil,tp)
end

-- ② 目标与操作
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- ③ 除外抗性赋予
function s.indfilter(c)
    return c:IsSetCard(0xb12) and c:IsFaceup()
end
function s.immop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.indfilter,tp,LOCATION_MZONE,0,nil)
    local tc=g:GetFirst()
    while tc do
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
        e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
        e1:SetRange(LOCATION_MZONE)
        e1:SetValue(1)
        e1:SetCountLimit(1)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
        tc=g:GetNext()
    end
end