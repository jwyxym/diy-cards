--召唤仆从
local s,id=GetID()
local COUNTER_EARTH=0xa34

function s.initial_effect(c)
	aux.AddCodeList(c,65200400)
	-- 发动（放置到魔陷区）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--① 融合召唤（1回合最多3次）：每只素材可用2个土之印代替
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(3,id*10+1)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)
	--② 记述怪兽送墓时放置指示物
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.cntcon)
	e2:SetTarget(s.cnttg)
	e2:SetOperation(s.cntop)
	c:RegisterEffect(e2)
	-- 可放置土之印指示物（魔陷区，上限 99）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_COUNTER_PERMIT+COUNTER_EARTH)
	e3:SetValue(LOCATION_SZONE)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_COUNTER_LIMIT+COUNTER_EARTH)
	e4:SetValue(99)
	c:RegisterEffect(e4)
end

-- ===== ① 融合素材槽：有「暴食的安纳提玛·拉拉安瑟姆」卡名记述的融合怪兽 =====
-- 每个槽是「1 只素材」：支付它时可以选 1 只符合的怪兽，或取除 2 个土之印指示物。
local function f_lara(c)		-- 暴食本人
	return c:IsCode(65200400)
end
local function f_listed(c)		-- 有卡名记述、原本卡名不是暴食
	return aux.IsCodeListed(c,65200400) and c:GetOriginalCode()~=65200400
end
local function f_lalaset(c)		-- 「拉拉安瑟姆」怪兽（setcode 或显式卡号，防卡表没导全）
	return c:IsType(TYPE_MONSTER) and (c:IsSetCard(0x34a) or c:IsSetCard(0x33a)
		or c:IsCode(65200400) or c:IsCode(65200405) or c:IsCode(65200410))
end
local function f_glut(c)		-- 暴食 或有卡名记述的怪兽
	return (c:IsCode(65200400) or aux.IsCodeListed(c,65200400)) and c:IsType(TYPE_MONSTER)
end
local LISTED_CODES={65200405,65200410,65200430,65200435,65200425,65200420}
local function f_listed_any(c)	-- 有卡名记述（setcode/AddCodeList 没导全时用显式卡号兜底）
	if c:IsCode(65200400) or aux.IsCodeListed(c,65200400) then return true end
	for _,code in ipairs(LISTED_CODES) do
		if c:IsCode(code) or c:GetOriginalCode()==code then return true end
	end
	return false
end
local function f_fiend(c)		-- 恶魔族怪兽
	return c:IsRace(RACE_FIEND) and c:IsType(TYPE_MONSTER)
end
local function f_darkfiend(c)	-- 恶魔族·暗属性怪兽
	return c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_MONSTER)
end

-- 融合怪兽原本卡号 -> 最少素材数的槽列表
function s.slots_of(code)
	if code==65200405 then			-- 万食：拉拉安瑟姆 + 1只
		return {f_lalaset,f_glut}
	elseif code==65200430 then		-- 完美杰作：暴食 + 2只
		return {f_lara,f_listed,f_listed}
	elseif code==65200410 then		-- 「噬神」：暴食 + 2只以上（代替代价按最少3只算）
		return {f_lara,f_listed,f_listed}
	elseif code==65200435 then		-- 迷人怪兽：记述怪兽 + 恶魔族1只
		return {f_listed,f_fiend}
	elseif code==65200425 or code==65200420 then	-- 甜蜜猎食者 / 小型怪兽：恶魔族暗属性×2
		return {f_darkfiend,f_darkfiend}
	end
	return nil
end

-- 手卡·场上可用作融合素材的怪兽
function s.pool(tp)
	local mg=Duel.GetFusionMaterial(tp)
	local t={}
	for tc in aux.Next(mg) do
		t[#t+1]=tc
	end
	return t
end

-- 从第 i 个槽开始，能否用「真素材 + 每槽2个指示物」凑完
local function plan_ok(slots,i,pool,used,cnt)
	if i>#slots then return true end
	local f=slots[i]
	for _,pc in ipairs(pool) do
		if not used[pc] and f(pc) then
			used[pc]=true
			local ok=plan_ok(slots,i+1,pool,used,cnt)
			used[pc]=nil
			if ok then return true end
		end
	end
	if cnt>=2 and plan_ok(slots,i+1,pool,used,cnt-2) then return true end
	return false
end

function s.basefilter(c,e,tp)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FIEND) and c:IsAttribute(ATTRIBUTE_DARK)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.fusfilter(c,e,tp,mg)
	return s.basefilter(c,e,tp) and c:CheckFusionMaterial(mg,nil,tp)
end
function s.subfilter(c,e,tp)
	if not s.basefilter(c,e,tp) then return false end
	if not f_listed_any(c) then return false end
	local slots=s.slots_of(c:GetOriginalCode())
	if not slots then return false end
	local cnt=Duel.GetCounter(tp,1,0,COUNTER_EARTH)
	return cnt>=2 and plan_ok(slots,1,s.pool(tp),{},cnt)
end
function s.candfilter(c,e,tp,mg)
	return s.fusfilter(c,e,tp,mg) or s.subfilter(c,e,tp)
end

function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg=Duel.GetFusionMaterial(tp)
		return Duel.IsExistingMatchingCard(s.candfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local mg=Duel.GetFusionMaterial(tp)
	local g=Duel.GetMatchingGroup(s.candfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	local slots=s.slots_of(tc:GetOriginalCode())
	local can_sub=slots and f_listed_any(tc)
		and Duel.GetCounter(tp,1,0,COUNTER_EARTH)>=2
		and plan_ok(slots,1,s.pool(tp),{},Duel.GetCounter(tp,1,0,COUNTER_EARTH))
	if not can_sub then
		-- 没有足够的土之印：普通融合，按通常手续选素材
		local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
		if #mat==0 then return end
		local fm=0
		for mc in aux.Next(mat) do
			if mc:IsLocation(LOCATION_MZONE) then fm=fm+1 end
		end
		if Duel.GetLocationCount(tp,LOCATION_MZONE)+fm<=0 then return end
		tc:SetMaterial(mat)
		Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		Duel.BreakEffect()
		Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		tc:CompleteProcedure()
		return
	end
	-- 逐只选择：选 1 只怪兽，或取除 2 个土之印指示物
	local cnt=Duel.GetCounter(tp,1,0,COUNTER_EARTH)
	local pool=s.pool(tp)
	local used={}
	local mats=Group.CreateGroup()
	local nmat=0
	for i=1,#slots do
		local f=slots[i]
		-- 加入这只真素材后，剩下的槽还能凑完
		local cards={}
		for _,pc in ipairs(pool) do
			if not used[pc] and f(pc) then
				used[pc]=true
				local ok=plan_ok(slots,i+1,pool,used,cnt)
				used[pc]=nil
				if ok then cards[#cards+1]=pc end
			end
		end
		local can_cnt=cnt>=2 and (function()
			local ok=plan_ok(slots,i+1,pool,used,cnt-2)
			return ok
		end)()
		if #cards==0 and not can_cnt then return end	-- 理论上不会走到
		local use_counter=false
		if can_cnt and #cards>0 then
			-- 两种都可行：让玩家逐只决定
			use_counter=Duel.SelectYesNo(tp,aux.Stringid(id,3))
		elseif can_cnt then
			use_counter=true
		end
		if use_counter then
			cnt=cnt-2
			Duel.RemoveCounter(tp,1,0,COUNTER_EARTH,2,REASON_EFFECT)
		else
			local g2
			if #cards==1 then
				g2=Group.FromCards(cards[1])
			else
				local gm=Group.CreateGroup()
				for _,pc in ipairs(cards) do gm:AddCard(pc) end
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
				g2=gm:Select(tp,1,1,nil)
			end
			local mc=g2:GetFirst()
			used[mc]=true
			mats:AddCard(mc)
			nmat=nmat+1
		end
	end
	local fm=0
	for mc in aux.Next(mats) do
		if mc:IsLocation(LOCATION_MZONE) then fm=fm+1 end
	end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)+fm<=0 then return end
	if nmat>0 then
		tc:SetMaterial(mats)
		Duel.SendtoGrave(mats,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	end
	Duel.BreakEffect()
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end

function s.cntcon(e,tp,eg,ep,ev,re,r,rp)
	for tc in aux.Next(eg) do
		if tc:IsLocation(LOCATION_GRAVE) and tc:IsType(TYPE_MONSTER)
			and aux.IsCodeListed(tc,65200400) then return true end
	end
	return false
end
function s.cnttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
function s.cntop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local lv=0
	for tc in aux.Next(eg) do
		if tc:IsLocation(LOCATION_GRAVE) and tc:IsType(TYPE_MONSTER)
			and aux.IsCodeListed(tc,65200400) then lv=tc:GetLevel() end
	end
	if c:IsRelateToEffect(e) and lv>0 then
		c:AddCounter(COUNTER_EARTH,lv)
	end
end
