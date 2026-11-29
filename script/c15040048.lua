-- 缠绕在身的祈愿 Timoris
-- ID: 15040048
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

    -- ① 超量召唤成功时，取除全部超量素材，从墓地最多特召那个数量的怪兽
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCondition(s.sp1con)
    e1:SetCost(s.sp1cost)
    e1:SetTarget(s.sp1tg)
    e1:SetOperation(s.sp1op)
    c:RegisterEffect(e1)

    -- ② 双方回合，以墓地1只记述怪兽为对象，作为场上1只超量怪兽的素材，之后可选去除1个素材
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e2:SetCountLimit(1,id+1000)
    e2:SetTarget(s.eff2tg)
    e2:SetOperation(s.eff2op)
    c:RegisterEffect(e2)
end

-- 修复：超量素材过滤，加上 6星 条件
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

-- 加入 c:SetMaterial(sg) 以正确识别超量素材
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c)
    local sg=e:GetLabelObject()
    if sg then
        c:SetMaterial(sg)
        Duel.Overlay(c,sg)
    end
end

-- 修复：手动的特召不会带有 SUMMON_TYPE_XYZ 标识，改用从额外卡组特召来判定
function s.sp1con(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end

-- ① Cost：取除全部超量素材，并记录数量
function s.sp1cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    local ct=c:GetOverlayCount()
    if chk==0 then return ct>0 and c:CheckRemoveOverlayCard(tp,ct,REASON_COST) end
    c:RemoveOverlayCard(tp,ct,ct,REASON_COST)
    e:SetLabel(ct)
end

-- ① 特召对象过滤
function s.sp1filter(c,e,tp)
    return aux.IsCodeListed(c,15040037) and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sp1tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.sp1filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end

-- ① 操作：特召墓地怪兽，若场上种族不同怪兽≥5可弹2卡
function s.sp1op(e,tp,eg,ep,ev,re,r,rp)
    local ct=e:GetLabel()
    local g=Duel.GetMatchingGroup(s.sp1filter,tp,LOCATION_GRAVE,0,nil,e,tp)
    local max=math.min(ct, #g, Duel.GetLocationCount(tp, LOCATION_MZONE))
    if max>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local sg=g:Select(tp,1,max,nil)
        if #sg>0 then
            local tc=sg:GetFirst()
            while tc do
                Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
                tc=sg:GetNext()
            end
            Duel.SpecialSummonComplete()
        end
    end

    -- 检查自己场上表侧表示怪兽的种族是否达到 5 种以上
    local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
    local races={}
    local race_count=0
    local tc=mg:GetFirst()
    while tc do
        local r=tc:GetRace()
        if r and r>0 and not races[r] then
            races[r]=true
            race_count=race_count+1
        end
        tc=mg:GetNext()
    end

    -- 若达成条件，可弹回场上2张卡
    if race_count>=5 then
        if Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,nil)
            and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
            local tohand=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,2,nil)
            if #tohand==2 then
                Duel.SendtoHand(tohand,nil,REASON_EFFECT)
            end
        end
    end
end

-- ② 对象过滤：墓地1只记述怪兽
function s.ovfilter(c)
    return aux.IsCodeListed(c,15040037) and c:IsType(TYPE_MONSTER) and c:IsAbleToChangeControler()
end

-- ② 目标
function s.eff2tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.ovfilter(chkc) end
    if chk==0 then return Duel.IsExistingTarget(s.ovfilter,tp,LOCATION_GRAVE,0,1,nil)
        and Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,TYPE_XYZ) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    Duel.SelectTarget(tp,s.ovfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end

-- ② 操作：变为素材，之后可选去除素材
function s.eff2op(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) then return end

    -- 选择超量怪兽
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local xyzg=Duel.SelectMatchingCard(tp,Card.IsType,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,TYPE_XYZ)
    local xyz=xyzg:GetFirst()
    if not xyz then return end

    -- 将对象怪兽变为素材
    Duel.Overlay(xyz, Group.FromCards(tc))

    -- 之后，可以取除场上1个超量素材
    if xyz:IsRelateToEffect(e) and xyz:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
        and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
        xyz:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
    end
end