-- 处刑曲・三世罪 (Passcode: 88600110)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777       -- 「处刑曲」字段代码
local RACE_ILLUSION      = 0x2000000   -- 幻想魔族标准宏

function s.initial_effect(c)
	-- 连接召唤手续：包含11星灵摆怪兽的怪兽3只
	c:EnableReviveLimit()
	-- 连接标记：[↖][↗][↓] (LINK_MARKER_TOP_LEFT + LINK_MARKER_TOP_RIGHT + LINK_MARKER_BOTTOM)
	aux.AddLinkProcedure(c,nil,3,3,s.lcheck)

	-- 墓地有「处刑曲」卡存在，可将灵摆区的11星灵摆怪兽作为连接素材（参照《闭锁世界的冥神》原生架构）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetCode(EFFECT_EXTRA_LINK_MATERIAL)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetTargetRange(LOCATION_PZONE,0)
	e0:SetCondition(s.matcon)
	e0:SetTarget(s.mattg)
	e0:SetValue(s.matval)
	c:RegisterEffect(e0)

	-- ①：陷阱卡发动的场合，回收场上·额外表侧1只灵摆，盖放双方墓地1张陷阱
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_LEAVE_GRAVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id) -- ①效果 HOPT
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ②：对方发动场上的效果时，破坏所连接区的1只11星灵摆怪兽，将效果改写
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o*100) -- ②效果独立 HOPT (规范1.6)
	e2:SetCondition(s.chcon)
	e2:SetTarget(s.chtg)
	e2:SetOperation(s.chop)
	c:RegisterEffect(e2)
end

-- ==================== 连接召唤手续与额外素材逻辑 ====================

function s.matpfilter(c)
	return c:GetOriginalLevel()==11 and (c:GetOriginalType()&TYPE_PENDULUM)~=0
end

function s.lcheck(g,lc,tp)
	return g:IsExists(s.matpfilter,1,nil)
end

function s.gyfilter(c)
	return c:IsSetCard(SET_EXECUTION_TUNE)
end

function s.matcon(e)
	return Duel.IsExistingMatchingCard(s.gyfilter,e:GetHandlerPlayer(),LOCATION_GRAVE,0,1,nil)
end

function s.mattg(e,c)
	return c:GetOriginalLevel()==11 and (c:GetOriginalType()&TYPE_PENDULUM)~=0
end

function s.matval(e,lc,mg,c,tp)
	if e:GetHandler()~=lc then return false,nil end
	return true,true
end

-- ==================== 效果 ① 相关逻辑 ====================

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
end

function s.pfilter(c)
	return (c:IsOnField() or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup()))
		and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end

function s.trapfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsSSetable()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if chk==0 then
		local b1=Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_ONFIELD+LOCATION_EXTRA,0,1,nil)
		local b2=Duel.IsExistingMatchingCard(s.trapfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil)
		-- 若回收魔陷区灵摆卡可腾出1个格子
		local p_in_szone=Duel.IsExistingMatchingCard(function(c) return c:IsLocation(LOCATION_SZONE) and s.pfilter(c) end,tp,LOCATION_SZONE,0,1,nil)
		if p_in_szone and ft==0 then ft=1 end
		return b1 and b2 and ft>0
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD+LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,0,LOCATION_GRAVE)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 1. 选自己场上·额外卡组（表侧表示）1只灵摆怪兽加入手卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g1=Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_ONFIELD+LOCATION_EXTRA,0,1,1,nil)
	if #g1>0 and Duel.SendtoHand(g1,nil,REASON_EFFECT)>0 and g1:GetFirst():IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,g1)
	end

	-- 2. 选双方墓地1张陷阱卡在自己场上盖放
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local g2=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.trapfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
		if #g2>0 then
			Duel.SSet(tp,g2)
		end
	end
end

-- ==================== 效果 ② 效果改写逻辑 ====================

function s.desfilter(c,e,lg)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsLevel(11)
		and lg:IsContains(c) and c:IsDestructable(e)
end

function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return ep==1-tp and (loc&LOCATION_ONFIELD)~=0
end

function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local lg=e:GetHandler():GetLinkedGroup()
	if chk==0 then
		return lg and Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e,lg)
	end
end

function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local lg=c:GetLinkedGroup()
	if not lg then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,lg)
	if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 then
		-- 参照《暗黑界之洗脑》官方原生源码改写链条处理函数
		local repop=function(e,tp,eg,ep,ev,re,r,rp)
			-- 对齐日文原版逻辑：从发动该效果玩家视角看，“对方”即为三世罪的控制者
			local p=1-tp
			local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.repfilter),p,LOCATION_GRAVE,0,nil,p)
			if #g==0 then return end
			Duel.Hint(HINT_SELECTMSG,p,HINTMSG_SELECT)
			local sc=g:Select(p,1,1,nil):GetFirst()
			if not sc then return end

			local b1=sc:IsAbleToHand()
			local b2=sc:IsSSetable() and Duel.GetLocationCount(p,LOCATION_SZONE)>0

			local op=0
			if b1 and b2 then
				op=Duel.SelectOption(p,aux.Stringid(id,2),aux.Stringid(id,3))
			elseif b1 then
				op=0
			else
				op=1
			end

			if op==0 then
				Duel.SendtoHand(sc,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-p,sc)
			else
				Duel.SSet(p,sc)
			end
		end
		Duel.ChangeChainOperation(ev,repop)
	end
end

function s.repfilter(c,p)
	if not c:IsType(TYPE_TRAP) then return false end
	local can_th  = c:IsAbleToHand()
	local can_set = c:IsSSetable() and Duel.GetLocationCount(p,LOCATION_SZONE)>0
	return can_th or can_set
end