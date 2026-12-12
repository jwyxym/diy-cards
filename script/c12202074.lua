--地下偶像发掘人
local s,id,o=GetID()
function s.initial_effect(c)
	--①：召唤·特殊召唤的场合，翻卡直到「地下偶像」仪式怪兽出现，把它当作永续陷阱卡放置
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	--②：自己·对方的回合，把这张卡解放，把岩石族仪式怪兽卡当作以这张卡为素材的仪式召唤作特殊召唤（或代替把场上1张卡返回手卡）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.cost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
--①
function s.rtfilter(c)
	local t=c:GetOriginalType()
	return c:IsSetCard(0xa05) and t&TYPE_MONSTER~=0 and t&TYPE_RITUAL~=0
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local dg=Duel.GetDecktopGroup(tp,Duel.GetFieldGroupCount(tp,LOCATION_DECK,0))
	if dg:GetCount()==0 then return end
	local reveal=Group.CreateGroup()
	local tc=nil
	local tmp=dg:GetFirst()
	while tmp do
		reveal:AddCard(tmp)
		if s.rtfilter(tmp) then tc=tmp break end
		tmp=dg:GetNext()
	end
	--一次公开翻开的那些卡
	Duel.ConfirmDecktop(tp,reveal:GetCount())
	if tc and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
			reveal:RemoveCard(tc)
			local e1=Effect.CreateEffect(c)
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		end
	end
	if reveal:GetCount()>0 then
		Duel.SendtoDeck(reveal,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
--②
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	Duel.Release(e:GetHandler(),REASON_COST)
end
function s.ssfilter(c,e,tp)
	if c:IsLocation(LOCATION_SZONE) then
		return c:IsFaceup() and c:GetOriginalRace()==RACE_ROCK and c:GetOriginalType()&TYPE_RITUAL~=0
	else
		return c:IsRace(RACE_ROCK) and c:IsType(TYPE_RITUAL) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
	end
end
--带王家长眠之谷判断的版本（墓地卡不能作为移动源时排除）
function s.ssnvg(c,e,tp)
	return aux.NecroValleyFilter(aux.TRUE)(c) and s.ssfilter(c,e,tp)
end
--自己场上表侧表示的岩石族仪式怪兽卡（代替条件）
--被当作怪兽使用的魔法·陷阱卡不算怪兽卡：原本种类必须含怪兽
--怪兽区：看当前种族与当前类型；其他区域（魔陷区・灵摆区・场地区）：看原本种族与原本类型
function s.rockrit(c)
	if not c:IsFaceup() then return false end
	if c:IsLocation(LOCATION_MZONE) then
		return c:GetOriginalType()&TYPE_MONSTER~=0
			and c:IsRace(RACE_ROCK) and c:IsType(TYPE_RITUAL)
	end
	return c:GetOriginalRace()==RACE_ROCK and c:GetOriginalType()&TYPE_RITUAL~=0
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	--发动时不检查怪兽区空位：代价是解放这张卡自己，解放后必然空出一格；空位在结算时再检查
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.ssnvg,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_SZONE,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_SZONE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local alt=Duel.IsExistingMatchingCard(s.rockrit,tp,LOCATION_MZONE+LOCATION_SZONE+LOCATION_PZONE+LOCATION_FZONE,0,1,nil)
	if alt and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	else
		--结算时检查怪兽区空位
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.ssnvg,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_SZONE,0,1,1,nil,e,tp)
		local tc=g:GetFirst()
		if tc then
			--把解放的这张卡登记为这次仪式召唤的素材
			local mat=Group.CreateGroup()
			mat:AddCard(e:GetHandler())
			tc:SetMaterial(mat)
			if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)~=0 then
				tc:CompleteProcedure()
			end
		end
	end
end