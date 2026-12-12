-- 不属于CryChic的「春日影」
-- ID: 15040076
-- 永续魔法卡
-- 「迷路的乐队」记述：15040070
-- 「春日影」记述：26062911
-- 「丰川祥子」字段：0xb10
-- 「长崎爽世」字段：0xb14
local s,id=GetID()
function s.initial_effect(c)
    -- 声明记述关系
    aux.AddCodeList(c, 15040070, 26062911)

    -- 卡的发动（包含①的处理）
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    e0:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH) -- 1回合只能发动1张
    e0:SetTarget(s.acttg)
    e0:SetOperation(s.actop)
    c:RegisterEffect(e0)

    -- ② 自己主要阶段才能从以下效果选一个发动
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SUMMON+CATEGORY_DESTROY+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1,id+1000) -- ②效果1回合1次
    e1:SetTarget(s.tgtg)
    e1:SetOperation(s.tgop)
    c:RegisterEffect(e1)
end

-- ① 返回手卡对象过滤：场上的「丰川祥子」或「长崎爽世」怪兽
function s.retfilter(c)
    return c:IsFaceup() and (c:IsSetCard(0xb10) or c:IsSetCard(0xb14)) and c:IsAbleToHand()
end

-- ① 目标
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
end

-- ① 操作
function s.actop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetMatchingGroup(s.retfilter, tp, LOCATION_MZONE, LOCATION_MZONE, nil)
    if #g>0 then
        if Duel.SelectYesNo(tp, aux.Stringid(id, 1)) then
            Duel.SendtoHand(g, nil, REASON_EFFECT)
            Duel.ConfirmCards(1-tp, g)
        end
    end
end

-- ② 过滤器
-- 选项1：墓地·除外状态的「迷路的乐队」记述怪兽
function s.thfilter1(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 选项1追加召唤对象
function s.sumfilter(c)
    return aux.IsCodeListed(c, 15040070) and c:IsType(TYPE_MONSTER) and c:IsSummonable(true, nil)
end
-- 选项2：卡组的「春日影」记述魔法师族怪兽
function s.thfilter2(c)
    return c:IsRace(RACE_SPELLCASTER) and aux.IsCodeListed(c, 26062911) and c:IsAbleToHand()
end
-- 选项2破坏对象
function s.desfilter(c)
    return c:IsDestructable()
end

-- ② 目标检查
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local b1 = Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
    local b2 = Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_MZONE,0,1,nil) 
            and Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_DECK,0,1,nil)
            
    if chk==0 then return b1 or b2 end

    local ops={}
    local opval={}
    if b1 then
        ops[#ops+1]=aux.Stringid(id,2)
        opval[#opval+1]=1
    end
    if b2 then
        ops[#ops+1]=aux.Stringid(id,3)
        opval[#opval+1]=2
    end

    local sel=opval[Duel.SelectOption(tp,table.unpack(ops))+1]
    e:SetLabel(sel)
    
    if sel==1 then
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
    else
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_MZONE)
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    end
end

-- ② 操作
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    local sel=e:GetLabel()
    if sel==1 then
        -- 选项1：加入手卡并可选召唤
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.thfilter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
        if #g>0 then
            Duel.SendtoHand(g,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,g)
            
            -- 那之后，可以召唤
            if Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil)
                and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
                Duel.BreakEffect()
                Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
                local sg=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil)
                if #sg>0 then
                    Duel.Summon(tp,sg:GetFirst(),true,nil)
                end
            end
        end
    else
        -- 选项2：破坏场上1只怪兽，检索1只魔法师族怪兽
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
        local dg=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_MZONE,0,1,1,nil)
        if #dg>0 then
            Duel.Destroy(dg,REASON_EFFECT)
        end
        
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local tg=Duel.SelectMatchingCard(tp,s.thfilter2,tp,LOCATION_DECK,0,1,1,nil)
        if #tg>0 then
            Duel.SendtoHand(tg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,tg)
        end
    end
end