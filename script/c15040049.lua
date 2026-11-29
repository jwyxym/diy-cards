-- 魅惑的闪耀节奏 Amoris
-- ID: 15040049
-- 「赞颂音乐的人偶」(15040037) 卡名记述
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述与素材记述
    aux.AddCodeList(c,15040037)
    aux.AddMaterialCodeList(c,15040037)

    c:EnableReviveLimit()

    -- 手动超量召唤：有「赞颂音乐的人偶」的卡名记述的6星怪兽2只以上
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCondition(s.xyzcon)
    e0:SetTarget(s.xyztg)
    e0:SetOperation(s.xyzop)
    c:RegisterEffect(e0)

    -- ① 对方把魔法·陷阱·怪兽的效果发动时，把这张卡最多2个超量素材取除才能发动。那个数量的场上的卡回到手卡。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_QUICK_O)
    e1:SetCode(EVENT_CHAINING)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.negcon)
    e1:SetCost(s.negcost)
    e1:SetTarget(s.negtg)
    e1:SetOperation(s.negop)
    c:RegisterEffect(e1)

    -- ② 这张卡以外的效果让场上的超量素材被取除的场合，以自己·对方墓地1只怪兽为对象才能发动。那只怪兽作为场上1只怪兽的超量素材，那之后，可以把场上1个超量素材取除。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON) -- 仅用于前端提示
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_TO_GRAVE)
    e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
    e2:SetCountLimit(1,id+1000)
    e2:SetCondition(s.ovcon)
    e2:SetTarget(s.ovtg)
    e2:SetOperation(s.ovop)
    c:RegisterEffect(e2)
    local e2b=e2:Clone()
    e2b:SetCode(EVENT_REMOVE)
    c:RegisterEffect(e2b)
    local e2c=e2:Clone()
    e2c:SetCode(EVENT_TO_HAND)
    c:RegisterEffect(e2c)
    local e2d=e2:Clone()
    e2d:SetCode(EVENT_TO_DECK)
    c:RegisterEffect(e2d)
end

-- 超量召唤条件
function s.xyzfilter(c)
    return c:IsFaceup() and c:IsLevel(6) and aux.IsCodeListed(c,15040037)
end
function s.xyzcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,2,nil)
end
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    if chk==0 then return true end
    local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_MZONE,0,nil)
    if g:GetCount()<2 then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local sg=g:Select(tp,2,g:GetCount(),nil)
    if sg:GetCount()<2 then return false end
    sg:KeepAlive()
    e:SetLabelObject(sg)
    return true
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c)
    local sg=e:GetLabelObject()
    if sg then
        c:SetMaterial(sg)
        Duel.Overlay(c,sg)
    end
end

-- ① 条件：对方发动效果，且这张卡有超量素材
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
    return rp==1-tp and Duel.IsChainNegatable(ev) and e:GetHandler():GetOverlayCount()>0
end

-- ① Cost：取除最多2个超量素材，并记录数量
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
    local removed = c:RemoveOverlayCard(tp,1,math.min(2,c:GetOverlayCount()),REASON_COST)
    e:SetLabel(removed)
end

-- ① 目标
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD)
end

-- ① 操作：返回对应数量的卡
function s.negop(e,tp,eg,ep,ev,re,r,rp)
    local ct=e:GetLabel()
    if ct>0 then
        local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
        local sct=math.min(ct, #g)
        if sct>0 then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
            local sg=g:Select(tp,sct,sct,nil)
            Duel.SendtoHand(sg,nil,REASON_EFFECT)
        end
    end
end

-- ② 条件：这张卡以外的效果让超量素材被取除
function s.ovcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return eg:IsExists(function(tc) return tc:IsPreviousLocation(LOCATION_OVERLAY) end,1,nil) 
        and (not re or re:GetHandler()~=c)
end

-- ② 对象：自己·对方墓地1只怪兽
function s.ovfilter(c)
    return c:IsType(TYPE_MONSTER) and c:IsAbleToChangeControler()
end
function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.ovfilter(chkc) end
    if chk==0 then return Duel.IsExistingTarget(s.ovfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    Duel.SelectTarget(tp,s.ovfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
end

-- ② 操作：作为超量素材，之后可选去除1个素材
function s.ovop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) then return end

    -- 选择场上的1只超量怪兽
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local xyzg=Duel.SelectMatchingCard(tp,Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,TYPE_XYZ)
    local xyz=xyzg:GetFirst()
    if not xyz then return end

    -- 将对象怪兽作为素材
    Duel.Overlay(xyz, Group.FromCards(tc))

    -- 之后，可以取除场上1个超量素材
    if xyz:IsRelateToEffect(e) and xyz:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
        and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
        xyz:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
    end
end