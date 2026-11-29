-- 处刑曲引导员 (Passcode: 88600111)
local s,id,o=GetID()
local SET_EXECUTION_TUNE  = 0x777       -- 「处刑曲」字段代码
local CARD_STAGE_ASCENDING = 88600119    -- 「舞台升起」卡号

function s.initial_effect(c)
	-- 连接召唤手续：11星灵摆怪兽1只
	c:EnableReviveLimit()
	-- 连接标记：[↘] (LINK_MARKER_BOTTOM_RIGHT)
	aux.AddLinkProcedure(c,s.matfilter,1,1)

	-- 记述卡名：「舞台升起」
	aux.AddCodeList(c,CARD_STAGE_ASCENDING)

	-- ①：连接召唤成功的场合，从卡组把1张「舞台升起」加入手卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id) -- ①效果 HOPT
	e1:SetCondition(s.thcon)
	e1:SetCost(s.effcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	-- ②：己方场上魔陷被破坏时除外自身，下回合准备阶段检索11星灵摆
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o*100) -- ②效果独立 HOPT (规范1.6)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)

	-- 全局监听：统计双方本回合是否在场上发动过非灵摆·非连接的怪兽效果
	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.chainop)
		Duel.RegisterEffect(ge1,0)
	end
end

-- ==================== 连接素材与全局自肃逻辑 ====================

function s.matfilter(c,lc,sumtype,tp)
	return c:IsLevel(11) and c:IsType(TYPE_PENDULUM,lc,sumtype,tp)
end

function s.chainop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	if re:IsActiveType(TYPE_MONSTER) and loc==LOCATION_MZONE and not (rc:IsType(TYPE_PENDULUM+TYPE_LINK)) then
		Duel.RegisterFlagEffect(rp,id+300,RESET_PHASE+PHASE_END,0,1)
	end
end

-- 发动前提：本回合未在场上发动过非灵摆·非连接怪兽效果
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFlagEffect(tp,id+300)==0 end
	s.reg_oath(e,tp)
end

-- 注册发动后全回合自肃
function s.reg_oath(e,tp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.aclimit(e,re,tp)
	local rc=re:GetHandler()
	local loc=rc:GetLocation()
	return re:IsActiveType(TYPE_MONSTER) and loc==LOCATION_MZONE and not (rc:IsType(TYPE_PENDULUM+TYPE_LINK))
end

-- ==================== 效果 ① 逻辑 ====================

function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

function s.thfilter(c)
	return c:IsCode(CARD_STAGE_ASCENDING) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

-- ==================== 效果 ② 逻辑 ====================

function s.desfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsType(TYPE_SPELL+TYPE_TRAP)
end

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.desfilter,1,nil,tp)
end

function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetFlagEffect(tp,id+300)==0 and c:IsAbleToRemoveAsCost()
	end
	s.reg_oath(e,tp)
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end

function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_LINK)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个效果发动后，自己不是连接怪兽不能从额外卡组特殊召唤
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)

	-- 下个回合的准备阶段处理
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCountLimit(1)
	e2:SetLabel(Duel.GetTurnCount())
	e2:SetCondition(s.standbycon)
	e2:SetOperation(s.standbyop)
	e2:SetReset(RESET_PHASE+PHASE_STANDBY,2)
	Duel.RegisterEffect(e2,tp)
end

function s.standbycon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnCount()~=e:GetLabel()
end

function s.thpfilter(c)
	return (c:IsLocation(LOCATION_DECK) or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup()))
		and c:IsType(TYPE_PENDULUM) and c:IsLevel(11) and c:IsAbleToHand()
end

function s.standbyop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.thpfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,nil)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_CARD,0,id)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,1,1,nil)
		if #sg>0 then
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,sg)
		end
	end
	e:Reset()
end