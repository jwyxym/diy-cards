--真言·圣观世音菩萨
local s,id,o=GetID()
function s.initial_effect(c)
	aux.AddCodeList(c,77097283)
	--发动
	local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.eftg)
	e1:SetOperation(s.efop)
	c:RegisterEffect(e1)        
end
function s.thfilter(c)
	return aux.IsCodeOrListed(c,77097283) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.desfilter(c,tp)
	return c:IsControler(tp) and c:IsOnField()
end
function s.cfilter(c,tp)
	local chk=c:GetColumnGroup():IsExists(s.desfilter,1,nil,1-tp)
	return c:IsFaceup() and c:IsCode(77097283) and chk
end    
function s.eftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    	and (Duel.GetFlagEffect(tp,id)==0 or not e:IsCostChecked()) 
    local b2=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil,tp)
    	and (Duel.GetFlagEffect(tp,id+o)==0 or not e:IsCostChecked())
	if chk==0 then return (b1 or b2) end
    local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,1),1},
		{b2,aux.Stringid(id,2),2})
    e:SetLabel(op)
	if op==1 then
    	if e:IsCostChecked() then
        	e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
            Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
        end
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    elseif op==2 then
    	if e:IsCostChecked() then
        	e:SetCategory(CATEGORY_DESTROY)
            Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END,0,1)
        end
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
    end
end
function s.desfilter0(c,s,tp)
	local seq=c:GetSequence()
	return seq<5 and math.abs(seq-s)==1 and c:IsControler(tp)
end
function s.efop(e,tp,eg,ep,ev,re,r,rp)
    local op=e:GetLabel()
    if op==1 then
    	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then 
        	Duel.SendtoHand(g,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g)
    	end
    elseif op==2 then
    	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_ONFIELD,0,nil,tp)
    	if g:GetCount()>0 then
        	local sg=Group.CreateGroup()
            local dg=Group.CreateGroup()
			for tc in aux.Next(g) do
				local tg=tc:GetColumnGroup():Filter(s.desfilter,nil,1-tp)
                for dc in aux.Next(tg) do
                	local seq=dc:GetSequence()                
                	if seq<5 and dc:IsLocation(LOCATION_MZONE) then 
                		dg=Duel.GetMatchingGroup(s.desfilter0,tp,LOCATION_MZONE,LOCATION_MZONE,nil,seq,dc:GetControler()) 
                	end
                    if seq<5 and dc:IsLocation(LOCATION_SZONE) then 
                		dg=Duel.GetMatchingGroup(s.desfilter0,tp,LOCATION_SZONE,LOCATION_SZONE,nil,seq,dc:GetControler()) 
                	end
                    Group.Merge(sg,dg)
                end     
                Group.Merge(sg,tg)			
			end
        	Duel.Destroy(sg,REASON_EFFECT)
        end
    end
end