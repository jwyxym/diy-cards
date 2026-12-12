-- 未竟之梦
-- ID: 15040062
-- 速攻魔法
-- 「丰川祥子」字段：0xb10
local s,id=GetID()
function s.initial_effect(c)
    -- 卡的发动
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE+CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
    e1:SetHintTiming(0,TIMING_DAMAGE_STEP+TIMING_MAIN_END)
    e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- 特召对象：墓地·除外状态的「丰川祥子」怪兽
function s.spfilter(c,e,tp)
    return c:IsSetCard(0xb10) and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- 目标检查
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end

-- 操作
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    -- 宣言「晚安，祥子」
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
    if op==1 then return end -- 如果选择取消/不宣言，则效果不处理

    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
    local tc=g:GetFirst()
    if not tc then return end
    
    if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
        -- 之后，可以把和那只怪兽相同纵列的卡全部无效并破坏
        local cg=tc:GetColumnGroup()
        if cg:GetCount()>0 then
            -- 此处按文本执行，包含那只怪兽自身以及同列的所有卡片。若你希望只破坏其他卡片，可取消下一行的注释。
            -- cg:RemoveCard(tc)
            if cg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
                Duel.BreakEffect()
                
                -- 无效化效果
                local dg=Group.CreateGroup()
                local cc=cg:GetFirst()
                while cc do
                    if cc:IsDestructable() and cc:IsLocation(LOCATION_ONFIELD) then
                        dg:AddCard(cc)
                    end
                    cc=cg:GetNext()
                end

                if #dg>0 then
                    local oc=dg:GetFirst()
                    while oc do
                        local e1=Effect.CreateEffect(e:GetHandler())
                        e1:SetType(EFFECT_TYPE_SINGLE)
                        e1:SetCode(EFFECT_DISABLE)
                        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
                        oc:RegisterEffect(e1)
                        local e2=Effect.CreateEffect(e:GetHandler())
                        e2:SetType(EFFECT_TYPE_SINGLE)
                        e2:SetCode(EFFECT_DISABLE_EFFECT)
                        e2:SetValue(RESET_TURN_SET)
                        e2:SetReset(RESET_EVENT+RESETS_STANDARD)
                        oc:RegisterEffect(e2)
                        oc=dg:GetNext()
                    end
                    -- 破坏卡片
                    Duel.Destroy(dg,REASON_EFFECT)
                end
            end
        end
    end
end