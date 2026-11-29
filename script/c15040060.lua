-- 「落幕」的前奏
-- ID: 15040060
-- Link 2 / 光属性 / 兽族
-- 「要乐奈」字段：0xb16
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 连接召唤：包含兽族·光属性怪兽的怪兽1只以上
    aux.AddLinkProcedure(c, nil, 1, 99, s.lcheck)

    -- 对这张卡1回合只能有1次特殊召唤
    c:SetSPSummonOnce(id)

    -- ① 这张卡特殊召唤的场合，以自己墓地·除外状态1只「要乐奈」怪兽为对象才能发动。自己1张手卡送去墓地，作为对象的怪兽特殊召唤。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_HANDES)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1,id)  -- 防止多次触发
    e1:SetTarget(s.sp1tg)
    e1:SetOperation(s.sp1op)
    c:RegisterEffect(e1)

    -- ② 对方把魔法·陷阱卡或暗属性同调怪兽的发动时，把场上的这张卡除外才能发动。自己抽1张。那之后，可以选场上1张卡破坏。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_DRAW+CATEGORY_DESTROY)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_CHAINING)
    e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
    e2:SetCountLimit(1,id+1000)
    e2:SetCondition(s.drcon)
    e2:SetCost(s.drcost)
    e2:SetTarget(s.drtg)
    e2:SetOperation(s.drop)
    c:RegisterEffect(e2)
end

-- 连接素材检查：至少包含1只兽族·光属性怪兽
function s.lcheck(g)
    return g:IsExists(s.matfilter, 1, nil)
end
function s.matfilter(c)
    return c:IsRace(RACE_BEAST) and c:IsAttribute(ATTRIBUTE_LIGHT)
end

-- ① 目标检查：「要乐奈」怪兽（0xb16）
function s.sp1filter(c,e,tp)
    return c:IsSetCard(0xb16) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sp1tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.sp1filter(chkc,e,tp) end
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingTarget(s.sp1filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
        and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectTarget(tp,s.sp1filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end

-- ① 操作：丢1手卡，然后特召对象
function s.sp1op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT+REASON_DISCARD)>0 then
        local tc=Duel.GetFirstTarget()
        if tc and tc:IsRelateToEffect(e) then
            Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
        end
    end
end

-- ② 条件：对方把魔法·陷阱卡或暗属性同调怪兽的发动时
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
    if rp==tp then return false end
    local rc=re:GetHandler()
    if re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return true end
    if re:IsActiveType(TYPE_MONSTER) and rc:IsAttribute(ATTRIBUTE_DARK) and rc:IsType(TYPE_SYNCHRO) then return true end
    return false
end

-- ② Cost：把场上的这张卡除外
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToRemoveAsCost() end
    Duel.Remove(c,POS_FACEUP,REASON_COST)
end

-- ② 目标
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end

-- ② 操作：抽1张，之后可选炸卡
function s.drop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.Draw(tp,1,REASON_EFFECT)~=0 then
        if Duel.IsExistingMatchingCard(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
            and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
            local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
            if #g>0 then
                Duel.Destroy(g,REASON_EFFECT)
            end
        end
    end
end