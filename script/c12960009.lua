-- ENIS·共鸣
-- ID: 12960009
-- 字段：ENIS 0x918
local s,id=GetID()
function s.initial_effect(c)
    -- ① 效果
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
    e1:SetTarget(s.tgtg)
    e1:SetOperation(s.tgop)
    c:RegisterEffect(e1)

    -- ② 效果
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCode(EVENT_REMOVE)
    e2:SetRange(LOCATION_REMOVED)
    -- 【修复】卡名一回合一次
    e2:SetCountLimit(1,id+1000) 
    e2:SetTarget(s.tgtg2)
    e2:SetOperation(s.tgop2)
    c:RegisterEffect(e2)
end

-- ① 独立判定过滤
function s.rm_onfield(c) return c:IsSetCard(0x918) and c:IsAbleToRemove() end
function s.rm_spell_trap(c) return c:IsSetCard(0x918) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove() end
function s.rm_removed(c) return c:IsSetCard(0x918) and c:IsAbleToGrave() end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    -- 判断三个分支是否满足条件 且 未使用
    local b1 = Duel.GetFlagEffect(tp, id+1)==0 and Duel.IsExistingMatchingCard(s.rm_onfield,tp,LOCATION_ONFIELD,0,1,nil)
    local b2 = Duel.GetFlagEffect(tp, id+2)==0 and Duel.IsExistingMatchingCard(s.rm_spell_trap,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil)
    local b3 = Duel.GetFlagEffect(tp, id+3)==0 and Duel.IsExistingMatchingCard(s.rm_removed,tp,LOCATION_REMOVED,0,1,nil)
    
    if chk==0 then return b1 or b2 or b3 end
    
    local op=0
    if b1 and b2 and b3 then
        op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3),aux.Stringid(id,4))
    elseif b2 and b3 then 
        op=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))+1
    elseif b3 then 
        op=2
    elseif b1 and b3 then 
        op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,4)) 
        if op==1 then op=2 end
    elseif b1 and b2 then
        op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
    elseif b2 then 
        op=1
    end
    e:SetLabel(op)
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local op=e:GetLabel()
    if op==0 then
        Duel.RegisterFlagEffect(tp, id+1, RESET_PHASE+PHASE_END, 0, 1)
        local g=Duel.SelectMatchingCard(tp,s.rm_onfield,tp,LOCATION_ONFIELD,0,1,1,nil)
        if #g>0 then
            Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
            if Duel.IsExistingMatchingCard(s.rm_removed,tp,LOCATION_REMOVED,0,1,nil) 
                and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
                local sg=Duel.SelectMatchingCard(tp,s.rm_removed,tp,LOCATION_REMOVED,0,1,1,nil)
                if #sg>0 then Duel.SendtoHand(sg,nil,REASON_EFFECT) end
            end
        end
    elseif op==1 then
        Duel.RegisterFlagEffect(tp, id+2, RESET_PHASE+PHASE_END, 0, 1)
        local g=Duel.SelectMatchingCard(tp,s.rm_spell_trap,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,2,nil)
        if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
    elseif op==2 then
        Duel.RegisterFlagEffect(tp, id+3, RESET_PHASE+PHASE_END, 0, 1)
        local g=Duel.SelectMatchingCard(tp,s.rm_removed,tp,LOCATION_REMOVED,0,1,2,nil)
        if #g>0 then
            Duel.SendtoGrave(g,REASON_EFFECT)
            if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
                and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_GRAVE,0,1,nil)
                and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
                local sg=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_GRAVE,0,1,1,nil)
                if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
            end
        end
    end
end

-- ② 目标：加双重拦截
function s.tgtg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFlagEffect(tp, id+1000)==0 end
end
function s.tgop2(e,tp,eg,ep,ev,re,r,rp)
    -- 立即注册标志，绝对防止连锁刷新导致的循环
    Duel.RegisterFlagEffect(tp, id+1000, RESET_PHASE+PHASE_END, 0, 1)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
        if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 
            and Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND,0,1,nil)
            and Duel.SelectYesNo(tp,aux.Stringid(id,6)) then
            local g=Duel.SelectMatchingCard(tp,function(c) return c:IsSetCard(0x918) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_HAND,0,1,1,nil)
            if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
        end
    end
end