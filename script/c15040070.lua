-- 迷路的乐队
-- ID: 15040070
-- 通常魔法
local s,id=GetID()
function s.initial_effect(c)
    -- 声明卡名记述关系
    aux.AddCodeList(c, 15040070)

    -- ① 从卡组·墓地把1张记述怪兽加入手卡。只有对方场上有怪兽的场合，可再从卡组把1只当作永续陷阱卡表侧放置。
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    -- ② 把这个回合没有送去墓地的这张卡除外，以自己墓地·除外1只记述怪兽为对象，加入手卡。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCountLimit(1,id+1000)
    e2:SetCost(s.recost)
    e2:SetTarget(s.retg)
    e2:SetOperation(s.reop)
    c:RegisterEffect(e2)
end

-- ① 检索对象：记述「迷路的乐队」的怪兽
function s.thfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ① 放置对象：记述「迷路的乐队」的怪兽（放在魔陷区）
function s.setfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER)
end

-- ① 目标
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

-- ① 操作
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end

    -- 只有对方场上才有怪兽存在（自己场上没有怪兽，且对方场上有怪兽）
    if Duel.GetFieldGroupCount(tp, LOCATION_MZONE, 0)==0 and Duel.GetFieldGroupCount(tp, 0, LOCATION_MZONE)>0 then
        if Duel.GetLocationCount(tp, LOCATION_SZONE)>0 
           and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
           and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
            
            Duel.BreakEffect()
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
            local sg=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
            local tc=sg:GetFirst()
            if tc then
                -- 放置到魔陷区
                Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
                -- 将其类型变为永续陷阱
                local e1=Effect.CreateEffect(e:GetHandler())
                e1:SetType(EFFECT_TYPE_SINGLE)
                e1:SetCode(EFFECT_CHANGE_TYPE)
                e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
                e1:SetValue(TYPE_TRAP+TYPE_CONTINUOUS)
                e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
                tc:RegisterEffect(e1)
            end
        end
    end
end

-- ② Cost：除外这张卡（且要求不是本回合送去墓地的）
function s.recost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then 
        -- GetTurnID 记录的是卡片进入该区域时的回合数
        -- 如果等于当前回合，说明是本回合进墓地的，不能除外发动
        return c:IsAbleToRemoveAsCost() and c:GetTurnID()~=Duel.GetTurnCount() 
    end
    Duel.Remove(c,POS_FACEUP,REASON_COST)
end

-- ② 对象：墓地/除外状态的记述怪兽
function s.refilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.retg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and chkc:IsControler(tp) and s.refilter(chkc) end
    if chk==0 then return Duel.IsExistingTarget(s.refilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectTarget(tp,s.refilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end

-- ② 操作：加入手卡
function s.reop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.SendtoHand(tc,nil,REASON_EFFECT)
    end
end