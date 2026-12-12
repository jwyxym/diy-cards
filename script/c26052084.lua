-- 幽闻诡录 玛丽的电话
-- ID: 26052084
-- 字段：幽闻诡录 0x917
-- 【注意】请在 cdb 中将此卡类型设为「速攻魔法」
local s,id=GetID()
function s.initial_effect(c)
    -- ① 两选一
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tgtg)
    e1:SetOperation(s.tgop)
    c:RegisterEffect(e1)
end

-- 放置怪兽时的过滤
function s.plfilter(c) return c:IsSetCard(0x917) and c:IsType(TYPE_MONSTER) end
-- 场上/墓地本家怪兽过滤
function s.gvfilter(c) return c:IsSetCard(0x917) and c:IsType(TYPE_MONSTER) end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
    
    local b1 = Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_DECK,0,1,nil)
    local b2 = Duel.IsExistingMatchingCard(s.gvfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) 
            and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
            
    if chk==0 then return b1 or b2 end
    
    local op=0
    if b1 and b2 then
        op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
    elseif b2 then
        op=1
    end
    e:SetLabel(op)
    
    if op==1 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
        local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
        Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
    end
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
    if e:GetLabel()==0 then
        -- 分支 1：卡组放置本家怪兽当作永续魔法
        if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
        local g=Duel.SelectMatchingCard(tp,s.plfilter,tp,LOCATION_DECK,0,1,1,nil)
        local tc=g:GetFirst()
        if tc and Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
            e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
            e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
            tc:RegisterEffect(e1)
            
            -- 自肃：这回合，这张卡或同名卡在场上表侧存在期间，不是幻想魔族不能额外特召
            local e2=Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_FIELD)
            e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
            e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
            e2:SetTargetRange(1,0)
            e2:SetTarget(s.splimit)
            e2:SetLabel(tc:GetCode())
            e2:SetReset(RESET_PHASE+PHASE_END)
            Duel.RegisterEffect(e2,tp)
        end
    else
        -- 分支 2：以场上1张表侧卡为对象，弹回手卡
        local tc=Duel.GetFirstTarget()
        if tc and tc:IsRelateToEffect(e) then
            Duel.SendtoHand(tc,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,tc)
        end
    end
end

-- 自肃过滤：动态检查同名卡是否在场
function s.splimit(e,c)
    -- 如果特召的不是额外卡组怪兽，不拦
    if not c:IsLocation(LOCATION_EXTRA) then return false end
    -- 如果是幻想魔族，不拦
    if c:IsRace(RACE_ILLUSION) then return false end
    
    local code=e:GetLabel()
    local tp=e:GetHandlerPlayer()
    -- 场上（自己或对方）有这张卡同名表侧表示卡，则禁止
    return Duel.IsExistingMatchingCard(function(mc)
        return mc:IsFaceup() and mc:IsCode(code)
    end, tp, LOCATION_ONFIELD, LOCATION_ONFIELD, 1, nil)
end