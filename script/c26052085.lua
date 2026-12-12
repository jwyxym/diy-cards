-- 幽闻诡录 血腥玛丽
-- ID: 26052085
-- 字段：幽闻诡录 0x917
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id)
    e1:SetTarget(s.tgtg)
    e1:SetOperation(s.tgop)
    c:RegisterEffect(e1)
end

function s.plfilter(c) return c:IsSetCard(0x917) and c:IsType(TYPE_MONSTER) end

-- 辅助过滤函数：判断原本持有者的魔陷区是否有空位
function s.posfilter(c)
    return c:IsFaceup() and c:IsType(TYPE_MONSTER) 
        and Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE)>0
end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return false end
    local b1 = Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.plfilter,tp,LOCATION_DECK,0,1,nil)
    -- 条件 2 需要场上有本家怪兽，且场/墓有原本持有者魔陷区有空位的怪兽
    local b2 = Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_MZONE,0,1,nil,0x917)
        and Duel.IsExistingTarget(s.posfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil)
        
    if chk==0 then return b1 or b2 end
    
    local op=0
    if b1 and b2 then
        op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
    elseif b2 then
        op=1
    end
    e:SetLabel(op)
    
    if op==1 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
        -- 【修复】使用 s.posfilter 进行目标选择
        local g=Duel.SelectTarget(tp,s.posfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,nil)
        Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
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
        -- 分支 2：把怪兽放到原本持有者的后场
        local tc=Duel.GetFirstTarget()
        if tc and tc:IsRelateToEffect(e) then
            -- 【修复】获取原本持有者，而不是当前控制者
            local owner = tc:GetOwner()
            if Duel.GetLocationCount(owner,LOCATION_SZONE)<=0 then return end
            
            -- 移动到原本持有者的魔陷区（第3个参数传入 owner）
            if Duel.MoveToField(tc,tp,owner,LOCATION_SZONE,POS_FACEUP,true) then
                local e1=Effect.CreateEffect(e:GetHandler())
                e1:SetCode(EFFECT_CHANGE_TYPE)
                e1:SetType(EFFECT_TYPE_SINGLE)
                e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
                e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
                e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
                tc:RegisterEffect(e1)
            end
        end
    end
end

function s.splimit(e,c)
    if not c:IsLocation(LOCATION_EXTRA) then return false end
    if c:IsRace(RACE_ILLUSION) then return false end
    local code=e:GetLabel()
    local tp=e:GetHandlerPlayer()
    return Duel.IsExistingMatchingCard(function(mc)
        return mc:IsFaceup() and mc:IsCode(code)
    end, tp, LOCATION_ONFIELD, LOCATION_ONFIELD, 1, nil)
end