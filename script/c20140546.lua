--矛枪龙之影灵衣
local s,id,o=GetID()
s.hand_effect_cache={}
s.copy_ctx={}
s.copy_meta={}
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.EnablePendulumAttribute(c)
	--不能特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.ritlimit)
	c:RegisterEffect(e0)
	--灵摆效果：对方发动卡的效果时仪式召唤
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.pendcon)
	e1:SetTarget(s.pendtg)
	e1:SetOperation(s.pendop)
	c:RegisterEffect(e1)
	--①：复制墓地·除外状态的影灵衣怪兽的手卡丢弃效果
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetHintTiming(0,TIMING_MAIN_END+TIMINGS_CHECK_MONSTER)
	e2:SetCondition(s.maincon)
	e2:SetCost(s.copycost)
	e2:SetTarget(s.copytg)
	e2:SetOperation(s.copyop)
	c:RegisterEffect(e2)
	--②：对方召唤·特殊召唤时特殊召唤影灵衣怪兽
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.sumcon)
	e3:SetTarget(s.sumtg)
	e3:SetOperation(s.sumop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
function s.mat_filter(c)
	return not c:IsLevel(10)
end
function s.pendcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp and re~=nil
end
function s.ritfilter(c,e,tp)
	return c:IsSetCard(0xb4) and c:IsType(TYPE_RITUAL)
		and (c:IsLocation(LOCATION_HAND) or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup()))
end
function s.pendretfilter(c)
	return c:IsSetCard(0xb4) and c:IsType(TYPE_MONSTER)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.pendtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg1=Duel.GetRitualMaterial(tp)
		local mg2=Duel.GetMatchingGroup(s.pendretfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		return Duel.IsExistingMatchingCard(aux.RitualUltimateFilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1
			,nil,s.ritfilter,e,tp,mg1,mg2,Card.GetLevel,"Equal")
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.pendop(e,tp,eg,ep,ev,re,r,rp)
	::select_start::
	local mg1=Duel.GetRitualMaterial(tp)
	local mg2=Duel.GetMatchingGroup(s.pendretfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tg=Duel.SelectMatchingCard(tp,aux.RitualUltimateFilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,1
		,nil,s.ritfilter,e,tp,mg1,mg2,Card.GetLevel,"Equal")
	local tc=tg:GetFirst()
	if not tc then return end
	mg1=mg1:Filter(Card.IsCanBeRitualMaterial,tc,tc)
	mg1:Merge(mg2)
	local mg=mg1
	if tc.mat_filter then
		mg=mg:Filter(tc.mat_filter,tc,tp)
	else
		mg:RemoveCard(tc)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local lv=Card.GetLevel(tc)
	aux.GCheckAdditional=aux.RitualCheckAdditional(tc,lv,"Equal")
	local mat=mg:SelectSubGroup(tp,aux.RitualCheck,true,1,lv,tp,tc,lv,"Equal")
	aux.GCheckAdditional=nil
	if not mat then goto select_start end
	local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE+LOCATION_REMOVED)
	local mat1=mat-mat2
	tc:SetMaterial(mat)
	if mat2:GetCount()>0 then Duel.HintSelection(mat2) end
	if mat1:GetCount()>0 then Duel.ReleaseRitualMaterial(mat1) end
	if mat2:GetCount()>0 then
		Duel.SendtoDeck(mat2,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
	end
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
	tc:CompleteProcedure()
end
function s.maincon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsMainPhase()
end
function s.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
function s.cost_discards_self(cost)
	if not cost then return false end
	local ok,dump=pcall(string.dump,cost)
	if not ok or type(dump)~="string" then return false end
	return dump:find("SendtoGrave",1,true)~=nil
		and dump:find("REASON_DISCARD",1,true)~=nil
		and dump:find("GetHandler",1,true)~=nil
end
function s.probe_self_discard(te,tc)
	local cost=te:GetCost()
	if not cost then return false end
	local names={"SelectMatchingCard","SelectTarget","SelectReleaseGroupEx","SelectReleaseGroup","SelectTribute","SelectYesNo","SelectOption","SelectPosition","SelectSequence","SelectPlace","SelectField","SelectCard","Remove","Release","SendtoHand","SendtoDeck","Destroy","SpecialSummon","DiscardHand","ChangePosition","Hint","HintSelection","SendtoGrave"}
	local old={}
	for _,n in ipairs(names) do old[n]=Duel[n] end
	local rec=false
	local function empty_group() return Group.CreateGroup() end
	Duel.SelectMatchingCard=empty_group
	Duel.SelectTarget=empty_group
	Duel.SelectReleaseGroupEx=empty_group
	Duel.SelectReleaseGroup=empty_group
	Duel.SelectTribute=empty_group
	Duel.SelectCard=empty_group
	Duel.SelectYesNo=function() return false end
	Duel.SelectOption=function() return 0 end
	Duel.SelectPosition=function() return 0 end
	Duel.SelectSequence=function() return 0 end
	Duel.SelectPlace=function() return 0 end
	Duel.SelectField=function() return 0 end
	Duel.Remove=function() return 0 end
	Duel.Release=function() return 0 end
	Duel.SendtoHand=function() return 0 end
	Duel.SendtoDeck=function() return 0 end
	Duel.Destroy=function() return 0 end
	Duel.SpecialSummon=function() return 0 end
	Duel.DiscardHand=function() return 0 end
	Duel.ChangePosition=function() return 0 end
	Duel.Hint=function() end
	Duel.HintSelection=function() end
	Duel.SendtoGrave=function(g,reason)
		if bit.band(reason,REASON_DISCARD)~=0 then
			if g==tc or (g and g.IsContains and g:IsContains(tc)) then rec=true end
		end
		return 0
	end
	local ok=pcall(cost,te,0,nil,nil,nil,nil,0,0,1)
	for _,n in ipairs(names) do Duel[n]=old[n] end
	if ok then return rec end
	return s.cost_discards_self(cost)
end
function s.get_hand_effects(tc)
	local code=tc:GetOriginalCode()
	if s.hand_effect_cache[code] then return s.hand_effect_cache[code] end
	local old=Card.RegisterEffect
	local cap={}
	Card.RegisterEffect=function(card,eff)
		old(card,eff)
		if card==tc then cap[#cap+1]=eff end
	end
	local ok=pcall(function() tc:CopyEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD,1) end)
	Card.RegisterEffect=old
	local res={}
	if ok then
		for _,te in ipairs(cap) do
			if te:GetOperation() and bit.band(te:GetRange(),LOCATION_HAND)~=0
				and te:IsHasType(EFFECT_TYPE_IGNITION+EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_TRIGGER_F
					+EFFECT_TYPE_QUICK_O+EFFECT_TYPE_QUICK_F+EFFECT_TYPE_FLIP)
				and s.probe_self_discard(te,tc) then
				local meta={
					condition=te:GetCondition(),
					target=te:GetTarget(),
					operation=te:GetOperation(),
					description=te:GetDescription(),
					property=te:GetProperty(),
					label=te:GetLabel(),
					label_object=te:GetLabelObject()
				}
				if not s.has_same_effect(res,meta) then res[#res+1]=meta end
			end
			te:Reset()
		end
	else
		for _,te in ipairs(cap) do te:Reset() end
	end
	s.hand_effect_cache[code]=res
	return res
end
function s.copyfilter(c)
	local ctx=s.copy_ctx
	if not (c:IsSetCard(0xb4) and c:IsType(TYPE_MONSTER) and c:GetLevel()>0 and c:GetLevel()<=9
		and c:IsControler(ctx.tp)) then return false end
	if c:IsLocation(LOCATION_MZONE) then
		if not c:IsFaceup() then return false end
	elseif c:IsLocation(LOCATION_GRAVE) then
	elseif c:IsLocation(LOCATION_REMOVED) then
		if not c:IsFaceup() then return false end
	else
		return false
	end
	for _,meta in ipairs(s.get_hand_effects(c)) do
		if s.can_apply(meta,ctx.e,ctx.tp,ctx.eg,ctx.ep,ctx.ev,ctx.re,ctx.r,ctx.rp) then return true end
	end
	return false
end
function s.copytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	s.copy_ctx={e=e,tp=tp,eg=eg,ep=ep,ev=ev,re=re,r=r,rp=rp}
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.copyfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.copyfilter,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.copyfilter,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	local meta
	for _,m in ipairs(s.get_hand_effects(tc)) do
		if s.can_apply(m,e,tp,eg,ep,ev,re,r,rp) then
			meta=m
			break
		end
	end
	if not meta then return end
	s.copy_meta[e]=meta
	e:SetProperty(meta.property)
	e:SetLabel(meta.label)
	e:SetLabelObject(meta.label_object)
	e:SetCostCheck(true)
	Duel.ClearTargetCard()
	if meta.target then meta.target(e,tp,eg,ep,ev,re,r,rp,1) end
end
function s.copyop(e,tp,eg,ep,ev,re,r,rp)
	local meta=s.copy_meta[e]
	if not meta or not meta.operation then return end
	s.copy_meta[e]=nil
	e:SetProperty(meta.property)
	e:SetLabel(meta.label)
	e:SetLabelObject(meta.label_object)
	meta.operation(e,tp,eg,ep,ev,re,r,rp)
end
function s.can_apply(meta,e,tp,eg,ep,ev,re,r,rp)
	local prop=e:GetProperty()
	local lab,labo=e:GetLabel(),e:GetLabelObject()
	local ck=e:IsCostChecked()
	e:SetProperty(meta.property)
	e:SetLabel(meta.label)
	e:SetLabelObject(meta.label_object)
	e:SetCostCheck(true)
	local ok=true
	if meta.condition then
		local res,val=pcall(meta.condition,e,tp,eg,ep,ev,re,r,rp)
		ok=res and val and true or false
	end
	if ok and meta.target then
		local res,val=pcall(meta.target,e,tp,eg,ep,ev,re,r,rp,0)
		ok=res and val and true or false
	end
	e:SetProperty(prop)
	e:SetLabel(lab)
	e:SetLabelObject(labo)
	e:SetCostCheck(ck)
	return ok
end
function s.has_same_effect(res,meta)
	for _,ef in ipairs(res) do
		if ef.target==meta.target and ef.operation==meta.operation and ef.description==meta.description then
			return true
		end
	end
	return false
end
function s.apply_effect(meta,e,tp,eg,ep,ev,re,r,rp)
	if not meta.operation then return end
	local prop=e:GetProperty()
	local lab,labo=e:GetLabel(),e:GetLabelObject()
	local ck=e:IsCostChecked()
	e:SetProperty(meta.property)
	e:SetLabel(meta.label)
	e:SetLabelObject(meta.label_object)
	e:SetCostCheck(true)
	if meta.target and not meta.target(e,tp,eg,ep,ev,re,r,rp,0) then
		e:SetProperty(prop)
		e:SetLabel(lab)
		e:SetLabelObject(labo)
		e:SetCostCheck(ck)
		return
	end
	Duel.BreakEffect()
	if meta.target then meta.target(e,tp,eg,ep,ev,re,r,rp,1) end
	meta.operation(e,tp,eg,ep,ev,re,r,rp)
	e:SetProperty(prop)
	e:SetLabel(lab)
	e:SetLabelObject(labo)
	e:SetCostCheck(ck)
end
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,nil,1-tp)
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xb4) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)==0 then return end
	if Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSITION)
		local sg=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		if sg:GetCount()>0 then
			Duel.HintSelection(sg)
			Duel.ChangePosition(sg,POS_FACEDOWN_DEFENSE)
		end
	end
end
function s.setfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
