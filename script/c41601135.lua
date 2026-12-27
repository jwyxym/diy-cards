--九棠之火·穗绫
local s,id,o=GetID()
local SET_TANGZI=0xe94
function s.initial_effect(c)
	--规则上也当作「棠姊」卡
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(SET_TANGZI)
	c:RegisterEffect(e0)
	--融合素材：卡名不同的地·炎属性的炎族·植物族怪兽3只以上
	local ef=Effect.CreateEffect(c)
	ef:SetType(EFFECT_TYPE_SINGLE)
	ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	ef:SetCode(EFFECT_FUSION_MATERIAL)
	ef:SetCondition(s.fcon)
	ef:SetOperation(s.fop)
	c:RegisterEffect(ef)
	--这张卡不能作为融合素材
	local ec=Effect.CreateEffect(c)
	ec:SetType(EFFECT_TYPE_SINGLE)
	ec:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	ec:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	ec:SetValue(1)
	c:RegisterEffect(ec)
	c:EnableReviveLimit()
	--spsummon condition
	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_SINGLE)
	e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0b:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0b:SetValue(s.splimit)
	c:RegisterEffect(e0b)
	--①：融合召唤的场合发动（必发）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.sumcon)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
	--②：这张卡被破坏的场合发动（必发）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.leavecon)
	e2:SetTarget(s.leavetg)
	e2:SetOperation(s.leaveop)
	c:RegisterEffect(e2)
	--③：对方把场上的效果发动时，以自己场上1张卡为对象才能发动，那个效果无效，作为对象的卡破坏
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE+LOCATION_SZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.chcon)
	e3:SetTarget(s.chtg)
	e3:SetOperation(s.chop)
	c:RegisterEffect(e3)
end
--融合素材
--这张卡只能融合召唤，或者由自身的效果特殊召唤
function s.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
		or (se~=nil and se:GetHandler()==e:GetHandler())
end
function s.mfilter(c,fc)
	return c:IsType(TYPE_MONSTER) and not c:IsHasEffect(6205579)
		and c:IsAttribute(ATTRIBUTE_EARTH+ATTRIBUTE_FIRE) and (c:IsRace(RACE_PYRO) or c:IsRace(RACE_PLANT))
end
function s.fcheck(g,fc,tp,gc,chkf)
	if #g<3 then return false end
	if gc and not g:IsContains(gc) then return false end
	if g:IsExists(aux.TuneMagicianCheckX,1,nil,g,EFFECT_TUNE_MAGICIAN_F) then return false end
	if not aux.MustMaterialCheck(g,tp,EFFECT_MUST_BE_FMATERIAL) then return false end
	if not (chkf==PLAYER_NONE or Duel.GetLocationCountFromEx(tp,tp,g,fc)>0) then return false end
	if aux.FCheckAdditional and not aux.FCheckAdditional(tp,g,fc)
		or aux.FGoalCheckAdditional and not aux.FGoalCheckAdditional(tp,g,fc) then return false end
	--卡名不同
	local t={}
	for tc in aux.Next(g) do
		local code=tc:GetCode()
		if t[code] then return false end
		t[code]=true
	end
	return true
end
function s.fcon(e,g,gc,chkf)
	local tp=e:GetHandlerPlayer()
	if g==nil then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) end
	local c=e:GetHandler()
	local mg=g:Filter(s.mfilter,nil,c)
	if gc and not mg:IsContains(gc) then return false end
	return mg:GetCount()>=3 and mg:CheckSubGroup(s.fcheck,3,mg:GetCount(),c,tp,gc,chkf)
end
function s.fop(e,tp,eg,ep,ev,re,r,rp,gc,chkf)
	local c=e:GetHandler()
	local mg=eg:Filter(s.mfilter,nil,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
	local g=mg:SelectSubGroup(tp,s.fcheck,false,3,mg:GetCount(),c,tp,gc,chkf)
	Duel.SetFusionMaterial(g)
end
--①
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.getsum(c)
	local mg=c:GetMaterial()
	if mg==nil then return 0 end
	local sum=0
	for tc in aux.Next(mg) do
		if tc:IsSetCard(SET_TANGZI) then sum=sum+tc:GetLevel() end
	end
	return sum
end
function s.thfilter(c)
	return c:IsSetCard(SET_TANGZI) and c:IsAbleToHand()
end
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local sum=s.getsum(e:GetHandler())
	if sum>=3 then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,math.floor(sum/2),0,0)
	end
	if sum>=9 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,math.min(sum,9),tp,LOCATION_GRAVE+LOCATION_REMOVED)
	end
end
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	local sum=s.getsum(e:GetHandler())
	--●3以上：合计每有2，选场上1张卡破坏
	if sum>=3 then
		local ct=math.floor(sum/2)
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if g:GetCount()>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local sg=g:Select(tp,1,math.min(ct,g:GetCount()),nil)
			if sg:GetCount()>0 then
				Duel.HintSelection(sg)
				Duel.Destroy(sg,REASON_EFFECT)
			end
		end
	end
	--●9以上：墓地·除外状态最多9张「棠姊」卡回到手卡
	if sum>=9 then
		local tg=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,LOCATION_GRAVE+LOCATION_REMOVED,nil)
		if tg:GetCount()>0 then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local sg=tg:Select(tp,1,math.min(9,tg:GetCount()),nil)
			if sg:GetCount()>0 then
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,sg)
			end
		end
	end
end
--②
function s.leavecon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE+LOCATION_SZONE)
		or c:GetOriginalType()&TYPE_MONSTER~=0
end
function s.leavetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,math.min(3,Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)),0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.leaveop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	--对方选场上3张卡破坏
	local ct=0
	local g=Duel.GetMatchingGroup(aux.TRUE,1-tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()>0 then
		local n=math.min(3,g:GetCount())
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_DESTROY)
		local sg=g:Select(1-tp,n,n,nil)
		if sg:GetCount()>0 then
			ct=Duel.Destroy(sg,REASON_EFFECT)
		end
	end
	--没有把3张卡破坏的场合，自己再选场上最多3张卡送去墓地
	if ct<3 then
		local og=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if og:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local sg=og:Select(tp,1,math.min(3,og:GetCount()),nil)
			if sg:GetCount()>0 then
				Duel.HintSelection(sg)
				Duel.SendtoGrave(sg,REASON_EFFECT)
			end
		end
	end
	--这张卡特殊召唤
	if ft>0 and c:IsLocation(LOCATION_GRAVE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	Duel.RaiseEvent(e:GetHandler(),EVENT_CUSTOM+41601145,e,REASON_EFFECT,tp,tp,0)
end
--③
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	if rp~=1-tp then return false end
	local loc=Duel.GetChainInfo(0,CHAININFO_TRIGGERING_LOCATION)
	return loc~=nil and (loc&LOCATION_ONFIELD)~=0
end
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsOnField() end
	if chk==0 then
		return Duel.IsChainNegatable(ev)
			and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,0,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,1-tp,LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	--那个效果无效
	if Duel.IsChainNegatable(ev) then
		Duel.NegateEffect(ev)
	end
	--作为对象的卡破坏
	if tc and tc:IsRelateToEffect(e) then
		Duel.BreakEffect()
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
