--≺瀚宇≈科库托斯咏叹≻
local s,id,o=GetID()
local SET_YUANYU=0xd90 --「渊宇」字段
local SET_ZHUANJIE=0xd81 --「转阶魔法」字段

function s.initial_effect(c)
	--超量召唤手续：水属性5星怪兽×2只以上
	c:EnableReviveLimit()
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),5,2,nil,nil,99)

	--双向额外限制（前向）：若本回合已经特召过水属性超量以外的额外怪兽，则不能超量召唤本卡
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit_self)
	c:RegisterEffect(e0)

	--双向额外限制（后向）：把本卡超量召唤成功的回合，剩余时间不能从额外特召水属性超量以外的怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.spregcon)
	e1:SetOperation(s.spregop)
	c:RegisterEffect(e1)

	--①：任意取除超量素材，以那个数量的墓地·除外「渊宇」或水属性5星怪兽为对象特召，那之后进行水属性超量召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)

	--②：只以场上1张卡为对象的效果发动时，取除1素材把卡组·墓地·除外1张「转阶魔法」速攻魔法加入手卡
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*100)
	e3:SetCondition(s.thcon)
	e3:SetCost(s.thcost)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)

	--全局计数：监测玩家是否从额外卡组特殊召唤了水属性超量怪兽以外的怪兽
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end

--全局计数器：未从额外卡组召唤，或召唤的是水属性超量怪兽则合法
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or (c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_XYZ))
end

--召唤限制条件（前向检测）
function s.splimit_self(e,se,sp,st)
	return st&SUMMON_TYPE_XYZ~=SUMMON_TYPE_XYZ or Duel.GetCustomActivityCount(id,sp,ACTIVITY_SPSUMMON)==0
end

--召唤成功注册自肃（后向检测）
function s.spregcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
function s.spregop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sp=c:GetSummonPlayer()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,sp)
end
function s.splimit(e,c)
	return not (c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_XYZ)) and c:IsLocation(LOCATION_EXTRA)
end

--①效果：墓地·除外状态合法特殊召唤对象过滤（排除里侧除外）
function s.spfilter(c,e,tp)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and (c:IsSetCard(SET_YUANYU) or (c:IsAttribute(ATTRIBUTE_WATER) and c:IsLevel(5)))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

--①效果：Cost（按场地空位、墓地/除外预先存在目标数与现有素材数三者最小值决定取除上限）
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft>1 and Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=1 end
	local base_ct=Duel.GetMatchingGroupCount(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
	if chk==0 then return ft>0 and base_ct>0 and c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	local ct1=c:GetOverlayCount()
	local maxc=math.min(math.max(1,ct1),ft,base_ct)
	local res=c:RemoveOverlayCard(tp,1,maxc,REASON_COST)
	local ct=type(res)=="number" and res or (ct1-c:GetOverlayCount())
	if ct<=0 and res then ct=1 end
	e:SetLabel(ct)
end

--①效果：Target
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	local ct=e:GetLabel()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,ct,ct,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,#g,0,0)
end

--①效果：水属性超量怪兽超量召唤过滤
function s.xyzfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsXyzSummonable(nil)
end

--①效果：Operation（特召对象 + 那之后必行水属性超量召唤）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #tg==0 then return end
	if #tg>1 and Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
	if #tg>ft then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		tg=tg:Select(tp,ft,ft,nil)
	end
	if Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)>0 then
		local xyzg=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil)
		if #xyzg>0 then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local xyz=xyzg:Select(tp,1,1,nil):GetFirst()
			Duel.XyzSummon(tp,xyz,nil)
		end
	end
end

--②效果：条件（只以场上1张卡为对象的效果发动时）
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return g and #g==1 and g:GetFirst():IsOnField()
end

--②效果：Cost（取除1个超量素材）
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end

--②效果：检索过滤（卡组·墓地·表侧除外状态的「转阶魔法」速攻魔法卡）
function s.thfilter(c)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsSetCard(SET_ZHUANJIE) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_QUICKPLAY)
		and c:IsAbleToHand()
end

--②效果：Target
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end

--②效果：Operation
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end