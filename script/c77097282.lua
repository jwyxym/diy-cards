--思念跨越三世
local cm,m,o=GetID()
function cm.initial_effect(c)
	aux.AddCodeList(c,m+1)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,m)
	e1:SetTarget(cm.tg1)
	e1:SetOperation(cm.op1)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,m+100)
	e2:SetCondition(cm.con2)
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(cm.op2)
	c:RegisterEffect(e2)
end
--e1
function cm.tg1f1(c,e,tp,g)
	if not (bit.band(c:GetOriginalType(),0x81)==0x81 and c:IsCode(m+1) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)) then return false end
	local mg=g:Filter(Card.IsCanBeRitualMaterial,c,c):Filter(c.mat_filter or aux.TRUE,c,tp)
	aux.GCheckAdditional=cm.tg1f2(c)
	local res=mg:CheckSubGroup(cm.tg1f3,1,#mg,tp,c)
	aux.GCheckAdditional=nil
	return res
end
function cm.tg1f2(c)
	return  function(g,ec)
		if ec then
			return (not aux.RGCheckAdditional or aux.RGCheckAdditional(g,ec)) and g:GetSum(Card.GetLeftScale)-ec:GetLeftScale()<10
		else
			return not aux.RGCheckAdditional or aux.RGCheckAdditional(g)
		end
	end
end
function cm.tg1f3(g,tp,c)
	return g:CheckWithSumGreater(Card.GetLeftScale,10) and Duel.GetMZoneCount(tp,g,tp)>0 and (not c.mat_group_check or c.mat_group_check(g,tp))
		and (not aux.RCheckAdditional or aux.RCheckAdditional(tp,g,c))
end
function cm.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg=Duel.GetRitualMaterial(tp):Filter(Card.IsType,nil,TYPE_PENDULUM)
		return Duel.IsExistingMatchingCard(cm.tg1f1,tp,LOCATION_HAND+LOCATION_PZONE,0,1,nil,e,tp,mg)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_PZONE)
end
function cm.op1(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	local mg=Duel.GetRitualMaterial(tp):Filter(Card.IsType,nil,TYPE_PENDULUM)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(cm.tg1f1),tp,LOCATION_HAND+LOCATION_PZONE,0,1,1,nil,e,tp,mg):GetFirst()
	if tc then
		mg=mg:Filter(Card.IsCanBeRitualMaterial,tc,tc):Filter(tc.mat_filter or aux.TRUE,tc,tp)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		aux.GCheckAdditional=cm.tg1f2(c)
		mg=mg:SelectSubGroup(tp,cm.tg1f3,true,1,#mg,tp,tc)
		aux.GCheckAdditional=nil
		if not mg then goto cancel end
		tc:SetMaterial(mg)
		Duel.ReleaseRitualMaterial(mg)
		Duel.BreakEffect()
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
--e2
function cm.con2f1(c,tp)
	return c:IsReason(REASON_BATTLE+REASON_EFFECT) and c:GetPreviousCodeOnField()==m+1
		and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
end
function cm.con2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(cm.con2f1,1,nil,tp)
end
function cm.op2(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetCountLimit(1)
	e1:SetLabel(Duel.GetCurrentPhase()==PHASE_STANDBY and Duel.GetTurnPlayer()==tp and 4 or 3)
	e1:SetCondition(cm.op2con1)
	e1:SetOperation(cm.op2op1)
	e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,Duel.GetCurrentPhase()==PHASE_STANDBY and Duel.GetTurnPlayer()==tp and 4 or 3)
	Duel.RegisterEffect(e1,tp)
end
function cm.op2con1f1(c)
	return c:IsCode(m+1,m) and c:IsFaceup() and c:IsAbleToHand()
end
function cm.op2con1(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()==tp
end
function cm.op2op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabel()
	c:SetHint(CHINT_TURN,ct)
	if ct-1==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(cm.op2con1f1),tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,nil):SelectSubGroup(tp,aux.dncheck,false,2,2)
		if g:GetCount()~=0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
	e:SetLabel(ct-1)
end
