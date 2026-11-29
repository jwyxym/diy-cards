-- c12265002.lua
-- 赋辞·永续魔法
local s,id,o=GetID()
function s.initial_effect(c)
	--规则上当作「赋辞」卡使用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x52a4)
	c:RegisterEffect(e0)

	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)

	--① 1回合1次，自己主要阶段，二选一
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.opt1tg)
	e2:SetOperation(s.opt1op)
	c:RegisterEffect(e2)

	--② 怪兽召唤·特殊召唤时，取对象，选择卡名，获得卡名
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(2,122650022)
	e3:SetTarget(s.chgtg)
	e3:SetOperation(s.chgop)
	c:RegisterEffect(e3)
	
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end

-- ==================== ① ====================
function s.tdfilter(c)
	return c:IsSetCard(0x52a4) and c:IsAbleToDeck()
end
function s.gvfilter1(c)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
function s.gvfilter2(c)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_SPELL) and c:IsAbleToGrave()
end
function s.gvfilter3(c)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_TRAP) and c:IsAbleToGrave()
end
function s.thfilter(c)
	return c:IsSetCard(0x52a4) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end

function s.opt1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local b1=Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_ONFIELD,0,1,nil)
		local b2=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		return b1 or b2
	end
	local b1=Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_ONFIELD,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	
	local opt=0
	if b1 and b2 then
		opt=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b2 then
		opt=1
	end
	e:SetLabel(opt)
end

function s.opt1op(e,tp,eg,ep,ev,re,r,rp)
	local opt=e:GetLabel()
	if opt==0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
		if g:GetCount()==0 then return end
		local tc=g:GetFirst()
		
		local is_mon=tc:IsType(TYPE_MONSTER)
		local is_spe=tc:IsType(TYPE_SPELL)
		local is_tra=tc:IsType(TYPE_TRAP)
		
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		Duel.BreakEffect()

		local mg=Group.CreateGroup()
		if is_mon then
			mg:Merge(Duel.GetMatchingGroup(s.gvfilter2,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil))
			mg:Merge(Duel.GetMatchingGroup(s.gvfilter3,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil))
		elseif is_spe then
			mg:Merge(Duel.GetMatchingGroup(s.gvfilter1,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil))
			mg:Merge(Duel.GetMatchingGroup(s.gvfilter3,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil))
		elseif is_tra then
			mg:Merge(Duel.GetMatchingGroup(s.gvfilter1,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil))
			mg:Merge(Duel.GetMatchingGroup(s.gvfilter2,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil))
		else
			return
		end

		if mg:GetCount()==0 then return end

		-- 老内核标准遍历写法，替换原来的 Iter()
		local tbl={}
		local card=mg:GetFirst()
		while card do
			table.insert(tbl,card)
			card=mg:GetNext()
		end
		-- 洗牌
		for i=#tbl,2,-1 do
			local r=math.random(i)
			tbl[i],tbl[r]=tbl[r],tbl[i]
		end

		local names={}
		local rg=Group.CreateGroup()
		for _,c in ipairs(tbl) do
			local code=c:GetCode()
			if not names[code] then
				names[code]=true
				rg:AddCard(c)
				if rg:GetCount()>=2 then break end
			end
		end

		if rg:GetCount()>0 then
			Duel.ConfirmCards(1-tp,rg)
			Duel.SendtoGrave(rg,REASON_EFFECT)
		end
	else
		if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end

-- ==================== ② ====================
function s.chgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	if chk==0 then
		return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
	
	-- 完全照搬陷阱卡的同款宏过滤，生成全搜索界面
	local c = e:GetHandler()
	Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_CODE)
	getmetatable(c).announce_filter = {0x52a4, OPCODE_ISSETCARD, TYPE_MONSTER, OPCODE_ISTYPE, OPCODE_AND}
	local ac = Duel.AnnounceCard(tp, table.unpack(getmetatable(c).announce_filter))
	
	-- 存入元表，防止后续处理丢失
	getmetatable(c).announce_code = ac
	Duel.SetTargetParam(ac)
end

function s.chgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end

	-- 从元表读取卡密
	local ac = getmetatable(c).announce_code
	if not ac or ac==0 then
		ac = Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	end
	if not ac or ac==0 then return end

	-- 强行覆盖卡名，并加上防无效标记
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetValue(ac)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
end
