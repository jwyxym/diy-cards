-- 蛇葬的巨岐蜥·魔蜥义豪
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
  
	aux.AddSynchroMixProcedure(c,s.matfilter1,nil,nil,s.matfilter2,1,99)
end


function s.matfilter1(c,syncard)
	return c:IsTuner(syncard) 
		or (c:IsType(TYPE_NORMAL) and c:IsControler(syncard:GetControler()))
end


function s.matfilter2(c,syncard)
	return c:IsNotTuner(syncard)
end