--地下偶像退役
local s,id,o=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition1)
	e1:SetTarget(s.target1)
	e1:SetOperation(s.operation1)
	c:RegisterEffect(e1)
end
function s.filter1(c,e,tp)
	return c:IsSetCard(0xa05)
end
function s.condition1(e,tp,eg,ep,ev,re,r,rp)
	return ((Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY) and Duel.GetMatchingGroupCount(s.filter1,tp,LOCATION_REMOVED,0,nil,e,tp)>=3) or (not (Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY)) and Duel.GetMatchingGroupCount(s.filter1,tp,(LOCATION_GRAVE|LOCATION_REMOVED),0,nil,e,tp)>=3))
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.filter2(c,e,tp)
	return c:IsSetCard(0xa05) and c:IsAbleToDeck()
end
function s.filter4(c,e,tp)
	return c:IsSetCard(0xa05) and c:IsType(TYPE_MONSTER) and c:IsLevelAbove(8)
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.IsPlayerAffectedByEffect(tp,EFFECT_NECRO_VALLEY) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local vA=Duel.SelectMatchingCard(tp,s.filter2,tp,LOCATION_REMOVED,0,3,3,nil,e,tp)
		s.v_A=vA vA:KeepAlive()
		local r3=0
		if #vA>0 then
			r3=Duel.SendtoDeck(vA,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
		if r3>0 then
			Duel.BreakEffect()
			if Duel.IsExistingMatchingCard(s.filter4,tp,LOCATION_MZONE,0,1,nil,e,tp) then
				if Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
					local r5=Duel.Draw(tp,1,REASON_EFFECT)
				end
			end
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local vA=Duel.SelectMatchingCard(tp,s.filter2,tp,(LOCATION_GRAVE|LOCATION_REMOVED),0,3,3,nil,e,tp)
		s.v_A=vA vA:KeepAlive()
		local r6=0
		if #vA>0 then
			r6=Duel.SendtoDeck(vA,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
		if r6>0 then
			Duel.BreakEffect()
			if Duel.IsExistingMatchingCard(s.filter4,tp,LOCATION_MZONE,0,1,nil,e,tp) then
				if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
					local r7=Duel.Draw(tp,1,REASON_EFFECT)
				end
			end
		end
	end
end
