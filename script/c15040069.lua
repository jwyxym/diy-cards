-- 碧天伴走
-- ID: 15040069
-- 永续魔法卡
-- 「迷路的乐队」(15040070) 卡名记述
-- 「高松灯」字段：0xb18
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040070)

    -- 卡的发动（包含①的处理）
    local e0=Effect.CreateEffect(c)
    e0:SetDescription(aux.Stringid(id,0))
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH) -- 卡名1回合只能发动1张
    e0:SetTarget(s.settg)
    e0:SetOperation(s.setop)
    c:RegisterEffect(e0)

    -- ② 自己场上有「高松灯」怪兽的场合，自己魔陷区记述「迷路的乐队」的卡不会成为对方效果的对象
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    e1:SetRange(LOCATION_SZONE)
    e1:SetTargetRange(LOCATION_SZONE, 0)
    e1:SetTarget(s.tgtfilter)
    e1:SetValue(aux.tgoval)
    e1:SetCondition(s.tgcon)
    c:RegisterEffect(e1)
end

-- ① 放置对象：记述「迷路的乐队」的怪兽
function s.setfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end

-- ① 目标检查
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
        and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end

-- ① 操作：放置并变为永续陷阱
function s.setop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
    local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
    local tc=g:GetFirst()
    if tc then
        Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
        -- 将类型变更为永续陷阱
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_CHANGE_TYPE)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
        tc:RegisterEffect(e1)
    end
end

-- ② 条件：自己场上有「高松灯」怪兽
function s.lampfilter(c)
    -- 兼容被视为怪兽卡的情况（如在前场或后场表侧）
    return c:IsSetCard(0xb18) and c:IsFaceup() and (c:IsType(TYPE_MONSTER) or (c:GetOriginalType()&TYPE_MONSTER~=0))
end
function s.tgcon(e)
    return Duel.IsExistingMatchingCard(s.lampfilter, e:GetHandlerPlayer(), LOCATION_ONFIELD, 0, 1, nil)
end

-- ② 免疫目标：记述「迷路的乐队」的卡
function s.tgtfilter(e,c)
    return aux.IsCodeListed(c, 15040070)
end