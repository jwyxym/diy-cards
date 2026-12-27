--熔魂Ω·破晓猎刀
local s,id,o=GetID()
function s.initial_effect(c)
	s.AddXyzProcedure(c,s.matfilter,1,3,nil,nil)
	c:EnableReviveLimit()
local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.tgcon)
	e1:SetCost(s.tgcost)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.setcon2)
	e2:SetOperation(s.setop2)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_SPSUMMON_COST)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCost(s.spcost)
	e3:SetOperation(s.spcop)
	c:RegisterEffect(e3)
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
function s.counterfilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA)
end
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end

function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetOverlayCount()>0 end
	local ct=c:GetOverlayCount()
	e:SetLabel(ct)
	local g=c:GetOverlayGroup()
	Duel.SendtoGrave(g,REASON_COST)
end
function s.fcheck(c)
	return c:IsCode(61100560) and not c:IsForbidden()
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ct=c:GetOverlayCount()
	if chk==0 then return Duel.IsExistingMatchingCard(s.fcheck,tp,LOCATION_DECK,0,1,nil)
		and Duel.IsPlayerCanDraw(tp,ct) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(ct)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end

function s.indcon(e)
	return e:GetHandler():GetCounter(0x157c)>0
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabel()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local g=Duel.SelectMatchingCard(tp,s.fcheck,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
	if fc then
		Duel.SendtoGrave(fc,REASON_RULE)
	end
	if Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_FZONE)
		e1:SetCondition(s.indcon)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e2:SetValue(1)
		tc:RegisterEffect(e2)
	end
	Duel.Draw(tp,ct,REASON_EFFECT)
end
function s.setcon2(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return Duel.GetFlagEffect(tp,rc:GetCode())==0 and rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL)
		 and rc:GetType()==TYPE_SPELL+TYPE_QUICKPLAY and rc:IsSetCard(0x3572)  and rc:IsRelateToEffect(re) and rc:IsCanTurnSet() and rc:IsStatus(STATUS_LEAVE_CONFIRMED)
end
function s.setop2(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if Duel.IsCanRemoveCounter(tp,LOCATION_ONFIELD,0,0x157c,1,REASON_COST) and Duel.SelectEffectYesNo(tp,rc,aux.Stringid(id,1)) then
		Duel.RemoveCounter(tp,LOCATION_ONFIELD,0,0x157c,1,REASON_COST)
		rc:CancelToGrave()
		Duel.SendtoHand(rc,nil,REASON_EFFECT)
		Duel.RegisterFlagEffect(tp,rc:GetCode(),RESET_PHASE+PHASE_END,0,1)
	end
end
function s.spcost(e,c,tp)
	return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
end
function s.spcop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	Duel.RegisterEffect(e1,tp)

end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsLocation(LOCATION_EXTRA)
end
function s.matfilter(c)
	return c:IsType(TYPE_MONSTER) or c:IsType(TYPE_QUICKPLAY)
end

function s.AddXyzProcedure(c,f,lv,ct,alterf,alterdesc,maxct,alterop)
	if not maxct then maxct=ct end
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(1165)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetCondition(s.XyzCondition(f,lv,ct,maxct,alterf,alterdesc,alterop))
	e1:SetTarget(s.XyzTarget(f,lv,ct,maxct,alterf,alterdesc,alterop))
	e1:SetOperation(s.XyzOperation(f,lv,ct,maxct,alterf,alterdesc,alterop))
	e1:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e1)
end

function s.XyzCondition(f,lv,minct,maxct,alterf,alterdesc,alterop)
	return function(e,c,og,min,max)
		if c==nil then return true end
		if c:IsType(TYPE_PENDULUM) and c:IsFaceup() then return false end
		local tp=c:GetControler()
		local mg=nil
		if og then
			mg=og
		else
			mg=Duel.GetFieldGroup(tp,LOCATION_MZONE+LOCATION_HAND,0)
		end
		if alterf and (not min or min<=1) then
			if mg:IsExists(Auxiliary.XyzAlterFilter,1,nil,alterf,c,e,tp,alterop) then
				return true
			end
		end
		local minc=minct
		local maxc=maxct
		if min then
			if min>minc then minc=min end
			if max<maxc then maxc=max end
		end
		if minct>=3 and mg:IsExists(Auxiliary.Xyz2XMaterialEffectFilter,1,nil,c,lv,f,tp) then
			return Auxiliary.CheckXyz2XMaterial(c,f,lv,minc,maxc,mg)
		else
			if minc>maxc then return false end
			local g1=mg:Filter(function(c) return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:GetLevel()==lv end,nil)
			local g2=mg:Filter(function(c) return c:IsLocation(LOCATION_HAND) and c:IsType(TYPE_QUICKPLAY) end,nil)
			local resg=g1:Clone()
			resg:Merge(g2)
			resg=resg:Filter(f,nil)
			local mustg=Duel.GetMustMaterial(tp,EFFECT_MUST_BE_XMATERIAL)
			if #mustg>0 then
				if not resg:Includes(mustg) then return false end
				if #mustg>maxc then return false end
				minc=math.max(minc,#mustg)
			end
			return #resg>=minc
		end
	end
end

function s.XyzTarget(f,lv,minct,maxct,alterf,alterdesc,alterop)
	return function(e,tp,eg,ep,ev,re,r,rp,chk,c,og,min,max)
		if og and not min then
			return true
		end
		local minc=minct
		local maxc=maxct
		if min then
			if min>minc then minc=min end
			if max<maxc then maxc=max end
		end
		local b1=true
		local b2=false
		local altg=nil
		local mg=nil
		if og then
			mg=og
		else
			mg=Duel.GetFieldGroup(tp,LOCATION_MZONE+LOCATION_HAND,0)
		end
		if alterf and (not min or min<=1) then
			altg=mg:Filter(Auxiliary.XyzAlterFilter,nil,alterf,c,e,tp,alterop)
			if minct>=3 and mg:IsExists(Auxiliary.Xyz2XMaterialEffectFilter,1,nil,c,lv,f,tp) then
				b1=Auxiliary.CheckXyz2XMaterial(c,f,lv,minc,maxc,mg)
			else
				local g1=mg:Filter(function(c) return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:GetLevel()==lv end,nil)
				local g2=mg:Filter(function(c) return c:IsLocation(LOCATION_HAND) and c:IsType(TYPE_QUICKPLAY) end,nil)
				local resg=g1:Clone()
				resg:Merge(g2)
				resg=resg:Filter(f,nil)
				b1=#resg>=minc
			end
			b2=#altg>0
		end
		local g=nil
		if b2 and (not b1 or Duel.SelectYesNo(tp,alterdesc)) then
			e:SetLabel(1)
			local cancel=Duel.IsSummonCancelable()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
			local tc=altg:SelectUnselect(nil,tp,false,cancel,1,1)
			if tc then
				g=Group.FromCards(tc)
				if alterop then alterop(e,tp,1,tc) end
			end
		else
			e:SetLabel(0)
			if minct>=3 and mg:IsExists(Auxiliary.Xyz2XMaterialEffectFilter,1,nil,c,lv,f,tp) then
				mg=mg:Filter(Auxiliary.Xyz2XMaterialFilter,nil,c,lv,f)
				local cancel=Duel.IsSummonCancelable()
				local sg=Duel.GetMustMaterial(tp,EFFECT_MUST_BE_XMATERIAL)
				Duel.SetSelectedCard(sg)
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
				Auxiliary.GCheckAdditional=Auxiliary.TuneMagicianCheckAdditionalX(EFFECT_TUNE_MAGICIAN_X)
				g=mg:SelectSubGroup(tp,Auxiliary.Xyz2XMaterialGoal,cancel,2,maxc,tp,c,minc)
				Auxiliary.GCheckAdditional=nil
			else
				local g1=mg:Filter(function(c) return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:GetLevel()==lv end,nil)
				local g2=mg:Filter(function(c) return c:IsLocation(LOCATION_HAND) and c:IsType(TYPE_QUICKPLAY) end,nil)
				local resg=g1:Clone()
				resg:Merge(g2)
				resg=resg:Filter(f,nil)
				local cancel=Duel.IsSummonCancelable()
				local mustg=Duel.GetMustMaterial(tp,EFFECT_MUST_BE_XMATERIAL)
				Duel.SetSelectedCard(mustg)
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
				g=resg:SelectSubGroup(tp,aux.TRUE,cancel,minc,maxc)
			end
		end
		if g then
			g:KeepAlive()
			e:SetLabelObject(g)
			return true
		else return false end
	end
end

function s.XyzOperation(f,lv,minct,maxct,alterf,alterdesc,alterop)
	return function(e,tp,eg,ep,ev,re,r,rp,c,og,min,max)
		if og and not min then
			Auxiliary.Xyz2XMaterialOperation(tp,og,c,minct,maxct)
			local sg=Group.CreateGroup()
			local tc=og:GetFirst()
			while tc do
				local sg1=tc:GetOverlayGroup()
				sg:Merge(sg1)
				tc=og:GetNext()
			end
			Duel.SendtoGrave(sg,REASON_RULE)
			c:SetMaterial(og)
			Duel.Overlay(c,og)
		else
			local mg=e:GetLabelObject()
			if e:GetLabel()==1 then
				local mg2=mg:GetFirst():GetOverlayGroup()
				if mg2:GetCount()~=0 then
					Duel.Overlay(c,mg2)
				end
			else
				Auxiliary.Xyz2XMaterialOperation(tp,mg,c,minct,maxct)
				local sg=Group.CreateGroup()
				local tc=mg:GetFirst()
				while tc do
					local sg1=tc:GetOverlayGroup()
					sg:Merge(sg1)
					tc=mg:GetNext()
				end
				Duel.SendtoGrave(sg,REASON_RULE)
			end
			c:SetMaterial(mg)
			Duel.Overlay(c,mg)
			mg:DeleteGroup()
		end
	end
end
