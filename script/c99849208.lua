-- 深渊的食尸鬼王 (ID:9849208)
local s,id=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,95265975)

	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_ZOMBIE),4,2,nil,nil,99)
	c:EnableReviveLimit()


	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)


	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetCondition(s.atkcon)
	e3:SetTarget(s.atktg)
	e3:SetValue(s.atkval)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)


	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_IMMUNE_EFFECT)
	e5:SetRange(LOCATION_MZONE)
	e5:SetTargetRange(LOCATION_ONFIELD,0)
	e5:SetCondition(s.immcon)
	e5:SetTarget(s.immtg)
	e5:SetValue(s.immval)
	c:RegisterEffect(e5)


	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e6:SetType(EFFECT_TYPE_QUICK_O)		  
	e6:SetCode(EVENT_CHAINING)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCountLimit(1)				   
	e6:SetCondition(s.negcon)		  
	e6:SetCost(s.negcost)				
	e6:SetTarget(s.negtg)			 
	e6:SetOperation(s.negop)			   
	c:RegisterEffect(e6)


	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_FIELD)
	e7:SetCode(EFFECT_IMMUNE_EFFECT)
	e7:SetRange(LOCATION_MZONE)
	e7:SetTargetRange(LOCATION_MZONE,0)
	e7:SetCondition(s.immcon2)
	e7:SetTarget(s.atktg)   
	e7:SetValue(s.immval2)
	c:RegisterEffect(e7)
end

function s.GhoulCount(c)
	local ct=0
	local og=c:GetOverlayGroup()
	for tc in aux.Next(og) do
		if tc:IsCode(95265975) then
			ct=ct+1
		end
	end
	return ct
end

function s.cfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsCode(95265975)
end


function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	if Duel.GetFieldGroupCount(1-tp,LOCATION_GRAVE,0)>0 then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_GRAVE)
	end
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		if Duel.GetFieldGroupCount(1-tp,LOCATION_GRAVE,0)>0
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local g=Duel.SelectMatchingCard(tp,aux.TRUE,1-tp,LOCATION_GRAVE,0,1,1,nil)
			if #g>0 then
				Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
			end
		end
	end
end

function s.atkcon(e)
	return s.GhoulCount(e:GetHandler())>=1
end

function s.atktg(e,c)
	return c:IsFaceup() and (c==e:GetHandler() or c:IsCode(95265975))
end

function s.atkval(e,c)
	return e:GetHandler():GetOverlayCount()*1000
end


function s.immcon(e)
	return s.GhoulCount(e:GetHandler())>=2
end

function s.immtg(e,c)
	return c:IsFaceup() and (c:IsCode(95265975) or aux.IsCodeListed(c,95265975))
end

function s.immval(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
		and te:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end


function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return s.GhoulCount(e:GetHandler())>=3
		and rp==1-tp
		and re:IsActiveType(TYPE_MONSTER)
		and Duel.IsChainNegatable(ev)
end


function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end


function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) and re:GetHandler():IsAbleToRemove() then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end


function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) then
		local rc=re:GetHandler()
		if rc and rc:IsRelateToEffect(re) then
			Duel.Remove(rc, POS_FACEUP, REASON_EFFECT)
		end
	end
end


function s.immcon2(e)
	return s.GhoulCount(e:GetHandler())>=6
end

function s.immval2(e,te)
	local tc=te:GetHandler()
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
		and te:IsActiveType(TYPE_MONSTER)
		and tc and tc:IsLocation(LOCATION_MZONE) and tc:IsControler(1-e:GetHandlerPlayer())
		and te:IsActivated()  
end