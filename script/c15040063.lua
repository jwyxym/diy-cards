-- 交织的乐章
-- ID: 15040063
-- 通常魔法卡
local s,id=GetID()
function s.initial_effect(c)
    -- 增加这五张卡的卡名记述
    aux.AddCodeList(c, 15040070, 15040037, 58850000, 72610521, 72610515)

    -- 卡的发动
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
    e0:SetTarget(s.target)
    e0:SetOperation(s.activate)
    c:RegisterEffect(e0)
end

-- 判定各个选项是否可用
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    -- 1. 迷路的乐队
    local b1 = Duel.IsExistingMatchingCard(s.thfilter1, tp, LOCATION_DECK, 0, 1, nil) 
               and Duel.GetLocationCount(tp, LOCATION_SZONE)>0
    -- 2. 赞颂音乐的人偶
    local b2 = Duel.IsExistingMatchingCard(s.thfilter2, tp, LOCATION_DECK, 0, 1, nil)
    -- 3. 梦想无限大！
    local b3 = Duel.IsExistingMatchingCard(s.thfilter3, tp, LOCATION_DECK, 0, 1, nil) 
               and Duel.GetLocationCount(tp, LOCATION_MZONE)>0
    -- 4. millsage
    local b4 = Duel.IsExistingMatchingCard(s.thfilter4, tp, LOCATION_DECK, 0, 1, nil)
    -- 5. Homticom
    local b5 = Duel.IsExistingMatchingCard(s.thfilter5, tp, LOCATION_DECK, 0, 1, nil)

    if chk==0 then return b1 or b2 or b3 or b4 or b5 end

    local ops = {}
    local opval = {}
    if b1 then
        ops[#ops+1] = aux.Stringid(id, 1)
        opval[#opval+1] = 1
    end
    if b2 then
        ops[#ops+1] = aux.Stringid(id, 2)
        opval[#opval+1] = 2
    end
    if b3 then
        ops[#ops+1] = aux.Stringid(id, 3)
        opval[#opval+1] = 3
    end
    if b4 then
        ops[#ops+1] = aux.Stringid(id, 4)
        opval[#opval+1] = 4
    end
    if b5 then
        ops[#ops+1] = aux.Stringid(id, 5)
        opval[#opval+1] = 5
    end

    local sel = opval[Duel.SelectOption(tp, table.unpack(ops))+1]
    e:SetLabel(sel)

    -- 提示类别
    if sel == 2 or sel == 4 or sel == 5 then
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    elseif sel == 3 then
        Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
    end
end

-- 执行选定的效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local sel = e:GetLabel()
    if sel == 1 then
        s.op1(e,tp,eg,ep,ev,re,r,rp)
    elseif sel == 2 then
        s.op2(e,tp,eg,ep,ev,re,r,rp)
    elseif sel == 3 then
        s.op3(e,tp,eg,ep,ev,re,r,rp)
    elseif sel == 4 then
        s.op4(e,tp,eg,ep,ev,re,r,rp)
    elseif sel == 5 then
        s.op5(e,tp,eg,ep,ev,re,r,rp)
    end
end

-- 过滤器
-- 1. 迷路的乐队 (15040070)
function s.thfilter1(c) return aux.IsCodeListed(c,15040070) and c:IsType(TYPE_MONSTER) end
-- 2. 赞颂音乐的人偶 (15040037)
function s.thfilter2(c) return aux.IsCodeListed(c,15040037) and c:IsType(TYPE_MONSTER) end
function s.spfilter2(c,e,tp) return aux.IsCodeListed(c,15040037) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
-- 3. 梦想无限大！ (58850000)
function s.thfilter3(c) return aux.IsCodeListed(c,58850000) and c:IsType(TYPE_MONSTER) end
function s.spfilter3(c,e,tp) return aux.IsCodeListed(c,58850000) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
-- 4. millsage (72610521)
function s.thfilter4(c) return aux.IsCodeListed(c,72610521) and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER) end
function s.spfilter4(c,e,tp) return aux.IsCodeListed(c,72610521) and c:IsType(TYPE_MONSTER) end
-- 5. Homticom (69e)
function s.thfilter5(c) return c:IsSetCard(0x69e) and c:IsType(TYPE_MONSTER) end
function s.spfilter5(c) return c:IsType(TYPE_UNION) end
-- 超量素材
function s.ovfilter(c) return c:IsType(TYPE_XYZ) and c:GetOverlayCount()>0 end

-- 选项1：迷路的乐队
function s.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
    local g=Duel.SelectMatchingCard(tp,s.thfilter1,tp,LOCATION_DECK,0,1,1,nil)
    local tc=g:GetFirst()
    if tc and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
        Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
        local e0=Effect.CreateEffect(e:GetHandler())
        e0:SetType(EFFECT_TYPE_SINGLE)
        e0:SetCode(EFFECT_CHANGE_TYPE)
        e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        e0:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
        e0:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
        tc:RegisterEffect(e0)

        -- 检查场上表侧魔陷数量（修改：改为 >= 3）
        local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_SZONE,0,nil)
        if mg:GetCount()>=3 then
            local hg=Duel.GetMatchingGroup(s.thfilter1,tp,LOCATION_HAND,0,nil)
            if #hg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,6)) then
                Duel.BreakEffect()
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
                local sg=hg:Select(tp,1,1,nil)
                if #sg>0 then Duel.Summon(tp,sg:GetFirst(),true,nil) end
            end
        end
    end
end

-- 选项2：赞颂音乐的人偶
function s.op2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter2,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
    local xyzg=Duel.GetMatchingGroup(s.ovfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
    if #xyzg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,7)) then
        Duel.BreakEffect()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
        local xyz=xyzg:Select(tp,1,1,nil):GetFirst()
        if xyz then
            xyz:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
            local spg=Duel.GetMatchingGroup(s.spfilter2,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp)
            if #spg>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
                Duel.BreakEffect()
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
                local sg=spg:Select(tp,1,1,nil)
                if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
            end
        end
    end
end

-- 选项3：梦想无限大！
function s.op3(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.thfilter3,tp,LOCATION_DECK,0,1,1,nil)
    local tc=g:GetFirst()
    if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
        if Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 then
            local spg=Duel.GetMatchingGroup(s.spfilter3,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp)
            if #spg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,8)) then
                Duel.BreakEffect()
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
                local sc=spg:Select(tp,1,1,nil):GetFirst()
                if sc then
                    -- 选择召唤位置
                    local op=Duel.SelectOption(tp,aux.Stringid(id,9),aux.Stringid(id,10))
                    local target_p = (op==0) and tp or (1-tp)
                    if Duel.GetLocationCount(target_p,LOCATION_MZONE)>0 then
                        Duel.SpecialSummon(sc,0,tp,target_p,false,false,POS_FACEUP)
                    end
                end
            end
        end
    end
end

-- 选项4：millsage
function s.op4(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter4,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
    if Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,0,1,nil,72610515) then
        local spg=Duel.GetMatchingGroup(s.spfilter4,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp)
        if #spg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,11)) then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
            local sc=spg:Select(tp,1,1,nil):GetFirst()
            if sc and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
                -- 无视召唤条件
                if Duel.SpecialSummon(sc,0,tp,tp,true,false,POS_FACEUP)>0 then
                    -- 使用 EFFECT_CANNOT_TRIGGER 完全禁止发动效果
                    local e1=Effect.CreateEffect(e:GetHandler())
                    e1:SetType(EFFECT_TYPE_SINGLE)
                    e1:SetCode(EFFECT_CANNOT_TRIGGER)
                    e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
                    sc:RegisterEffect(e1)
                end
            end
        end
    end
end

-- 选项5：Homticom
function s.op5(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter5,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
    local ug=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_ONFIELD,0,nil,TYPE_UNION)
    if ug:GetCount()>=2 then
        local spg=Duel.GetMatchingGroup(s.spfilter5,tp,LOCATION_HAND+LOCATION_GRAVE,0,nil)
        if #spg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,12)) then
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
            local sc=spg:Select(tp,1,1,nil):GetFirst()
            if sc then
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
                local tg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
                if #tg>0 then
                    local target=tg:Select(tp,1,1,nil):GetFirst()
                    if target then
                        Duel.Equip(tp,sc,target)
                        local e1=Effect.CreateEffect(e:GetHandler())
                        e1:SetType(EFFECT_TYPE_EQUIP)
                        e1:SetCode(EFFECT_UPDATE_ATTACK)
                        e1:SetValue(500)
                        sc:RegisterEffect(e1)
                    end
                end
            end
        end
    end
end