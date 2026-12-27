--三尾的初枝·穗绫
local s,id,o=GetID()
local SET_TANGZI=0xe94
function s.initial_effect(c)
	--规则上也当作「棠姊」卡
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(SET_TANGZI)
	c:RegisterEffect(e0)
	--融合素材：地·炎属性的炎族·植物族怪兽3只
	aux.AddFusionProcFunRep(c,s.matfilter,3,true)
	c:EnableReviveLimit()
	--spsummon condition
	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_SINGLE)
	e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0b:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0b:SetValue(aux.fuslimit)
	c:RegisterEffect(e0b)
	--①：融合召唤的场合，从卡组把1张「棠姊」卡加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--②：这张卡在怪兽区域·魔法与陷阱区域存在，对方把怪兽特殊召唤的场合，把手卡1只「棠姊」怪兽丢弃才能发动，适用丢弃的怪兽的①效果
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.sp2con)
	e2:SetCost(s.sp2cost)
	e2:SetTarget(s.sp2tg)
	e2:SetOperation(s.sp2op)
	c:RegisterEffect(e2)
	--③：代替破坏，从墓地特殊召唤
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e3:SetTarget(s.reptg)
	e3:SetOperation(s.desrepop)
	c:RegisterEffect(e3)
end
function s.matfilter(c)
	return c:IsAttribute(ATTRIBUTE_EARTH+ATTRIBUTE_FIRE) and (c:IsRace(RACE_PYRO) or c:IsRace(RACE_PLANT))
end
--①
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.thfilter(c)
	return c:IsSetCard(SET_TANGZI) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
--②：对方把怪兽特殊召唤的场合，丢弃手卡1只「棠姊」怪兽，适用其①效果
function s.disfilter(c)
	return c:IsSetCard(SET_TANGZI) and c:IsType(TYPE_MONSTER) and c:IsDiscardable()
		and s.codeop[c:GetCode()]~=nil
end
function s.sp2con(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsFaceup() and not c:IsDisabled()) then return false end
	return eg:IsExists(function(mc) return mc:IsControler(1-tp) and mc:IsType(TYPE_MONSTER) end,1,nil)
end
function s.sp2cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local g=Duel.SelectMatchingCard(tp,s.disfilter,tp,LOCATION_HAND,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	e:SetLabel(tc:GetCode())
	Duel.SendtoGrave(tc,REASON_COST+REASON_DISCARD)
end
function s.sp2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.sp2op(e,tp,eg,ep,ev,re,r,rp)
	local op=s.codeop[e:GetLabel()]
	if not op then return end
	Duel.Hint(HINT_CARD,tp,id)
	op(e,tp,eg,ep,ev,re,r,rp)
	Duel.RaiseEvent(e:GetHandler(),EVENT_CUSTOM+41601145,e,REASON_EFFECT,tp,tp,0)
end
--②：丢弃怪兽的①效果（各卡处理内容）
--出云 41601100
function s.op_chuyun(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,TYPE_MONSTER)
	if g:GetCount()==0 then return end
	local ct=Duel.Destroy(g,REASON_EFFECT)
	if ct>=3 then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local sg=Duel.GetMatchingGroup(s.gspfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if sg:GetCount()==0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(41601100,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tg=sg:Select(tp,1,1,nil)
	if tg:GetCount()>0 then
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	end
end
--雷 41601105
function s.op_lei(e,tp,eg,ep,ev,re,r,rp)
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if sg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	Duel.HintSelection(Group.FromCards(tc))
	if Duel.Destroy(tc,REASON_EFFECT)>0 then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local gg=Duel.GetMatchingGroup(s.gspfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if gg:GetCount()==0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(41601105,2)) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tg=gg:Select(tp,1,1,nil)
	if tg:GetCount()>0 then
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	end
end
--鬼灯丸 41601115
function s.tzfilter(c)
	return c:IsSetCard(SET_TANGZI)
end
function s.op_guidenwan(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.tzfilter,tp,LOCATION_DECK,0,1,nil) then return end
	if not Duel.IsExistingMatchingCard(s.tzfilter,tp,LOCATION_HAND,0,1,nil) then return end
	if not Duel.IsExistingMatchingCard(s.tzfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then return end
	local dg=Group.CreateGroup()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	dg:Merge(Duel.SelectMatchingCard(tp,s.tzfilter,tp,LOCATION_DECK,0,1,1,nil))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	dg:Merge(Duel.SelectMatchingCard(tp,s.tzfilter,tp,LOCATION_HAND,0,1,1,nil))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	dg:Merge(Duel.SelectMatchingCard(tp,s.tzfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil))
	if dg:GetCount()>0 then
		Duel.HintSelection(dg)
		Duel.Destroy(dg,REASON_EFFECT)
	end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local sg=Duel.GetMatchingGroup(s.gspfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if sg:GetCount()==0 then return end
	if not Duel.SelectYesNo(tp,aux.Stringid(41601115,2)) then return end
	Duel.BreakEffect()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tg=sg:Select(tp,1,1,nil)
	if tg:GetCount()>0 then
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	end
end
--绿霞 41601120
function s.mttg(e,c)
	return c:IsFaceup() and c:IsLocation(LOCATION_SZONE) and (c:GetOriginalType()&TYPE_MONSTER~=0)
end
function s.mtval(e,c)
	return c~=nil and c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO)
end
function s.extrafus(e,tp)
	local me=Effect.CreateEffect(e:GetHandler())
	me:SetType(EFFECT_TYPE_FIELD)
	me:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	me:SetTargetRange(LOCATION_SZONE,0)
	me:SetTarget(s.mttg)
	me:SetValue(s.mtval)
	Duel.RegisterEffect(me,tp)
	return me
end
function s.fusfilter(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
function s.filter2(c,e)
	return not c:IsImmuneToEffect(e)
end
function s.szmon(c)
	return c:IsFaceup() and c:IsLocation(LOCATION_SZONE) and (c:GetOriginalType()&TYPE_MONSTER~=0)
end
function s.asmonster(tp)
	local es={}
	local g=Duel.GetMatchingGroup(s.szmon,tp,LOCATION_SZONE,0,nil)
	for tc in aux.Next(g) do
		local ef=Effect.CreateEffect(tc)
		ef:SetType(EFFECT_TYPE_SINGLE)
		ef:SetCode(EFFECT_ADD_TYPE)
		ef:SetValue(TYPE_MONSTER)
		ef:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(ef)
		es[#es+1]=ef
	end
	return es
end
function s.resetall(es)
	for _,ef in ipairs(es) do ef:Reset() end
end
function s.op_lvxia(e,tp,eg,ep,ev,re,r,rp)
	local me=s.extrafus(e,tp)
	local es=s.asmonster(tp)
	local chkf=tp
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter2,nil,e)
	local sg=Duel.GetMatchingGroup(s.fusfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,chkf)
	if sg:GetCount()>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		if tc then
			local mat=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			if mat and mat:GetCount()>0 then
				tc:SetMaterial(mat)
				Duel.Destroy(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				Duel.BreakEffect()
				if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
					tc:CompleteProcedure()
				end
			end
		end
	end
	s.resetall(es)
	me:Reset()
end
--魅惑 41601125
function s.op_meihuo(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local f=function(c) return c:IsSetCard(SET_TANGZI) and c:IsType(TYPE_MONSTER) end
	local g=Duel.GetMatchingGroup(f,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local loc=tc:GetLocation()
	if not Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return end
	--当作永续魔法
	local e1=Effect.CreateEffect(tc)
	e1:SetCode(EFFECT_CHANGE_TYPE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
	e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
	tc:RegisterEffect(e1)
	--那个位置的效果适用
	if loc==LOCATION_HAND then
		local hf=function(c) return c:IsSetCard(SET_TANGZI) and c:IsAbleToHand() end
		if not Duel.IsExistingMatchingCard(hf,tp,LOCATION_DECK,0,1,nil) then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local hg=Duel.SelectMatchingCard(tp,hf,tp,LOCATION_DECK,0,1,1,nil)
		if hg:GetCount()>0 then
			Duel.SendtoHand(hg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,hg)
		end
	elseif loc==LOCATION_MZONE then
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
		local ef=function(c) return c:IsSetCard(SET_TANGZI) end
		if not Duel.IsExistingMatchingCard(ef,tp,LOCATION_EXTRA,0,1,nil) then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local ec=Duel.SelectMatchingCard(tp,ef,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
		if ec and Duel.MoveToField(ec,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
			local e2=Effect.CreateEffect(ec)
			e2:SetCode(EFFECT_CHANGE_TYPE)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e2:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			ec:RegisterEffect(e2)
		end
	end
end
--一尾 41601140
function s.op_yiwei(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local f=function(c) return c:IsSetCard(SET_TANGZI) and c:IsType(TYPE_MONSTER) and not c:IsForbidden() end
	local g=Duel.GetMatchingGroup(f,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	if not Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return end
	--当作永续魔法
	local e1=Effect.CreateEffect(tc)
	e1:SetCode(EFFECT_CHANGE_TYPE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
	e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
	tc:RegisterEffect(e1)
	--●炎属性：从卡组把1张「棠姊」卡加入手卡
	local hf=function(c) return c:IsSetCard(SET_TANGZI) and c:IsAbleToHand() end
	if tc:IsAttribute(ATTRIBUTE_FIRE) and Duel.IsExistingMatchingCard(hf,tp,LOCATION_DECK,0,1,nil) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local hg=Duel.SelectMatchingCard(tp,hf,tp,LOCATION_DECK,0,1,1,nil)
		if hg:GetCount()>0 then
			Duel.SendtoHand(hg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,hg)
		end
	end
	--●炎族：选场上1张卡破坏
	if tc:IsRace(RACE_PYRO) then
		local dg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if dg:GetCount()>0 then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local sg=dg:Select(tp,1,1,nil)
			if sg:GetCount()>0 then
				Duel.HintSelection(sg)
				Duel.Destroy(sg,REASON_EFFECT)
			end
		end
	end
end
s.codeop={
	[41601100]=s.op_chuyun,
	[41601105]=s.op_lei,
	[41601115]=s.op_guidenwan,
	[41601120]=s.op_lvxia,
	[41601125]=s.op_meihuo,
	[41601140]=s.op_yiwei,
}
--③
function s.gspfilter(c,e,tp)
	return c:IsSetCard(SET_TANGZI) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return not c:IsReason(REASON_REPLACE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.gspfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	return Duel.SelectEffectYesNo(tp,c,96)
end
function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.gspfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
