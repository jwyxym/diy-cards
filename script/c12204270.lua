--缚灵蛛王
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.filter1,2,99)
		c:EnableReviveLimit()
		-- ①：这张卡特殊召唤 或 这张卡所连接区有怪兽特殊召唤（同一套处理，登记两遍时点；两个分支共用一个卡名1回合1次额度）
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetCategory(CATEGORY_DESTROY)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
		e1:SetProperty(EFFECT_FLAG_DELAY)
		e1:SetCode(EVENT_SPSUMMON_SUCCESS)
		e1:SetCountLimit(1,id)
		e1:SetTarget(s.cl_destg)
		e1:SetOperation(s.cl_desop)
		c:RegisterEffect(e1)
		local e1b=e1:Clone()
		e1b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e1b:SetRange(LOCATION_MZONE)
		e1b:SetCondition(s.cl_lkcon)
		c:RegisterEffect(e1b)
		-- ②：对方不能对应这张卡及这张卡所连接区怪兽的效果发动把魔法·陷阱卡的效果发动
		-- 连接端判定放在 EVENT_CHAINING 的处理阶段（此时连锁信息可用），并以场上/离场前位置兜底
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_CHAINING)
		e2:SetRange(LOCATION_MZONE)
		e2:SetCondition(s.cl_chaincon)
		e2:SetOperation(s.cl_chainop)
		c:RegisterEffect(e2)
		-- ③：魔法·陷阱卡的效果发动的场合，从自己墓地把1只「缚灵蛛」怪兽特殊召唤（无次数限制）
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(aux.Stringid(id,1))
		e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e3:SetProperty(EFFECT_FLAG_DELAY)
		e3:SetCode(EVENT_CHAINING)
		e3:SetRange(LOCATION_MZONE)
		e3:SetCondition(s.cl_con4)
		e3:SetTarget(s.cl_tg4)
		e3:SetOperation(s.cl_op4)
		c:RegisterEffect(e3)
end
function s.filter1(c,e,tp)
	return c:IsLinkAttribute(ATTRIBUTE_EARTH)
end
function s.cl_matfilter(c)
	return c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_gyfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_destfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ct=Duel.GetMatchingGroupCount(s.cl_gyfilter,tp,LOCATION_GRAVE,0,nil)
		return ct>0 and Duel.IsExistingMatchingCard(s.cl_destfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,0)
end
function s.cl_desop(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetMatchingGroupCount(s.cl_gyfilter,tp,LOCATION_GRAVE,0,nil)
	if ct<=0 then return end
	local g=Duel.GetMatchingGroup(s.cl_destfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=g:Select(tp,1,math.min(ct,g:GetCount()),nil)
	if sg:GetCount()>0 then
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
function s.cl_lkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	if not tc then return false end
	return tc~=c and c:GetLinkedGroup():IsContains(tc)
end
function s.cl_islinkedmon(c,rc,ev)
	if rc==c then return true end
	if ev then
		local loc,seq,cp=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_SEQUENCE,CHAININFO_TRIGGERING_PLAYER)
		if loc and bit.band(loc,LOCATION_MZONE)~=0 and bit.extract(c:GetLinkedZone(cp),seq)~=0 then
			return true
		end
	end
	if rc:IsLocation(LOCATION_MZONE) then
		return c:GetLinkedGroup():IsContains(rc)
	end
	if rc:IsPreviousLocation(LOCATION_MZONE) then
		return bit.extract(c:GetLinkedZone(rc:GetPreviousControler()),rc:GetPreviousSequence())~=0
	end
	return false
end
function s.cl_chaincon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	return re:IsActiveType(TYPE_MONSTER)
end
function s.cl_chainop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	if not rc or not s.cl_islinkedmon(c,rc,ev) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(s.cl_actfilter)
	e1:SetReset(RESET_CHAIN)
	Duel.RegisterEffect(e1,tp)
end
function s.cl_actfilter(e,re,tp)
	if not re then return false end
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_sp_turn()
	s.cl_sp_turn_tbl=s.cl_sp_turn_tbl or {}
	return s.cl_sp_turn_tbl
end
function s.cl_filter4(c,e,tp)
	return c:IsSetCard(0xa09) and c:IsType(TYPE_MONSTER)
		and s.cl_sp_turn()[c:GetCode()]~=Duel.GetTurnCount()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.cl_con4(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_tg4(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_filter4),tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.cl_splimit4(e,c,tp,sumtp,sumpos)
	if not c then return false end
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT) and not c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_op4(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.cl_splimit4)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_filter4),tp,LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 and Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)>0 then
		local tc=sg:GetFirst()
		s.cl_sp_turn()[tc:GetCode()]=Duel.GetTurnCount()
	end
end
function s.cl_matfilter(c)
	return c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_gyfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_destfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ct=Duel.GetMatchingGroupCount(s.cl_gyfilter,tp,LOCATION_GRAVE,0,nil)
		return ct>0 and Duel.IsExistingMatchingCard(s.cl_destfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,0)
end
function s.cl_desop(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetMatchingGroupCount(s.cl_gyfilter,tp,LOCATION_GRAVE,0,nil)
	if ct<=0 then return end
	local g=Duel.GetMatchingGroup(s.cl_destfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=g:Select(tp,1,math.min(ct,g:GetCount()),nil)
	if sg:GetCount()>0 then
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
function s.cl_lkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	if not tc then return false end
	return tc~=c and c:GetLinkedGroup():IsContains(tc)
end
function s.cl_islinkedmon(c,rc,ev)
	if rc==c then return true end
	if ev then
		local loc,seq,cp=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_SEQUENCE,CHAININFO_TRIGGERING_PLAYER)
		if loc and bit.band(loc,LOCATION_MZONE)~=0 and bit.extract(c:GetLinkedZone(cp),seq)~=0 then
			return true
		end
	end
	if rc:IsLocation(LOCATION_MZONE) then
		return c:GetLinkedGroup():IsContains(rc)
	end
	if rc:IsPreviousLocation(LOCATION_MZONE) then
		return bit.extract(c:GetLinkedZone(rc:GetPreviousControler()),rc:GetPreviousSequence())~=0
	end
	return false
end
function s.cl_chaincon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	return re:IsActiveType(TYPE_MONSTER)
end
function s.cl_chainop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	if not rc or not s.cl_islinkedmon(c,rc,ev) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(s.cl_actfilter)
	e1:SetReset(RESET_CHAIN)
	Duel.RegisterEffect(e1,tp)
end
function s.cl_actfilter(e,re,tp)
	if not re then return false end
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_sp_turn()
	s.cl_sp_turn_tbl=s.cl_sp_turn_tbl or {}
	return s.cl_sp_turn_tbl
end
function s.cl_filter4(c,e,tp)
	return c:IsSetCard(0xa09) and c:IsType(TYPE_MONSTER)
		and s.cl_sp_turn()[c:GetCode()]~=Duel.GetTurnCount()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.cl_con4(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_tg4(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_filter4),tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.cl_splimit4(e,c,tp,sumtp,sumpos)
	if not c then return false end
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT) and not c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_op4(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.cl_splimit4)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_filter4),tp,LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 and Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)>0 then
		local tc=sg:GetFirst()
		s.cl_sp_turn()[tc:GetCode()]=Duel.GetTurnCount()
	end
end
function s.cl_matfilter(c)
	return c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_gyfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_destfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ct=Duel.GetMatchingGroupCount(s.cl_gyfilter,tp,LOCATION_GRAVE,0,nil)
		return ct>0 and Duel.IsExistingMatchingCard(s.cl_destfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,0)
end
function s.cl_desop(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetMatchingGroupCount(s.cl_gyfilter,tp,LOCATION_GRAVE,0,nil)
	if ct<=0 then return end
	local g=Duel.GetMatchingGroup(s.cl_destfilter,tp,LOCATION_SZONE+LOCATION_FZONE,LOCATION_SZONE+LOCATION_FZONE,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=g:Select(tp,1,math.min(ct,g:GetCount()),nil)
	if sg:GetCount()>0 then
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
function s.cl_lkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	if not tc then return false end
	return tc~=c and c:GetLinkedGroup():IsContains(tc)
end
function s.cl_islinkedmon(c,rc,ev)
	if rc==c then return true end
	if ev then
		local loc,seq,cp=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_SEQUENCE,CHAININFO_TRIGGERING_PLAYER)
		if loc and bit.band(loc,LOCATION_MZONE)~=0 and bit.extract(c:GetLinkedZone(cp),seq)~=0 then
			return true
		end
	end
	if rc:IsLocation(LOCATION_MZONE) then
		return c:GetLinkedGroup():IsContains(rc)
	end
	if rc:IsPreviousLocation(LOCATION_MZONE) then
		return bit.extract(c:GetLinkedZone(rc:GetPreviousControler()),rc:GetPreviousSequence())~=0
	end
	return false
end
function s.cl_chaincon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	return re:IsActiveType(TYPE_MONSTER)
end
function s.cl_chainop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	if not rc or not s.cl_islinkedmon(c,rc,ev) then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(s.cl_actfilter)
	e1:SetReset(RESET_CHAIN)
	Duel.RegisterEffect(e1,tp)
end
function s.cl_actfilter(e,re,tp)
	if not re then return false end
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_sp_turn()
	s.cl_sp_turn_tbl=s.cl_sp_turn_tbl or {}
	return s.cl_sp_turn_tbl
end
function s.cl_filter4(c,e,tp)
	return c:IsSetCard(0xa09) and c:IsType(TYPE_MONSTER)
		and s.cl_sp_turn()[c:GetCode()]~=Duel.GetTurnCount()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
function s.cl_con4(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function s.cl_tg4(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.cl_filter4),tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.cl_splimit4(e,c,tp,sumtp,sumpos)
	if not c then return false end
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT) and not c:IsAttribute(ATTRIBUTE_EARTH)
end
function s.cl_op4(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.cl_splimit4)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.cl_filter4),tp,LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	if sg:GetCount()>0 and Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)>0 then
		local tc=sg:GetFirst()
		s.cl_sp_turn()[tc:GetCode()]=Duel.GetTurnCount()
	end
end
