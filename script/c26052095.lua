-- ID: 26052095 放逐者
local s,id=GetID()
function s.initial_effect(c)
    aux.AddCodeList(c, 26052105)
    c:EnableReviveLimit()
    aux.AddXyzProcedure(c,nil,8,4)

    -- 额外特召方式：解放场上「不能说话的勇者」(26052091)，并除外墓地1张记述魔陷
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetCondition(s.spcon)
    e0:SetTarget(s.sptg)
    e0:SetOperation(s.spop)
    c:RegisterEffect(e0)

    -- 只能通过超量召唤 / e0 这两种正规方式特召
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e1:SetCode(EFFECT_SPSUMMON_CONDITION)
    e1:SetValue(aux.xyzlimit)
    c:RegisterEffect(e1)

    -- ① 特殊召唤的回合：把除外区记述卡作为超量素材
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetCountLimit(1,id)
    e2:SetCondition(s.ovcon)
    e2:SetTarget(s.ovtg)
    e2:SetOperation(s.ovop)
    c:RegisterEffect(e2)

    -- ② 二速：取除任意数量超量素材，切卡组 / 炸场
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_DECKDES+CATEGORY_DESTROY)   -- ★ 属性设在注册处
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_FREE_CHAIN)
    e3:SetRange(LOCATION_MZONE)
    e3:SetHintTiming(0,TIMING_MAIN_END)
    e3:SetCountLimit(1,id+1000)
    e3:SetCost(s.rmcost)
    e3:SetTarget(s.rmtg)
    e3:SetOperation(s.rmop)
    c:RegisterEffect(e3)
end

function s.matfilter(c)
    return c:IsCode(26052091)
end

function s.costfilter(c)
    return aux.IsCodeListed(c,26052105)
        and c:IsType(TYPE_SPELL+TYPE_TRAP)
        and c:IsAbleToRemoveAsCost()
end

function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
        and Duel.CheckReleaseGroup(tp,s.matfilter,1,nil)
        and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    if chk==0 then return true end
    local g=Duel.GetReleaseGroup(tp):Filter(s.matfilter,nil)
    if g:GetCount()==0 then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg=g:Select(tp,1,1,nil)
    if not sg or sg:GetCount()==0 then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local rg=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
    if not rg or rg:GetCount()==0 then return false end
    sg:Merge(rg)
    sg:KeepAlive()
    e:SetLabelObject(sg)
    return true
end

function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    if not g then return end
    local rg=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
    local mg=g:Filter(Card.IsLocation,nil,LOCATION_MZONE)
    if #rg>0 then Duel.Remove(rg,POS_FACEUP,REASON_COST) end
    if #mg>0 then Duel.Release(mg,REASON_COST) end
    g:DeleteGroup()
end

function s.ovcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
        or e:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL)
end

-- ① 的 filter：文本是「卡」不是「怪兽」，魔陷也允许作素材
function s.ovfilter(c)
    return aux.IsCodeListed(c,26052105) and c:IsCanOverlay()
end

function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_REMOVED,0,1,nil)
    end
end

function s.ovop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    local g=Duel.GetMatchingGroup(s.ovfilter,tp,LOCATION_REMOVED,0,nil)
    if #g>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
        local sg=g:Select(tp,1,g:GetCount(),nil)
        if #sg>0 then
            Duel.Overlay(c,sg)
        end
    end
end

-- ★ ② 的 cost：移除多余的 Hint（RemoveOverlayCard 会自己弹框）
function s.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
    local before=c:GetOverlayCount()
    c:RemoveOverlayCard(tp,1,99,REASON_COST)
    local after=c:GetOverlayCount()
    e:SetLabel(before-after)
end

-- ★ ② 的 target：chk==0 时直接检查是否有素材可除，不依赖 GetLabel
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST)
    end
end

function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    local ct=e:GetLabel()
    if ct<=0 then return end
    local can_deck = Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=ct
    local can_des  = Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
    if not can_deck and not can_des then return end
    local op=0
    if can_deck and can_des then
        op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
    elseif can_des then
        op=1
    end
    if op==0 then
        Duel.DiscardDeck(tp,ct,REASON_EFFECT)
    else
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,ct,ct,nil)
        if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
    end
end