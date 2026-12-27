--熔火吐息
local s,id=GetID()
function s.initial_effect(c)
	-- 注册有「阿莱克丝塔萨」的卡名记述
	aux.AddCodeList(c,44990600)

	-- ① 对方把怪兽·魔法·陷阱卡的效果发动时：无效并破坏，给与1500伤害
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id+1000)   -- 与②共用同一编号
	e1:SetCondition(s.negcon)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)

	-- ② 自己基本分是对方以下的场合，把墓地的这张卡除外，回收记述的魔法·陷阱
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+1000)   -- ①②其中任意1个，1回合1次
	e2:SetCondition(s.thcon)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end

-- 卡名记述判定（与 44990600~608 同口径）
function s.listed(c)
	if aux.IsCodeListed then return aux.IsCodeListed(c,44990600) end
	if c.ListsCode then return c:ListsCode(44990600) end
	return c:IsCode(44990600)
end

-- ① 条件用的两种场上判定
function s.fusfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_FUSION) and s.listed(c)
end
function s.alexfilter(c)
	return c:IsFaceup() and c:IsCode(44990600)
end

function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and Duel.IsChainDisablable(ev)
		and Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local tc=re:GetHandler()
	if tc and tc:IsDestructable() and tc:IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	end
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1500)
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.NegateActivation(ev) then return end
	local tc=re:GetHandler()
	if tc and tc:IsRelateToEffect(re) then
		Duel.Destroy(tc,REASON_EFFECT)
	end
	-- 自己场上有「阿莱克丝塔萨」存在的场合，可以作为代替把双方基本分折半
	if Duel.IsExistingMatchingCard(s.alexfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		local lp=math.ceil((Duel.GetLP(tp)+Duel.GetLP(1-tp))/2)
		Duel.SetLP(tp,lp)
		Duel.SetLP(1-tp,lp)
	else
		Duel.Damage(1-tp,1500,REASON_EFFECT)
	end
end

-- ②
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetLP(tp)<=Duel.GetLP(1-tp)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if c.IsAbleToRemoveAsCost then return c:IsAbleToRemoveAsCost() end
		return c:IsAbleToRemove()
	end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.thfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and s.listed(c) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
