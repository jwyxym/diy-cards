--迷人怪兽
local s,id=GetID()
local COUNTER_EARTH=0xa34
function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	c:EnableReviveLimit()
	aux.AddFusionProcMix(c,true,true,s.mat1,s.mat2)
	--① 取除最多4个土之印，每2个从额外卡组特召1只「迷人怪兽」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id*10+1)
	e1:SetCost(s.sscost)
	e1:SetTarget(s.sstg)
	e1:SetOperation(s.ssop)
	c:RegisterEffect(e1)
	--② 被效果送去墓地的场合：给自己场上1张永续魔法放置4个土之印指示物
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id*10+2)
	e2:SetCondition(s.gycon)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)
end
function s.mat1(c)
	return aux.IsCodeListed(c,65200400)
end
function s.mat2(c)
	return c:IsRace(RACE_FIEND)
end
--①
function s.sscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=2 end
	local n=2
	if Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=4 then
		n=Duel.AnnounceNumber(tp,2,4)
	end
	e:SetLabel(n)
	Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,n,REASON_COST)
end
function s.ssfilter(c,e,tp)
	return c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local n=e:GetLabel()
	if not n or n==0 then n=2 end	-- 可用性检查时还没走代价，label 为 0
	local k=n/2
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>=k
			and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_EXTRA,0,k,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,k,tp,LOCATION_EXTRA)
end
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	local n=e:GetLabel() or 2
	local k=n/2
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<k then return end
	local g=Duel.GetMatchingGroup(s.ssfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	if #g<k then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,k,k,nil)
	if #sg>0 then
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetTarget(s.onlylimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.onlylimit(e,c)
	return not (c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK))
end
--②
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
	return (r&REASON_EFFECT)~=0
end
function s.ctfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL)
end
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and s.ctfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.ctfilter,tp,LOCATION_SZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.ctfilter,tp,LOCATION_SZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		tc:AddCounter(COUNTER_EARTH,4)
	end
end
