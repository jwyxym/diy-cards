--农夫与蛇
local s,id=GetID()

function s.initial_effect(c)
	--①
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_EQUIP+CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end

function s.eqfilter(c)
	return c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil,tc)
	if g:GetCount()==0 then return end
	local ec=g:GetFirst()
	if ec==tc then return end
	if not Duel.Equip(tp,ec,tc) then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(function(e,c) return c==tc end)
	ec:RegisterEffect(e1)
	-- 这个回合的结束阶段：破坏选择的怪兽 → 装备怪兽特殊召唤
	-- 用旗标记录两张卡（避免 Group 作 label object 时被清理导致取不到卡）
	tc:RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
	ec:RegisterFlagEffect(id+100,RESET_PHASE+PHASE_END,0,1)
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetCountLimit(1)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetOperation(s.endop)
	Duel.RegisterEffect(e2,tp)
end

function s.endop(e,tp,eg,ep,ev,re,r,rp)
	local locs=LOCATION_MZONE+LOCATION_SZONE+LOCATION_GRAVE+LOCATION_HAND+LOCATION_DECK+LOCATION_REMOVED+LOCATION_EXTRA
	local tc,ec
	local g=Duel.GetMatchingGroup(function(c) return c:GetFlagEffect(id)~=0 or c:GetFlagEffect(id+100)~=0 end,0,locs,locs,nil)
	local c=g:GetFirst()
	while c do
		if c:GetFlagEffect(id)~=0 then
			tc=c
		elseif c:GetFlagEffect(id+100)~=0 then
			ec=c
		end
		c=g:GetNext()
	end
	if not tc or not ec then return end
	-- 先执行特殊召唤（把作为装备卡的怪兽特殊召唤）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		if ec:IsLocation(LOCATION_GRAVE) and ec:IsCanBeSpecialSummoned(e,0,tp,false,false) then
			Duel.SpecialSummon(ec,0,tp,tp,false,false,POS_FACEUP)
		elseif ec:IsLocation(LOCATION_SZONE) and ec:IsFaceup() then
			Duel.SpecialSummon(ec,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 再破坏选择的怪兽
	if tc:IsLocation(LOCATION_MZONE) and tc:IsFaceup() then
		Duel.Destroy(tc,REASON_EFFECT)
	end
	-- 选择的是爬虫类族怪兽的情况自己受到1000基本分伤害
	if ec:IsRace(RACE_REPTILE) then
		Duel.Damage(tp,1000,REASON_EFFECT)
	end
end
return s
