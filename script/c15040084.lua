-- 永恒的日与月
-- ID: 15040084
-- 「千早爱音」字段：0xb12
-- 「丰川祥子」字段：0xb10
local s,id=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()

    -- 同调召唤限制：「千早爱音」或「丰川祥子」调整 + 调整以外的「千早爱音」或「丰川祥子」怪兽
    aux.AddSynchroProcedure(c, s.tunerfilter, s.nontunerfilter, 1)

    -- ① 这张卡同调召唤的场合才能发动。这张卡除外。那之后，可以丢弃1张手卡，从以下效果选1个适用。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE+CATEGORY_HANDES+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL) -- 决斗中只能使用1次
    e1:SetCondition(s.spcon)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- ② 这张卡在除外状态，自己场上有天使族融合怪兽特殊召唤的场合才能发动。这张卡特殊召唤。那之后，攻守变成2500。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetRange(LOCATION_REMOVED)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,id+1000) -- 1回合1次
    e2:SetCondition(s.spcon2)
    e2:SetTarget(s.sptg2)
    e2:SetOperation(s.spop2)
    c:RegisterEffect(e2)
end

-- 同调素材过滤
function s.tunerfilter(c)
    return c:IsType(TYPE_TUNER) and (c:IsSetCard(0xb12) or c:IsSetCard(0xb10))
end
function s.nontunerfilter(c)
    return not c:IsType(TYPE_TUNER) and (c:IsSetCard(0xb12) or c:IsSetCard(0xb10))
end

-- ① 条件与目标
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end

-- ① 辅助过滤：选项1「丰川祥子」怪兽特召对象
function s.spfilter1(c,e,tp)
    if not (c:IsSetCard(0xb10) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)) then return false end
    if c:IsLocation(LOCATION_EXTRA) and not c:IsFaceup() then return false end
    return true
end
-- ① 辅助过滤：选项2「千早爱音」怪兽送墓对象
function s.gfilter2(c)
    if not (c:IsSetCard(0xb12) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()) then return false end
    if c:IsLocation(LOCATION_EXTRA) and not c:IsFaceup() then return false end
    return true
end

-- ① 操作
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()

    -- 注册结束阶段清理/自肃效果
    local e_end=Effect.CreateEffect(c)
    e_end:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e_end:SetCode(EVENT_PHASE+PHASE_END)
    e_end:SetCountLimit(1)
    e_end:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    e_end:SetCondition(s.endcon)
    e_end:SetOperation(s.endop)
    e_end:SetReset(RESET_PHASE+PHASE_END)
    Duel.RegisterEffect(e_end,tp)

    -- 将这张卡除外
    if c:IsRelateToEffect(e) and Duel.Remove(c,POS_FACEUP,REASON_EFFECT)~=0 then
        -- 判断两个选项是否可用
        local b1 = Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
        local b2 = Duel.IsExistingMatchingCard(s.gfilter2,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_REMOVED,0,1,nil)

        -- 若有可用选项且手卡可丢，则询问是否丢弃手卡
        if (b1 or b2) and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) then
            if Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
                Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT+REASON_DISCARD)
                Duel.BreakEffect()

                local op=0
                if b1 and b2 then
                    op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))+1
                elseif b1 then
                    op=1
                else
                    op=2
                end

                if op==1 then
                    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
                    local g=Duel.SelectMatchingCard(tp,s.spfilter1,tp,LOCATION_DECK+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
                    if #g>0 then
                        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
                    end
                elseif op==2 then
                    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
                    local g=Duel.SelectMatchingCard(tp,s.gfilter2,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_EXTRA+LOCATION_REMOVED,0,1,1,nil)
                    if #g>0 then
                        Duel.SendtoGrave(g,REASON_EFFECT)
                    end
                end
            end
        end
    end
end

-- ① 结束阶段条件与操作
function s.epfilter(c)
    return c:IsType(TYPE_MONSTER) and (c:IsSetCard(0xb10) or c:IsSetCard(0xb12))
end
function s.endcon(e,tp,eg,ep,ev,re,r,rp)
    return not Duel.IsExistingMatchingCard(s.epfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.endfilter(c)
    return c:IsType(TYPE_MONSTER) and not (c:IsRace(RACE_FAIRY) or c:IsRace(RACE_FIEND))
end
function s.endop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.endfilter,tp,LOCATION_MZONE,0,nil)
    if #g>0 then
        Duel.SendtoGrave(g,REASON_EFFECT)
    end
end

-- ② 条件：自己场上有天使族融合怪兽特殊召唤
function s.fufilter(c,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsType(TYPE_FUSION) and c:IsRace(RACE_FAIRY)
end
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(s.fufilter,1,nil,tp)
end

-- ② 目标与操作
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK_FINAL)
        e1:SetValue(2500)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        c:RegisterEffect(e1)
        local e2=e1:Clone()
        e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
        c:RegisterEffect(e2)
    end
end