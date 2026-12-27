-- 无休止的噩梦
-- ID: 15040030
-- 速攻魔法卡
local s,id=GetID()
function s.initial_effect(c)
    -- 卡的发动（包含①的处理）
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DRAW)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)

    -- ② 对方结束阶段发动。选自己1张手卡丢弃，墓地的这张卡回到手卡。
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,3))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_HANDES)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_PHASE+PHASE_END)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1)
    e2:SetCondition(s.retcon)
    e2:SetTarget(s.rettg)
    e2:SetOperation(s.retop)
    c:RegisterEffect(e2)
end

-- ① 过滤函数
-- 特召对象：自己墓地·除外的「千早爱音」怪兽
function s.spfilter(c,e,tp)
    return c:IsSetCard(0xb12) and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 同调对象：额外卡组的「千早爱音」同调怪兽
function s.synfilter(c,tp)
    return c:IsSetCard(0xb12) and c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(nil)
end
-- 检索对象：有「无休止的噩梦」记述的怪兽
function s.thfilter(c)
    return aux.IsCodeListed(c, 15040030) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end

-- ① 目标检查（选择效果）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED)
            and chkc:IsControler(tp) and s.spfilter(chkc,e,tp)
    end

    -- 选项1：墓地·除外有可特召的「千早爱音」怪兽，且该选项本回合未使用过
    local b1 = Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
            and Duel.GetFlagEffect(tp,id+1)==0

    -- 选项2：卡组有可检索怪兽，且可以支付一半基本分，且该选项本回合未使用过
    local b2 = Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
            and Duel.GetFlagEffect(tp,id+2)==0
            and Duel.CheckLPCost(tp, math.ceil(Duel.GetLP(tp)/2))

    if chk==0 then return b1 or b2 end

    local sel=0
    if b1 and b2 then
        sel = Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))+1
    elseif b1 then
        sel = 1
    else
        sel = 2
    end
    e:SetLabel(sel)

    if sel == 1 then
        Duel.RegisterFlagEffect(tp,id+1,RESET_PHASE+PHASE_END,0,1)
        -- 选项1取对象
        Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SPSUMMON)
        local g = Duel.SelectTarget(tp, s.spfilter, tp, LOCATION_GRAVE+LOCATION_REMOVED, 0, 1, 1, nil, e, tp)
        Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
    else
        Duel.RegisterFlagEffect(tp,id+2,RESET_PHASE+PHASE_END,0,1)
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    end
end

-- ① 操作（处理效果）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local sel=e:GetLabel()
    if sel == 1 then
        -- 取出对象并特殊召唤
        local tc = Duel.GetFirstTarget()
        if tc and tc:IsRelateToEffect(e) then
            Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
        end

        -- 特殊召唤后，再检查是否可以支付一半基本分进行同调召唤
        if Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,tp)
            and Duel.CheckLPCost(tp,math.ceil(Duel.GetLP(tp)/2))
            and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
            Duel.PayLPCost(tp,math.ceil(Duel.GetLP(tp)/2))
            Duel.BreakEffect()
            
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
            local sg=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,tp)
            local sc=sg:GetFirst()
            if sc then
                Duel.SynchroSummon(tp,sc,nil)
            end
        end
    else
        -- 选项2：支付一半基本分，检索怪兽
        if not Duel.CheckLPCost(tp,math.ceil(Duel.GetLP(tp)/2)) then return end
        Duel.PayLPCost(tp,math.ceil(Duel.GetLP(tp)/2))
        
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
        if #g>0 then
            Duel.SendtoHand(g,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g)
        end
    end
end

-- ② 条件：对方结束阶段，且有手卡可以丢弃
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()~=tp 
        and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0
end

-- ② 目标
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end

-- ② 操作：丢弃1张手卡，此卡回到手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
    Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT+REASON_DISCARD)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.SendtoHand(c,nil,REASON_EFFECT)
    end
end