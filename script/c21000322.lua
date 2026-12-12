--剧本制作
local s,id,o=GetID()
function s.initial_effect(c)
	
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(s.condition)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetCondition(s.actcon)
	c:RegisterEffect(e2)
	
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e3:SetCountLimit(1)
	e3:SetTarget(s.target)
	e3:SetOperation(s.prop)
	c:RegisterEffect(e3)
end
function s.actcon(e,tp,eg,ep,ev,re,r,rp)
	return true
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetCurrentChain()>0 then return false end
	return true
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local num = 0
	if Duel.GetFlagEffect(tp,id) > 0 then
		num = Duel.GetFlagEffectLabel(tp,id)
		Duel.ResetFlagEffect(tp,id)
	end
	num = num + 1
	local num2 = num+3
	if num2>11 then
		num2 = 11
	end
	local te=Effect.CreateEffect(c)
	te:SetDescription(aux.Stringid(id, num2))
	te:SetType(EFFECT_TYPE_FIELD)
	te:SetCode(EFFECT_FLAG_EFFECT + id)
	te:SetProperty(EFFECT_FLAG_PLAYER_TARGET + EFFECT_FLAG_CLIENT_HINT)
	te:SetLabel(num)
	te:SetTargetRange(1,0)
	Duel.RegisterEffect(te, tp)
end


function s.chkfilter(c,tp)
	return c:IsType(TYPE_LINK) and aux.IsCodeListed(c,id) and c:IsLinkSummonable(nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsPlayerCanSpecialSummonMonster(tp,21000330,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_PSYCHO,ATTRIBUTE_EARTH,POS_FACEUP,tp,0)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
end
function s.prop(e,tp,eg,ep,ev,re,r,rp)
		if Duel.IsPlayerCanSpecialSummonMonster(tp,21000330,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_PSYCHO,ATTRIBUTE_EARTH,POS_FACEUP,tp,0) then
			local token=Duel.CreateToken(tp,21000330)
			if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)~=0 then
				Duel.BreakEffect()
				if Duel.IsExistingMatchingCard(s.chkfilter,tp,LOCATION_EXTRA,0,1,nil,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
					local g=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_EXTRA,0,nil,nil)
					if g:GetCount()>0 then
						Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
						local sg=g:Select(tp,1,1,nil)
						Duel.LinkSummon(tp,sg:GetFirst(),nil)
					end
				else
					Duel.SendtoGrave(token,REASON_EFFECT)
				end
			end
			
		end
end