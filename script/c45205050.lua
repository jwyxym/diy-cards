--极星天 胡姬与穆宁
local s,id,o=GetID()
local SET_NORDIC_ASCENDANT=0x3042

-- ②：把这张卡当作2只怪兽作为同调素材使用。
--
-- 不使用 Lua hook（新内核已不再走 Duel.CheckSynchroMaterial 那条检查）。
-- 改用内核原生回调 EFFECT_SYNCHRO_MATERIAL_CUSTOM（「自定义同调手续」）：
--   内核的 check_tuner_material() 会查询调整怪兽身上的这个效果并回调 target/operation。
-- 官方「花札卫-月花见-」是用这张卡自己挂 SINGLE 效果实现的；这张卡通常不是调整怪兽，
-- 所以由它自己在场上时，给场上每只表侧怪兽挂上同样的 SINGLE 效果（变成调整时也自动适用）。
-- 素材判定/选择由本脚本按同调规则自行完成（等级合计、素材只数、位置数等）。
--
-- 需要2只以上调整怪兽（AddSynchroMixProcedure）的同调手续是纯 Lua 的 SynMix* 逻辑，
-- 不经过内核的 check_tuner_material，所以那一部分仍保留 SynMix 钩子（当作2只调整）。

if not s.synchro_overloaded then
	s.synchro_overloaded=true

	local old_mix_filter1 = Auxiliary.SynMixFilter1
	Auxiliary.SynMixFilter1 = function(c,f1,f2,f3,f4,minc,maxc,syncard,mg,smat,gc,mgchk,goalchk)
		if c:IsCode(id) and c:IsType(TYPE_TUNER) and not c:IsDisabled() and f2 then
			local f1_ok = (not f1 or f1(c, syncard))
			local f2_ok = f2(c, syncard, c)
			if f1_ok and f2_ok then
				if syncard:GetLevel()==6 and minc==0 then
					return true
				end
				local sg = Group.FromCards(c)
				local mg2 = mg:Clone()
				mg2:RemoveCard(c)
				local nontuner_mg = mg2:Filter(function(card) return not card:IsType(TYPE_TUNER) end, nil)
				local res = false
				if f3 then
					res = nontuner_mg:IsExists(Auxiliary.SynMixFilter3, 1, sg, f3, f4, minc, maxc, syncard, nontuner_mg, smat, c, c, gc, mgchk, goalchk)
				else
					res = nontuner_mg:IsExists(Auxiliary.SynMixFilter4, 1, sg, f4, minc, maxc, syncard, nontuner_mg, smat, c, c, nil, gc, mgchk, goalchk)
				end
				if res then return true end
			end
		end
		return old_mix_filter1(c,f1,f2,f3,f4,minc,maxc,syncard,mg,smat,gc,mgchk,goalchk)
	end

	local old_mix_target = Auxiliary.SynMixTarget
	Auxiliary.SynMixTarget = function(f1,f2,f3,f4,minct,maxct,gc)
		local orig_tg = old_mix_target(f1,f2,f3,f4,minct,maxct,gc)
		return function(e,tp,eg,ep,ev,re,r,rp,chk,c,smat,mg1,min,max)
			local mc = Duel.GetMatchingGroup(function(card)
				return card:IsFaceup() and card:IsCode(id) and card:IsType(TYPE_TUNER) and not card:IsDisabled() and card:IsCanBeSynchroMaterial(c)
			end,tp,LOCATION_MZONE,0,nil):GetFirst()
			if mc and f2 and (not f1 or f1(mc,c)) and f2(mc,c,mc) then
				if c:GetLevel()==6 and minct==0 then
					local g=Group.FromCards(mc)
					g:KeepAlive()
					e:SetLabelObject(g)
					return true
				end
				local mg
				if mg1 then mg=mg1:Filter(Card.IsCanBeSynchroMaterial,nil,c) else mg=Auxiliary.GetSynMaterials(tp,c) end
				local mg2=mg:Clone()
				mg2:RemoveCard(mc)
				local nontuner_mg = mg2:Filter(function(card) return not card:IsType(TYPE_TUNER) end, nil)
				local g4=Group.CreateGroup()
				local cg=nontuner_mg:Filter(Auxiliary.SynMixCheckRecursive,g4,tp,g4,nontuner_mg,0,minct,maxct,c,Group.FromCards(mc,mc),smat,gc,false,false,false)
				if #cg>0 then
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
					local c4=cg:SelectUnselect(Group.FromCards(mc),tp,true,false,minct,maxct)
					if c4 then
						local g=Group.FromCards(mc,c4)
						g:KeepAlive()
						e:SetLabelObject(g)
						return true
					end
				end
			end
			return orig_tg(e,tp,eg,ep,ev,re,r,rp,chk,c,smat,mg1,min,max)
		end
	end
end

function s.initial_effect(c)
	aux.AddSynchroProcedure(c,nil,s.matfilter,1)
	c:EnableReviveLimit()

	-- ①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	-- ②：在场上时，给场上的怪兽挂上「自定义同调手续」
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(s.attach_all)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)
	local e2c=e2:Clone()
	e2c:SetCode(EVENT_FLIP)
	c:RegisterEffect(e2c)
	local e2d=e2:Clone()
	e2d:SetCode(EVENT_CHANGE_POS)
	c:RegisterEffect(e2d)
	-- 这张卡离场时解除
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetOperation(s.detach_all)
	c:RegisterEffect(e3)
end

function s.matfilter(c,syncard)
	return c:IsSetCard(SET_NORDIC_ASCENDANT)
end

-- ①
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end

function s.spfilter(c,e,tp)
	return c:IsSetCard(SET_NORDIC_ASCENDANT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end

-- ② -------------------------------------------------------------------------
-- 给场上每只表侧怪兽挂上「自定义同调手续」效果
function s.attach_all(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() then return end
	for _,p in ipairs({0,1}) do
		local g=Duel.GetMatchingGroup(Card.IsFaceup,p,LOCATION_MZONE,0,nil)
		local tc=g:GetFirst()
		while tc do
			s.attach(tc,c)
			tc=g:GetNext()
		end
	end
end

function s.attach(tc,src)
	if tc:GetFlagEffect(id)~=0 then return end
	-- 已经有自己的自定义同调手续的卡不覆盖（如花札卫）
	if tc:IsHasEffect(EFFECT_SYNCHRO_MATERIAL_CUSTOM) then return end
	local e=Effect.CreateEffect(tc)
	e:SetType(EFFECT_TYPE_SINGLE)
	e:SetCode(EFFECT_SYNCHRO_MATERIAL_CUSTOM)
	e:SetTarget(s.syntg)
	e:SetOperation(s.synop)
	e:SetValue(1)
	e:SetLabelObject(src)
	e:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e)
	tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
end

function s.detach_all(e,tp,eg,ep,ev,re,r,rp)
	local src=e:GetHandler()
	for _,p in ipairs({0,1}) do
		local g=Duel.GetMatchingGroup(Card.IsFaceup,p,LOCATION_MZONE,0,nil)
		local tc=g:GetFirst()
		while tc do
			if tc:GetFlagEffect(id)~=0 then
				local te=tc:IsHasEffect(EFFECT_SYNCHRO_MATERIAL_CUSTOM)
				if te and te:GetLabelObject()==src then te:Reset() end
				tc:ResetFlagEffect(id)
			end
			tc=g:GetNext()
		end
	end
end

-- 这张卡能当作2只素材的条件
function s.dbl_ok(src,tuner,syncard,f,min)
	if not src or src==tuner then return false end
	if min<2 then return false end
	if not src:IsFaceup() or not src:IsLocation(LOCATION_MZONE) then return false end
	if not src:IsCanBeSynchroMaterial(syncard,tuner) then return false end
	if f and not f(src,syncard) then return false end
	if not s.matlimit_ok(src,tuner) then return false end
	return true
end

-- 调整怪兽的素材限制（例如「极星天 凡娜迪丝」：其他素材必须是「极星」）
function s.matlimit_ok(c,tuner)
	local te=tuner:IsHasEffect(EFFECT_TUNER_MATERIAL_LIMIT)
	if te and te:GetTarget() then
		local tf=te:GetTarget()
		if not tf(te,c) then return false end
	end
	return true
end

-- 候选素材：非调整、能当这张同调怪兽素材、满足同调怪兽的 f2
function s.synfilter(c,syncard,tuner,f)
	if c==tuner then return false end
	if not c:IsFaceupEx() then return false end
	if not c:IsCanBeSynchroMaterial(syncard,tuner) then return false end
	if f and not f(c,syncard) then return false end
	if not s.matlimit_ok(c,tuner) then return false end
	return true
end

-- 已选素材 g（含调整怪兽）是否已满足同调条件
function s.goal(g,tp,lv,syncard,tuner,min,max,dbl)
	local ct=g:GetCount()-1+(dbl and 1 or 0)
	if ct<min or ct>max then return false end
	if not g:CheckWithSumEqual(Card.GetSynchroLevel,lv,g:GetCount(),g:GetCount(),syncard) then return false end
	if Duel.GetLocationCountFromEx(tp,tp,g,syncard)<=0 then return false end
	if not aux.MustMaterialCheck(g,tp,EFFECT_MUST_BE_SMATERIAL) then return false end
	return true
end

-- 在已选素材 g 的基础上，mg 中是否存在能补全的素材
function s.exists(mg,g,tp,lv,syncard,tuner,min,max,dbl)
	if s.goal(g,tp,lv,syncard,tuner,min,max,dbl) then return true end
	local ct=g:GetCount()-1+(dbl and 1 or 0)
	if ct>=max then return false end
	return mg:IsExists(s.check,1,g,g,mg,tp,lv,syncard,tuner,min,max,dbl)
end

-- 递归：把 c 放进 g 之后还能补全吗
function s.check(c,g,mg,tp,lv,syncard,tuner,min,max,dbl)
	g:AddCard(c)
	local res=s.goal(g,tp,lv,syncard,tuner,min,max,dbl)
	if not res then
		local ct=g:GetCount()-1+(dbl and 1 or 0)
		if ct<max then
			res=mg:IsExists(s.check,1,g,g,mg,tp,lv,syncard,tuner,min,max,dbl)
		end
	end
	g:RemoveCard(c)
	return res
end

-- 自定义同调手续：能否同调（5 参数：effect, syncard, f2, min, max）
function s.syntg(e,syncard,f,min,max)
	local tuner=e:GetHandler()
	local src=e:GetLabelObject()
	local tp=syncard:GetControler()
	local lv=syncard:GetLevel()
	local mg=Duel.GetSynchroMaterial(tp):Filter(s.synfilter,tuner,syncard,tuner,f)
	if s.exists(mg,Group.FromCards(tuner),tp,lv,syncard,tuner,min,max,false) then
		return true
	end
	if s.dbl_ok(src,tuner,syncard,f,min) then
		local mg2=mg:Clone()
		mg2:RemoveCard(src)
		if s.exists(mg2,Group.FromCards(tuner,src),tp,lv,syncard,tuner,min,max,true) then
			return true
		end
	end
	return false
end

-- 自定义同调手续：选择素材
function s.synop(e,tp,eg,ep,ev,re,r,rp,syncard,f,min,max)
	local tuner=e:GetHandler()
	local src=e:GetLabelObject()
	local lv=syncard:GetLevel()
	local mg=Duel.GetSynchroMaterial(tp):Filter(s.synfilter,tuner,syncard,tuner,f)
	local use_double=false
	if s.dbl_ok(src,tuner,syncard,f,min) then
		local mg2=mg:Clone()
		mg2:RemoveCard(src)
		if s.exists(mg2,Group.FromCards(tuner,src),tp,lv,syncard,tuner,min,max,true) then
			local normal=s.exists(mg,Group.FromCards(tuner),tp,lv,syncard,tuner,min,max,false)
			if not normal then
				use_double=true
			else
				use_double=Duel.SelectYesNo(tp,aux.Stringid(id,1))
			end
		end
	end
	local g=Group.FromCards(tuner)
	if use_double then
		g:AddCard(src)
		mg:RemoveCard(src)
	end
	for i=1,24 do
		local done=s.goal(g,tp,lv,syncard,tuner,min,max,use_double)
		local cg=mg:Filter(s.check,g,g,mg,tp,lv,syncard,tuner,min,max,use_double)
		if cg:GetCount()==0 then break end
		local minct=1
		if done then minct=0 end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
		local sg=cg:Select(tp,minct,1,nil)
		if sg:GetCount()==0 then break end
		g:Merge(sg)
	end
	Duel.SetSynchroMaterial(g)
end
