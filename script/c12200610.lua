--死荫邪魔 贪婪秃鹫
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddFusionProcFun2(c,s.filter2,s.filter1,true)
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
		e1:SetCode(EVENT_SPSUMMON_SUCCESS)
		e1:SetProperty(EFFECT_FLAG_DELAY)
		e1:SetCountLimit(1,id)
		e1:SetTarget(s.cl_thtg)
		e1:SetOperation(s.cl_thop)
		c:RegisterEffect(e1)
		local function negcon(e,tp,eg,ep,ev,re,r,rp)
			return rp==1-tp and Duel.IsChainNegatable(ev)
		end
		local function negcost(e,tp,eg,ep,ev,re,r,rp,chk)
			if chk==0 then return e:GetHandler():IsReleasable() end
			Duel.Release(e:GetHandler(),REASON_COST)
		end
		local function negtg(e,tp,eg,ep,ev,re,r,rp,chk)
			local f0=Duel.GetFlagEffect(tp,id+0x10)
			local f1=Duel.GetFlagEffect(tp,id+0x11)
			local can0=f0==0 and Duel.IsChainNegatable(ev)
			local can1=f1==0 and Duel.IsPlayerCanDraw(tp,1)
			if chk==0 then return can0 or can1 end
			if can0 then Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,tp,0) end
			if can1 then Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end
		end
		local function negop(e,tp,eg,ep,ev,re,r,rp)
			local f0=Duel.GetFlagEffect(tp,id+0x10)
			local f1=Duel.GetFlagEffect(tp,id+0x11)
			local can0=f0==0 and Duel.IsChainNegatable(ev)
			local can1=f1==0 and Duel.IsPlayerCanDraw(tp,1)
			if not can0 and not can1 then return end
			local op
			if not can1 then op=0
			elseif not can0 then op=1
			else op=Duel.SelectOption(1-tp,aux.Stringid(id,2),aux.Stringid(id,3)) end
			Duel.RegisterFlagEffect(tp,id+0x10+op,RESET_PHASE+PHASE_END,0,1)
			if op==0 then
				Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,2))
				Duel.NegateEffect(ev)
			else
				Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,3))
				Duel.Draw(tp,1,REASON_EFFECT)
				Duel.BreakEffect()
				Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT)
			end
		end
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,1))
		e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DRAW+CATEGORY_HANDES+CATEGORY_RELEASE)
		e2:SetType(EFFECT_TYPE_QUICK_O)
		e2:SetCode(EVENT_CHAINING)
		e2:SetRange(LOCATION_MZONE)
		e2:SetCondition(negcon)
		e2:SetCost(negcost)
		e2:SetTarget(negtg)
		e2:SetOperation(negop)
		c:RegisterEffect(e2)
end
function s.filter1(c,e,tp)
	return ((c:IsFusionSetCard(0xa03) and c:IsFusionType(TYPE_MONSTER)) or (c:IsLevelAbove(4)))
end
function s.filter2(c,e,tp)
	return c:IsFusionSetCard(0xa03) and c:IsFusionType(TYPE_MONSTER)
end
function s.cl_thfilter(fc)
	return fc:IsSetCard(0xa03) and fc:IsType(TYPE_SPELL+TYPE_TRAP) and fc:IsAbleToHand()
end
function s.cl_thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.cl_thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.cl_thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
function s.cl_negcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and Duel.IsChainNegatable(ev)
end
function s.cl_negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
function s.cl_negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local f0=Duel.GetFlagEffect(tp,id+0x10)
	local f1=Duel.GetFlagEffect(tp,id+0x11)
	local can0=f0==0 and Duel.IsChainNegatable(ev)
	local can1=f1==0 and Duel.IsPlayerCanDraw(tp,1)
	if chk==0 then return can0 or can1 end
	if can0 then Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,tp,0) end
	if can1 then Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end
end
function s.cl_negop(e,tp,eg,ep,ev,re,r,rp)
	local f0=Duel.GetFlagEffect(tp,id+0x10)
	local f1=Duel.GetFlagEffect(tp,id+0x11)
	local can0=f0==0 and Duel.IsChainNegatable(ev)
	local can1=f1==0 and Duel.IsPlayerCanDraw(tp,1)
	if not can0 and not can1 then return end
	local op
	if not can1 then op=0
	elseif not can0 then op=1
	else op=Duel.SelectOption(1-tp,aux.Stringid(id,2),aux.Stringid(id,3)) end
	Duel.RegisterFlagEffect(tp,id+0x10+op,RESET_PHASE+PHASE_END,0,1)
	if op==0 then
		Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,2))
		Duel.NegateEffect(ev)
	else
		Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,3))
		Duel.Draw(tp,1,REASON_EFFECT)
		Duel.BreakEffect()
		Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT)
	end
end
