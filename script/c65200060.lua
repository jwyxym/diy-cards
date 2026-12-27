-- 卡号由 GetID() 自动获取，无需硬编码
local s,id=GetID()
function s.initial_effect(c)
    -- 关键：让这张卡被「傍死的安纳提玛·徒姬」(65200090) 卡名记述
    -- 这样其他用 aux.IsCodeListed(...,65200090) 判定的本家检索卡就能检索到这张卡
    aux.AddCodeList(c, 65200090)
    -- 如果这张卡的文本也记述了「骷髅士兵衍生物」，可取消下一行注释
    -- aux.AddCodeList(c, 65200900)

    -- ① 手卡特殊召唤 + 破坏
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCountLimit(1)
    e1:SetCondition(s.condition_sp)
    e1:SetCost(s.cost_sp)
    e1:SetTarget(s.target_sp)
    e1:SetOperation(s.operation_sp)
    c:RegisterEffect(e1)

    -- ② 召唤·特殊召唤成功时：生成衍生物 + 追加同调/连接召唤
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1)
    e2:SetTarget(s.target_sum)
    e2:SetOperation(s.operation_sum)
    c:RegisterEffect(e2)
    local e3=e2:Clone()
    e3:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e3)
end

-- ===== ① 效果 =====
function s.condition_sp(e,tp,eg,ep,ev,re,r,rp)
    -- 自己·对方的主要阶段
    local ph=Duel.GetCurrentPhase()
    if ph~=PHASE_MAIN1 and ph~=PHASE_MAIN2 then return false end
    -- 自己场上没有怪兽，或只有不死族怪兽
    local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
    if g:GetCount()==0 then return true end
    return g:FilterCount(function(mc) return mc:IsRace(RACE_ZOMBIE) end,nil)==g:GetCount()
end

function s.cost_sp(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetReleaseGroup(tp,true):Filter(function(mc) return mc:IsRace(RACE_ZOMBIE) end,nil)
    if chk==0 then
        return g:GetCount()>0
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
    local sg=g:Select(tp,1,1,nil)
    if not sg or sg:GetCount()==0 then return false end
    Duel.Release(sg,REASON_COST)
end

function s.target_sp(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end

function s.operation_sp(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
        -- 检查场上是否有「傍死的安纳提玛·徒姬」(65200090) 卡名记述的卡（这张卡以外）
        local listed=Duel.IsExistingMatchingCard(aux.IsCodeListed,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,65200090)
        local ct=listed and 2 or 1
        local g=Duel.GetMatchingGroup(function(dc)
            return dc:IsFaceup() and dc:IsDefenseBelow(1500)
        end,tp,0,LOCATION_MZONE,nil)
        if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
            local dg=g:Select(tp,1,ct,nil)
            Duel.Destroy(dg,REASON_EFFECT)
        end
    end
end

-- ===== ② 效果 =====
function s.target_sum(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end

function s.operation_sum(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    -- 1. 生成「骷髅士兵衍生物」(65200900)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        local token=Duel.CreateToken(tp,65200900)
        Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
    end
    -- 2. 若场上有「傍死的安纳提玛·徒姬」(65200090) 卡名记述的卡（这张卡以外），可进行1次不死族同调·连接召唤
    if not Duel.IsExistingMatchingCard(aux.IsCodeListed,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,65200090) then
        return
    end

    -- 检查额外卡组中可召唤的不死族同调/连接怪兽
    local extra=Duel.GetFieldGroup(tp,LOCATION_EXTRA,0)
    local sync=extra:Filter(function(ec)
        return ec:IsRace(RACE_ZOMBIE) and ec:IsType(TYPE_SYNCHRO) and ec:IsSynchroSummonable(nil)
    end,nil)
    local link=extra:Filter(function(ec)
        return ec:IsRace(RACE_ZOMBIE) and ec:IsType(TYPE_LINK) and ec:IsLinkSummonable(nil)
    end,nil)

    local b1=sync:GetCount()>0
    local b2=link:GetCount()>0
    if not b1 and not b2 then return end
    if not Duel.SelectYesNo(tp,aux.Stringid(id,5)) then return end

    local op=0
    if b1 and b2 then
        op=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))+1
    elseif b1 then
        op=1
    else
        op=2
    end

    if op==1 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local sc=sync:Select(tp,1,1,nil):GetFirst()
        if sc then
            Duel.SynchroSummon(tp,sc,nil,nil)
        end
    elseif op==2 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local sc=link:Select(tp,1,1,nil):GetFirst()
        if sc then
            Duel.LinkSummon(tp,sc,nil)
        end
    end
end