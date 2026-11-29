--{渊宇~泉咏}
local s,id,o=GetID()
local SET_YUANYU=0xd90 --「渊宇」字段
local SET_HANYU=0xd91 --「瀚宇」字段

function s.initial_effect(c)
	--①：解放手卡·场上的这张卡，从手卡·墓地·除外特召「渊宇」怪兽（场上发动可代替从卡组特召）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	--②：把这张卡在水属性怪兽的超量召唤使用的场合，可以把这张卡的等级当作5星使用
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_XYZ_LEVEL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.xyzlv)
	c:RegisterEffect(e2)

	--③：墓地·除外存在，以自己墓地·除外1张「瀚宇」卡为对象，加入手卡且自身回到卡组
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_GRAVE+LOCATION_REMOVED)
	e3:SetCountLimit(1,id+o*100)
	e3:SetCondition(s.thcon)
	e3:SetCost(s.thcost)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)

	--全局计数：监测本回合是否曾特召过非水属性怪兽（含里侧）或从额外特召过非超量怪兽
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end

--全局计数器：仅当特召表侧水属性怪兽，且若来自额外卡组则必须是超量怪兽时合法
function s.counterfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER)
		and (not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_XYZ))
end

--注册本回合双重特召自肃誓约（发动被无效时自动回滚）
function s.reglimit(c,tp)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH+EFFECT_FLAG_CLIENT_HINT)
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_WATER) or (sumpos&POS_FACEDOWN)~=0
		or (c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_XYZ))
end

--①效果：特殊召唤目标过滤（排除里侧除外卡）
function s.spfilter(c,e,tp)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsSetCard(SET_YUANYU) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

--①效果：Cost（检验回合自肃誓约 + 记录是否在场上发动 + 解放自身）
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
		and c:IsReleasable() end
	local from_mzone=c:IsLocation(LOCATION_MZONE)
	e:SetLabel(from_mzone and 1 or 0)
	s.reglimit(c,tp)
	Duel.Release(c,REASON_COST)
end

--①效果：Target
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local loc=LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED
		if c:IsLocation(LOCATION_MZONE) then loc=loc+LOCATION_DECK end
		return Duel.GetMZoneCount(tp,c)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,loc,0,1,c,e,tp)
	end
	local loc=LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED
	if e:GetLabel()==1 then loc=loc+LOCATION_DECK end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
end

--①效果：Operation
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local loc=LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED
	if e:GetLabel()==1 then loc=loc+LOCATION_DECK end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,loc,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--②效果：水属性超量召唤时等级可视作5星
function s.xyzlv(e,c,rc)
	local lv=e:GetHandler():GetLevel()
	if rc and rc:IsAttribute(ATTRIBUTE_WATER) then
		return (5<<16)+lv
	else
		return lv
	end
end

--③效果：条件（在除外区须为表侧表示）
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()
end

--③效果：Cost（检验并挂载双重特召自肃誓约）
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	s.reglimit(e:GetHandler(),tp)
end

--③效果：墓地·表侧除外「瀚宇」卡过滤
function s.thfilter(c)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		and c:IsSetCard(SET_HANYU) and c:IsAbleToHand()
end

--③效果：Target
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and chkc~=c and s.thfilter(chkc) end
	if chk==0 then return c:IsAbleToDeck()
		and Duel.IsExistingTarget(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0)
end

--③效果：Operation
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
		if c:IsRelateToEffect(e) then
			Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end