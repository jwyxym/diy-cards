-- 这样有害健康！ 若叶睦
-- ID: 15040085
-- 「丰川祥子」字段：0xb10
local s,id=GetID()
function s.initial_effect(c)
    -- ① 自己受到伤害或支付基本分的场合才能发动。这张卡从手卡特殊召唤。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_RECEIVE_DAMAGE)
    e1:SetRange(LOCATION_HAND)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ① 支付基本分时同样可发动
    local e1b=e1:Clone()
    e1b:SetCode(EVENT_PAY_LPCOST)
    c:RegisterEffect(e1b)

    -- ② 这张卡特殊召唤的场合才能发动。自己回复2000基本分。那之后，可以从墓地·除外状态把1只光属性天使族·恶魔族怪兽加入手卡。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_RECOVER+CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1000)
    e2:SetTarget(s.retg)
    e2:SetOperation(s.reop)
    c:RegisterEffect(e2)
end

-- ① 条件：自己受到伤害或支付基本分
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    return ep==tp and ev>0
end

-- ① 目标与操作
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
    if Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil) then
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,0,LOCATION_ONFIELD)
    end
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
        -- 自己场上有「丰川祥子」怪兽的场合，可选破坏对方场上1张卡
        if Duel.IsExistingMatchingCard(s.xiangzi_filter,tp,LOCATION_MZONE,0,1,nil)
            and Duel.IsExistingMatchingCard(nil,tp,0,LOCATION_ONFIELD,1,nil)
            and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
            local g=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil)
            if #g>0 then
                Duel.Destroy(g,REASON_EFFECT)
            end
        end
    end
end

-- 「丰川祥子」怪兽过滤
function s.xiangzi_filter(c)
    return c:IsFaceup() and c:IsSetCard(0xb10) and c:IsType(TYPE_MONSTER)
end

-- ② 目标：回复2000
function s.retg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,2000)
end

-- ② 操作：回复2000，之后可选回收光属性天使族·恶魔族怪兽
function s.reop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Recover(tp,2000,REASON_EFFECT)

    local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
    if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=g:Select(tp,1,1,nil)
        if #sg>0 then
            Duel.SendtoHand(sg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,sg)
        end
    end
end

-- ② 回收对象：光属性·天使族/恶魔族怪兽
function s.thfilter(c)
    return c:IsAttribute(ATTRIBUTE_LIGHT)
        and (c:IsRace(RACE_FAIRY) or c:IsRace(RACE_FIEND))
        and c:IsType(TYPE_MONSTER)
        and c:IsAbleToHand()
end