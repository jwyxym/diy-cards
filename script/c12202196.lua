--地下偶像制作人
local s,id,o=GetID()
function s.initial_effect(c)
	--召唤手续：不能通常召唤，自己场上有岩石族仪式怪兽卡表侧表示存在的场合可以特殊召唤
	c:EnableReviveLimit()
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_HAND)
	e0:SetCondition(s.spcon0)
	c:RegisterEffect(e0)
	--①：自己·对方的回合，把岩石族融合怪兽融合召唤（代替分支：能两者时才询问）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)
	--②：被送去墓地的场合，把卡组1张「地下偶像」魔法·陷阱卡送去墓地才能发动，这张卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
--召唤手续的条件：签名是 (e,c)，用 c:GetControler() 取玩家
function s.spcon0(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
	return Duel.IsExistingMatchingCard(s.rockrit,tp,LOCATION_MZONE+LOCATION_SZONE+LOCATION_PZONE+LOCATION_FZONE,0,1,nil)
end
--自己场上表侧表示的岩石族仪式怪兽卡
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
--①
--魔法与陷阱区域表侧表示的怪兽卡也能作为融合素材（原本种类含怪兽）
function s.szmat(c)
	return c:IsFaceup() and c:GetOriginalType()&TYPE_MONSTER~=0
end
function s.getmat(tp)
	local mg=Duel.GetFusionMaterial(tp)
	mg:Merge(Duel.GetMatchingGroup(s.szmat,tp,LOCATION_SZONE,0,nil))
	return mg
end
function s.ffilter(c,e,tp,m,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_ROCK)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end
function s.canfus(e,tp)
	local mg=s.getmat(tp)
	return Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,tp)
end
--有表侧岩石族仪式怪兽卡，并且场上有可以返回手卡的卡
function s.canalt(tp)
	return Duel.IsExistingMatchingCard(s.rockrit,tp,LOCATION_MZONE+LOCATION_SZONE+LOCATION_PZONE+LOCATION_FZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		--没有岩石族怪兽卡且不能融合时不能发动
		return s.canfus(e,tp)
			or Duel.IsExistingMatchingCard(s.rockrit,tp,LOCATION_MZONE+LOCATION_SZONE+LOCATION_PZONE+LOCATION_FZONE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.dohand(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
function s.dofus(e,tp)
	local mg=s.getmat(tp)
	local chkf=tp
	local sg=Duel.GetMatchingGroup(s.ffilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg,chkf)
	if sg:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=sg:Select(tp,1,1,nil):GetFirst()
	local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
	if mat:GetCount()==0 then return end
	tc:SetMaterial(mat)
	Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
	Duel.BreakEffect()
	if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)~=0 then
		tc:CompleteProcedure()
 	end
end
function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local canfus=s.canfus(e,tp)
	local canalt=s.canalt(tp)
	if canfus and canalt then
		--两者都可：询问是否代替
		if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			s.dohand(tp)
		else
			s.dofus(e,tp)
		end
	elseif canalt then
		--只能代替：不询问，直接返回手卡
		s.dohand(tp)
	elseif canfus then
		--只能融合：不询问，直接融合召唤
		s.dofus(e,tp)
	end
end
--②
function s.thcostfilter(c)
	return c:IsSetCard(0xa05) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thcostfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.thcostfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsRelateToEffect(e) and c:IsAbleToHand() end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsAbleToHand() then
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,c)
	end
end