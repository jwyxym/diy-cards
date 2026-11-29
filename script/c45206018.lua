--邦友的酒
local s,id=GetID()
function s.initial_effect(c)
	-- 卡片发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)

	-- ① 怪兽的效果发动时，场上表侧怪兽的表示形式变更（必发，无次数限制，二速连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_QUICK_F)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_SZONE)
	-- ★ 核心：初始 Label 设为 0，用来记录播放进度
	e1:SetLabel(0)
	e1:SetCondition(s.poscon)
	e1:SetOperation(s.posop)
	c:RegisterEffect(e1)
end

-- ================= ① 效果 =================

function s.poscon(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsActiveType(TYPE_MONSTER) then return false end
	return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end

function s.posop(e,tp,eg,ep,ev,re,r,rp)
	-- ★ 核心：取出当前的进度，并 +1
	local current_line = e:GetLabel() + 1
	local max_lines = 10 -- 你有 10 句台词（str2 到 str11）
	
	-- 如果超过 10 句，就循环回第 1 句
	if current_line > max_lines then
		current_line = 1
	end
	
	-- 把新的进度存进去
	e:SetLabel(current_line)
	
	-- 播放台词
	Duel.Hint(HINT_MESSAGE, tp, aux.Stringid(id, current_line))

	-- 抓取表侧的怪兽并翻转表示形式
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		local pos=tc:GetPosition()
		if pos & POS_FACEUP_ATTACK ~= 0 then
			Duel.ChangePosition(tc, POS_FACEUP_DEFENSE)
		elseif pos & POS_FACEUP_DEFENSE ~= 0 then
			Duel.ChangePosition(tc, POS_FACEUP_ATTACK)
		end
		tc=g:GetNext()
	end
end

return s
