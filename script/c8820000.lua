-- 邪帝家臣 卢基乌斯 邪能 (Passcode: 88600008)
local s,id,o=GetID()

function s.initial_effect(c)
	-- ①：宣言1个属性，自身变成该属性。之后可以进行1次相同属性怪兽的上级召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.atttg)
	e1:SetOperation(s.attop)
	c:RegisterEffect(e1)

	-- ②：为上级召唤被解放的场合发动。检索/特召本家以外攻800/守1000怪兽，对方可特召4星以下，封锁对方手卡·场上连锁
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_RELEASE)
	e2:SetCountLimit(1,id+o*100) -- HOPT 严格递增防冲突
	e2:SetCondition(s.relcon)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.atttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)
	local attr=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL)
	e:SetLabel(attr)
end

-- 上级召唤怪兽过滤：持有宣言属性，且至少需要1只祭品（min=1）
function s.advfilter(c,attr)
	return c:IsAttribute(attr) and c:IsSummonable(true,nil,1)
end

function s.attop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local attr=e:GetLabel()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 自身属性变成宣言的属性
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e1:SetValue(attr)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD_DISABLE)
		c:RegisterEffect(e1)
	end

	-- 那之后可以进行1次与宣言属性相同属性怪兽的上级召唤
	local g=Duel.GetMatchingGroup(s.advfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,attr)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
		local sg=g:Select(tp,1,1,nil)
		local sc=sg:GetFirst()
		if sc then
			-- 第5参数传 1，严格强制执行至少1祭品的“上级召唤”
			Duel.Summon(tp,sc,true,nil,1)
		end
	end
end

-- ==================== 效果 ② 相关逻辑 ====================

-- 判定为上级召唤而被解放（官方标准判据）
function s.relcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_SUMMON)
end

-- 封锁连锁过滤：对方不能对应这个效果把手卡·场上的效果发动
function s.chainlm(e,rp,tp)
	return tp==rp or not (e:GetActivateLocation()&(LOCATION_HAND+LOCATION_ONFIELD)>0)
end

-- 家臣属性过滤：攻击力800/守备力1000
function s.vassalfilter(c,e,tp)
	if not (not c:IsCode(id) and c:IsAttack(800) and c:IsDefense(1000)) then return false end
	local can_th=c:IsAbleToHand()
	local can_sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	return can_th or can_sp
end

function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.vassalfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 阻断对方手卡与场上的连锁响应
	Duel.SetChainLimit(s.chainlm)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end

-- 对方手卡特召过滤：4星以下怪兽
function s.oppfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local g=Duel.SelectMatchingCard(tp,s.vassalfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end

	local can_th=tc:IsAbleToHand()
	local can_sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local op=0
	if can_th and can_sp then
		op=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	elseif can_th then
		op=0
	else
		op=1
	end

	local success=false
	if op==0 then
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,tc)
			success=true
		end
	else
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
			success=true
		end
	end

	-- 那之后，对方可以从对方手卡把1只4星以下的怪兽特殊召唤
	if success and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.oppfilter,1-tp,LOCATION_HAND,0,1,nil,e,1-tp)
		and Duel.SelectYesNo(1-tp,aux.Stringid(id,5)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
		local og=Duel.SelectMatchingCard(1-tp,s.oppfilter,1-tp,LOCATION_HAND,0,1,1,nil,e,1-tp)
		if #og>0 then
			Duel.SpecialSummon(og,0,1-tp,1-tp,false,false,POS_FACEUP)
		end
	end
end