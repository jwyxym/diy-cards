--茅屋为秋风所破歌
local s,id=GetID()

function s.initial_effect(c)
	-- ①：以自己墓地的1只「古朝挽歌」融合·同调·超量·连接怪兽为对象才能发动。那只怪兽在自己场上特殊召唤。那之后，对方场上攻击力比那只怪兽高的怪兽返回手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	-- ②：自己的主要阶段，这张卡在墓地存在的场合才能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+100)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end

-- ==================== ① 效果 ====================

function s.spfilter(c,e,tp)
	return c:IsSetCard(0xD57) 
		and c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,0,1-tp,LOCATION_MZONE)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- ★ 核心修复：获取原本攻击力 (GetBaseAttack)
			local atk = tc:GetBaseAttack()
			-- ★ 核心修复：直接抓取对方场上所有符合条件的卡，不弹选框
			local g=Duel.GetMatchingGroup(s.thfilter,tp,0,LOCATION_MZONE,nil,atk)
			if g:GetCount()>0 then
				Duel.BreakEffect()
				Duel.HintSelection(g) -- 给对方展示一下即将弹手的卡
				-- ★ 核心修复：直接把整组卡送回手卡，实现“全部”弹回
				Duel.SendtoHand(g,nil,REASON_EFFECT)
			end
		end
	end
end

-- 原本攻击力 >= atk（因为文本是“比那只怪兽高”，通常包含等于，如果只看大于，请把 >= 改成 >）
function s.thfilter(c,atk)
	return c:IsFaceup() and c:GetBaseAttack() >= atk and c:IsAbleToHand()
end

-- ==================== ② 效果 ====================

function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end

function s.setfilter(c)
	if c:IsLocation(LOCATION_EXTRA) then
		return c:IsFaceup() and c:IsSetCard(0xD57) and c:IsAbleToDeck()
	else
		return c:IsSetCard(0xD57) and c:IsAbleToDeck()
	end
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_REMOVED+LOCATION_EXTRA,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED+LOCATION_EXTRA)
end

function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_REMOVED+LOCATION_EXTRA,0,nil)
	if g:GetCount()>0 then
		local max_count = math.min(5, g:GetCount())
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local sg=g:Select(tp,1,max_count,nil)
		if sg:GetCount()>0 then
			Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
	
	if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) then
		if Duel.SSet(tp,c)~=0 then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			c:RegisterEffect(e1)
		end
	end
end