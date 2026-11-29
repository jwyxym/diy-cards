-- 处刑曲混奏 (Passcode: 88600116)
local s,id,o=GetID()
local SET_EXECUTION_TUNE = 0x777 -- 「处刑曲」字段代码

function s.initial_effect(c)
	-- 卡的发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ①：● 1 种：自己场上的灵摆怪兽攻击力上升 500
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_PENDULUM))
	e1:SetCondition(s.con1)
	e1:SetValue(500)
	c:RegisterEffect(e1)

	-- ①：● 2 种类：对方不能对应自己的通常陷阱卡的效果以及发动把怪兽的效果发动
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(1,0) -- 限制对方（0表示对方不能发动）
	e2:SetCondition(s.con2)
	e2:SetValue(s.actlimit)
	c:RegisterEffect(e2)

	-- ①：● 3 种类：自己回合，对方场上里侧魔陷对应的主要怪兽区域有卡存在的场合，那些卡不能发动
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(0,1)
	e3:SetCondition(s.con3)
	e3:SetValue(s.aclimit)
	c:RegisterEffect(e3)

	-- ②：自己场上的魔法·陷阱卡要被破坏的场合可以把场上这张卡破坏作为代替
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EFFECT_DESTROY_REPLACE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTarget(s.reptg)
	e4:SetValue(s.repval)
	e4:SetOperation(s.repop)
	c:RegisterEffect(e4)
end

-- ==================== 墓地·除外「处刑曲」通常陷阱种类统计 ====================

function s.ctfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsSetCard(SET_EXECUTION_TUNE)
		and (c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()))
end

function s.get_count(tp)
	local g=Duel.GetMatchingGroup(s.ctfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	return g:GetClassCount(Card.GetCode)
end

function s.con1(e)
	return s.get_count(e:GetHandlerPlayer())>=1
end

-- ==================== 效果② 连锁限制 ====================

function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return s.get_count(tp)>=2
end

function s.actlimit(e,re,tp)
	local rc=re:GetHandler()
	-- 对方玩家试图发动怪兽效果时
	if not rc or not rc:IsType(TYPE_MONSTER) then return false end
	-- 检查是否是在响应自己的通常陷阱卡
	local ep=re:GetHandlerPlayer()
	if ep~=e:GetHandlerPlayer() then return false end
	-- 检查上一个连锁是否是自己的通常陷阱
	local ce=Duel.GetChainInfo(Duel.GetCurrentChain()-1,CHAININFO_TRIGGERING_EFFECT)
	if not ce then return false end
	local ch=ce:GetHandler()
	return ch and ch:IsType(TYPE_TRAP) and ch:IsSetCard(SET_EXECUTION_TUNE) and ch:IsControler(ep)
end

-- ==================== 效果③ 里侧魔陷限制 ====================

function s.con3(e)
	local tp=e:GetHandlerPlayer()
	return Duel.GetTurnPlayer()==tp and s.get_count(tp)>=3
end

function s.aclimit(e,re,tp)
	local p=e:GetHandlerPlayer()
	local rc=re:GetHandler()
	if not rc or not rc:IsControler(1-p) then return false end
	local seq=rc:GetSequence()
	-- 魔陷区 seq: 5-8 对应怪兽区 0-4
	if seq<5 or seq>8 then return false end
	local m_seq=seq-5
	local m_card=Duel.GetFieldCard(1-p,LOCATION_MZONE,m_seq)
	-- 对方场上里侧表示的魔陷在对应主要怪兽区域有卡存在时，该里侧魔陷不能发动
	if rc:IsFacedown() and m_card then
		return true
	end
	return false
end

-- ==================== 效果② 代替破坏逻辑 ====================

function s.repfilter(c,tp)
	return c:IsControler(tp) and c:IsOnField() and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and not c:IsReason(REASON_REPLACE)
end

function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return eg:IsExists(s.repfilter,1,c,tp)
			and c:IsDestructable(e)
			and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
	end
	return true
end

function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer()) and c~=e:GetHandler()
end

function s.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Destroy(e:GetHandler(),REASON_EFFECT+REASON_REPLACE)
end
