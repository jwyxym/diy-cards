--天蚀神佑
local s,id,o=GetID()
local SET_ECLIPSE=0xd92 --「天蚀」字段

function s.initial_effect(c)
	--①：这个回合，自己场上的昆虫族超量怪兽不受对方发动的魔法·陷阱卡的效果影响，
	--    对方不能把自己场上的昆虫族超量怪兽作为融合·同调·超量·连接召唤的素材。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_SUMMON+TIMING_SPSUMMON+TIMING_MAIN_END+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	--这张卡也能把自己场上1只表侧表示的昆虫族超量怪兽解放，在盖放的回合发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCondition(s.actcon)
	e2:SetCost(s.actcost)
	c:RegisterEffect(e2)

	--②：这张卡在墓地·除外状态存在的场合，
	--    以这张卡以外的自己的墓地·除外状态的3张「天蚀」卡或者3只昆虫族怪兽为对象才能发动。
	--    那些卡和这张卡回到卡组。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e3:SetHintTiming(0,TIMING_END_PHASE)
	e3:SetCountLimit(1,id+o*100)
	e3:SetTarget(s.tdtg)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
end

--盖放回合发动：条件与代价过滤（对齐《码丽丝<代码>MTP-07》）
function s.actcon(e)
	local c=e:GetHandler()
	return c:IsStatus(STATUS_SET_TURN) and c:IsLocation(LOCATION_ONFIELD)
end

function s.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT) and c:IsType(TYPE_XYZ) and c:IsReleasable()
end

function s.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.Release(g,REASON_COST)
end

--①：结算（注册全回合全局保护与防对方作素材）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--不受对方发动的魔法·陷阱卡的效果影响
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.efilter)
	e1:SetValue(s.immval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--对方不能作为融合·同调·超量·连接召唤的素材（对齐《常暗的契约书》）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.efilter)
	e2:SetValue(s.fuslimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e2,tp)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	e3:SetValue(s.matlimit)
	Duel.RegisterEffect(e3,tp)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	Duel.RegisterEffect(e4,tp)
	local e5=e3:Clone()
	e5:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	Duel.RegisterEffect(e5,tp)
end

function s.efilter(e,c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT) and c:IsType(TYPE_XYZ)
end

function s.immval(e,te)
	return te:IsActivated() and te:IsActiveType(TYPE_SPELL+TYPE_TRAP)
		and te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

function s.fuslimit(e,c,sumtype)
	if not c then return false end
	return not c:IsControler(e:GetHandlerPlayer()) and sumtype==SUMMON_TYPE_FUSION
end

function s.matlimit(e,c)
	if not c then return false end
	return not c:IsControler(e:GetHandlerPlayer())
end

--②：回卡组对象过滤（排除自身，且排除里侧除外的卡）
function s.tdfilter1(c,e)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsSetCard(SET_ECLIPSE) and c:IsAbleToDeck() and c:IsCanBeEffectTarget(e)
end

function s.tdfilter2(c,e)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsRace(RACE_INSECT) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck() and c:IsCanBeEffectTarget(e)
end

--②：Target（纯3张「天蚀」卡 或 纯3只昆虫族怪兽）
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local c=e:GetHandler()
	local b1=Duel.IsExistingMatchingCard(s.tdfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,c,e)
	local b2=Duel.IsExistingMatchingCard(s.tdfilter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,c,e)
	if chk==0 then return c:IsAbleToDeck() and (b1 or b2) end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b1 then
		op=0
	else
		op=1
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=nil
	if op==0 then
		g=Duel.SelectTarget(tp,s.tdfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,3,c,e)
	else
		g=Duel.SelectTarget(tp,s.tdfilter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,3,3,c,e)
	end
	g:AddCard(c)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,0,tp,LOCATION_GRAVE)
end

--②：Operation（对象卡和自身一起洗回卡组/额外卡组）
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if c:IsRelateToEffect(e) then
		g:AddCard(c)
	end
	if #g>0 then
		Duel.SendtoDeck(g,nil,2,REASON_EFFECT)
	end
end