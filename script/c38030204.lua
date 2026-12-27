--圣抉宣判
function c38030204.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,38030204+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c38030204.target)
	e1:SetOperation(c38030204.activate)
	c:RegisterEffect(e1)
end
function c38030204.tgfilter(c)
	return c:GetSequence()<5
end
function c38030204.gcheck(sg)
	return sg:FilterCount(Card.IsType,nil,TYPE_MONSTER)<=1 and sg:FilterCount(Card.IsType,nil,TYPE_SPELL)<=1 and sg:FilterCount(Card.IsType,nil,TYPE_TRAP)<=1
end
function c38030204.seqfilter(c,i,tg)
	local loc=i>=8 and LOCATION_SZONE or LOCATION_MZONE
	local seq=i>=8 and i-8 or i
	return c:GetSequence()==seq and c:GetLocation()==loc and tg:IsContains(c)
end
function c38030204.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) and Duel.IsExistingMatchingCard(c38030204.tgfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	--
	local tg=Duel.GetMatchingGroup(c38030204.tgfilter,tp,0,LOCATION_ONFIELD,nil)
	local hg=Duel.GetMatchingGroup(Card.IsDiscardable,tp,LOCATION_HAND,0,e:GetHandler())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local sg=hg:SelectSubGroup(tp,c38030204.gcheck,false,1,#tg)
	Duel.SendtoGrave(sg,REASON_COST+REASON_DISCARD)
	--
	local filter=0
	for i=0,15 do
		if Duel.IsExistingMatchingCard(c38030204.seqfilter,tp,0,LOCATION_ONFIELD,1,nil,i,tg) then
			filter=filter|1<<(i+16)
		end
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local flag=Duel.SelectField(tp,#sg,0,LOCATION_ONFIELD,~filter)
	Duel.Hint(HINT_ZONE,tp,flag)
	e:SetLabel(flag)
	--
	if #sg>=2 and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		Duel.SetChainLimit(c38030204.chainlm)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,tg,sg:GetCount(),0,0)
end
function c38030204.chainlm(e,ep,tp)
	return tp==ep
end
function c38030204.activate(e,tp,eg,ep,ev,re,r,rp)
	local flag=e:GetLabel()
	local tg=Duel.GetMatchingGroup(c38030204.tgfilter,tp,0,LOCATION_ONFIELD,nil)
	local g=Group.CreateGroup()
	for i=0,15 do
		if (flag & (1<<(i+16)))~=0 then
			local sg=tg:Filter(c38030204.seqfilter,nil,i,tg)
			g:Merge(sg)
		end
	end
	Duel.SendtoGrave(g,REASON_RULE,1-tp)
end
