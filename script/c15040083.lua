-- 幸运入场券~ 千早爱音
-- ID: 15040083
-- 灵摆刻度：0 / 灵摆效果怪兽
-- 「丰川祥子」字段：0xb10
-- 「赞颂音乐的人偶」(15040037) 卡名记述
local s,id=GetID()
function s.initial_effect(c)
    -- 启用灵摆
    aux.EnablePendulumAttribute(c)

    -- 声明「赞颂音乐的人偶」记述
    aux.AddCodeList(c, 15040037)

    -- 【灵摆效果】①：场上·墓地·表侧额外有丰川祥子或记述怪兽时，这张卡特殊召唤
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_PZONE)
    e1:SetCountLimit(1,id+1000) -- 灵摆效果1回合1次
    e1:SetCondition(s.pencon)
    e1:SetTarget(s.pentg)
    e1:SetOperation(s.penop)
    c:RegisterEffect(e1)

    -- 【怪兽效果】①-1：这张卡被送去墓地的场合，在自己的灵摆区域放置
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_TO_GRAVE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+2000) -- 与①-2共享1回合1次
    e2:SetTarget(s.pztg)
    e2:SetOperation(s.pzop)
    c:RegisterEffect(e2)

    -- 【怪兽效果】①-2：这张卡表侧表示加入额外卡组的场合，在自己的灵摆区域放置
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_TO_DECK)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCountLimit(1,id+2000) -- 与①-1共享1回合1次
    e3:SetCondition(s.toexcon)
    e3:SetTarget(s.pztg)
    e3:SetOperation(s.pzop)
    c:RegisterEffect(e3)

    -- 【怪兽效果】②：这张卡特殊召唤的场合，从墓地·除外·表侧额外特召1只「丰川祥子」怪兽
    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,2))
    e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e4:SetCode(EVENT_SPSUMMON_SUCCESS)
    e4:SetProperty(EFFECT_FLAG_DELAY)
    e4:SetCountLimit(1,id+3000)
    e4:SetTarget(s.sptg)
    e4:SetOperation(s.spop)
    c:RegisterEffect(e4)
end

-- 灵摆效果：判断场上·墓地·表侧额外是否存在「丰川祥子」或记述怪兽
function s.pencheck(c)
    return c:IsType(TYPE_MONSTER) and (c:IsSetCard(0xb10) or aux.IsCodeListed(c, 15040037))
end
function s.penextra_check(c)
    return c:IsFaceup() and s.pencheck(c)
end
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
    if Duel.IsExistingMatchingCard(s.pencheck,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) then return true end
    if Duel.IsExistingMatchingCard(s.penextra_check,tp,LOCATION_EXTRA,0,1,nil) then return true end
    return false
end
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.penop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- 怪兽效果①：进额外/送墓回灵摆区
function s.toexcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsLocation(LOCATION_EXTRA) and c:IsFaceup()
end
function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
function s.pzop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
    end
end

-- 怪兽效果②：特召「丰川祥子」怪兽
function s.spfilter(c,e,tp)
    return c:IsSetCard(0xb10) and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spfilter2(c,e,tp)
    return c:IsFaceup() and s.spfilter(c,e,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
        local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
        g:Merge(Duel.GetMatchingGroup(s.spfilter2,tp,LOCATION_EXTRA,0,nil,e,tp))
        return #g>0
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED+LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
    g:Merge(Duel.GetMatchingGroup(s.spfilter2,tp,LOCATION_EXTRA,0,nil,e,tp))
    if #g==0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sg=g:Select(tp,1,1,nil)
    if #sg>0 then
        Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
    end
end