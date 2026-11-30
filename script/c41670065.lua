--龙洄之初曦·薇丝佩拉
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,41670000)
	c:EnableReviveLimit()
	--① 双方回合，手卡·场上：把自己场上·墓地1张「龙洄」卡除外，之后可以进行1次同调召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_BATTLE_START)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sytg)
	e1:SetOperation(s.syop)
	c:RegisterEffect(e1)
	--② 双方准备阶段，除外状态：回到手卡，素材回卡组，仪式召唤灵魂仪式怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_REMOVED)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCountLimit(1,id+1)
	e2:SetCondition(s.rtcon)
	e2:SetTarget(s.rttg)
	e2:SetOperation(s.rtop)
	c:RegisterEffect(e2)
	--② 这张卡被除外的场合也能发动
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCountLimit(1,id+1)
	e3:SetCondition(s.rtcon)
	e3:SetTarget(s.rttg)
	e3:SetOperation(s.rtop)
	c:RegisterEffect(e3)
end
--②
--里侧除外不能发动，因此要求正面表示
function s.rtcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()
end
function s.ritfilter(c,e,tp)
	return c:IsType(TYPE_RITUAL) and c:IsType(TYPE_SPIRIT)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.mfilter(c,tc)
	--连接怪兽·超量怪兽没有等级，不能作为仪式召唤的素材
	return c~=tc and c:IsType(TYPE_MONSTER) and c:GetLevel()>0 and c:IsAbleToDeck()
end
function s.levelcheck(tc,tp,extra)
	local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,tc)
	return mg:GetSum(Card.GetLevel)+(extra or 0)>=tc:GetLevel()
end
function s.rttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		--这张卡会先回到手卡，也能作为回到卡组的素材
		local extra=c:IsAbleToHand() and c:GetLevel() or 0
		local g=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_HAND,0,nil,e,tp)
		for tc in aux.Next(g) do
			if s.levelcheck(tc,tp,extra) then return true end
		end
		--这张卡回到手卡后也可以作为要仪式召唤的灵魂仪式怪兽
		return c:IsAbleToHand() and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_SPIRIT)
			and s.levelcheck(c,tp,0)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.rtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() then
		if Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,c)
		end
	end
	local g=Duel.GetMatchingGroup(s.ritfilter,tp,LOCATION_HAND,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local lv=tc:GetLevel()
	local mg=Duel.GetRitualMaterial(tp):Filter(s.mfilter,nil,tc)
	if mg:GetCount()==0 then return end
	--与御巫神乐相同的选素材逻辑：等级合计达到要求时自动结束选择
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local sg=mg:SelectSubGroup(tp,Auxiliary.RitualCheck,true,1,lv,tp,tc,lv,"Greater")
	if not sg or sg:GetCount()==0 then return end
	if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
	if tc:IsLocation(LOCATION_HAND) then
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		if tc:IsLocation(LOCATION_MZONE) then tc:CompleteProcedure() end
	end
end
--①
function s.rmfilter(c)
	return c:IsSetCard(0xe9b) and c:IsAbleToRemove()
end
function s.sytg(e,tp,eg,ep,ev,re,r,rp,chk)
	--除外是效果处理，之后“可以进行”同调召唤，因此不要求同调召唤必须可行
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.splimit(e,c)
	return c~=nil and not c:IsSetCard(0xe9b)
end
function s.syop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--效果处理：自己场上·墓地1张「龙洄」卡除外
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local rg=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	if rg:GetCount()>0 then
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	end
	local sg=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil,nil)
	if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sc=sg:Select(tp,1,1,nil):GetFirst()
		if sc then Duel.SynchroSummon(tp,sc,nil) end
	end
	--自肃：放在同调召唤步骤之后，不挡当次同调；不进行同调召唤也适用
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
