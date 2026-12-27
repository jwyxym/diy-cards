-- 真 反转世界！
-- ID密码：36035013
local s,id,o=GetID()
function s.initial_effect(c)
  
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	
 
	if not s.global_data then
		s.global_data = {}
	end
end


function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCurrentPhase()==PHASE_MAIN1 and Duel.GetTurnPlayer()==tp and not Duel.CheckPhaseActivity()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
  
		return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 
			and Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>0
			and not s.global_data[tp] and not s.global_data[1-tp]
	end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,PLAYER_ALL,LOCATION_DECK)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	
   
	local deck1=Duel.GetFieldGroup(tp,LOCATION_DECK,0)
	local deck2=Duel.GetFieldGroup(1-tp,LOCATION_DECK,0)
	
	if #deck1==0 or #deck2==0 then return end
	

	if not s.global_data then
		s.global_data = {}
	end
	

	local save1 = {}
	for i, card in ipairs(deck1) do
		save1[i] = card:GetCode()
	end
	
	local save2 = {}
	for i, card in ipairs(deck2) do
		save2[i] = card:GetCode()
	end
	

	s.global_data[tp] = save1
	s.global_data[1-tp] = save2
	s.global_data["owner"] = tp 
	s.global_data["turn"] = Duel.GetTurnCount() 
	s.global_data["active"] = true
	

	Duel.SendtoDeck(deck1,1-tp,SEQ_DECKSHUFFLE,REASON_EFFECT)
	Duel.SendtoDeck(deck2,tp,SEQ_DECKSHUFFLE,REASON_EFFECT)
	
  
	Duel.ShuffleDeck(tp)
	Duel.ShuffleDeck(1-tp)
	
   
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetCondition(s.returncon)
	e1:SetOperation(s.returnop)
	e1:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN,2) 
	Duel.RegisterEffect(e1,tp)
	

	local e2=e1:Clone()
	Duel.RegisterEffect(e2,1-tp)
end

function s.returncon(e,tp,eg,ep,ev,re,r,rp)

	if not s.global_data or not s.global_data["active"] then return false end
	
	local owner = s.global_data["owner"]
	local startTurn = s.global_data["turn"]
	local curTurn = Duel.GetTurnCount()
	local curPlayer = Duel.GetTurnPlayer()
	

	if curTurn == startTurn + 1 and curPlayer == 1 - owner and Duel.GetCurrentPhase() == PHASE_END then
   
		if s.global_data[owner] and s.global_data[1-owner] then
			return true
		end
	end
	return false
end

function s.returnop(e,tp,eg,ep,ev,re,r,rp)
	if not s.global_data or not s.global_data["active"] then return end
	
	local owner = s.global_data["owner"]
	local save1 = s.global_data[owner]  
	local save2 = s.global_data[1-owner]  
	
	if not save1 or not save2 then return end
	
 
	local current1 = Duel.GetFieldGroup(owner, LOCATION_DECK, 0)
	local current2 = Duel.GetFieldGroup(1-owner, LOCATION_DECK, 0)
	
  
	if #current1 > 0 then
		Duel.SendtoDeck(current1, 1-owner, SEQ_DECKSHUFFLE, REASON_EFFECT)
	end
	if #current2 > 0 then
		Duel.SendtoDeck(current2, owner, SEQ_DECKSHUFFLE, REASON_EFFECT)
	end
	

	Duel.ShuffleDeck(owner)
	Duel.ShuffleDeck(1-owner)
	

	s.global_data = {}
	
 
	Duel.Hint(HINT_CARD, 0, id)

end