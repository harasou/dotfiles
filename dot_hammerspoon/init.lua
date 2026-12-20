config = {
    -- 個別に倍率を設定
    scrollmult_cmd = 30,    -- Cmd + マウス移動時の速さ
    scrollmult_right = 10,  -- 右ドラッグ時の速さ
    missionbutton = 2,
}

local deferred = false

-- 1. 右MouseDown
overrideRightMouseDown = hs.eventtap.new({ hs.eventtap.event.types.rightMouseDown }, function(e)
    deferred = true
    return true
end):start()

-- 2. 右MouseUp
overrideRightMouseUp = hs.eventtap.new({ hs.eventtap.event.types.rightMouseUp }, function(e)
    if deferred then
        deferred = false
        overrideRightMouseDown:stop()
        overrideRightMouseUp:stop()
        hs.eventtap.rightClick(e:location())
        overrideRightMouseDown:start()
        overrideRightMouseUp:start()
        return true
    else
        return false
    end
end):start()

-- 3. 移動・スクロール処理
dragAndCmdScroll = hs.eventtap.new({
    hs.eventtap.event.types.mouseMoved,
    hs.eventtap.event.types.rightMouseDragged
}, function(e)

    local mods = hs.eventtap.checkKeyboardModifiers()
    local isRightDrag = (e:getType() == hs.eventtap.event.types.rightMouseDragged)
    
    -- どちらのモードか判定し、適用する倍率を決定
    local currentMult = 0
    if mods['shift'] then
        currentMult = config.scrollmult_cmd
    elseif isRightDrag then
        currentMult = config.scrollmult_right
    else
        return false 
    end

    -- rightMouseDown の保留を解除
    deferred = false

    -- マウス移動によるスクロール処理
    local oldmousepos = hs.mouse.absolutePosition()
    local dx = e:getProperty(hs.eventtap.event.properties['mouseEventDeltaX'])
    local dy = e:getProperty(hs.eventtap.event.properties['mouseEventDeltaY'])

    if math.abs(dx) > math.abs(dy) then
        dx = dx * currentMult
        dy = 0
    else
        dx = 0
        dy = dy * currentMult
    end

    -- ここがポイント: スクロールイベントに座標を持たせて、
    -- カーソル下のウィンドウ宛てに配送させる
    local scroll = hs.eventtap.event.newScrollEvent({dx, dy}, {}, 'pixel')
    scroll:location(oldmousepos)
    scroll:post()

    hs.mouse.absolutePosition(oldmousepos)

    return true

end):start()

-- 4. Mission Control
mouseMissionControl = hs.eventtap.new({ hs.eventtap.event.types.otherMouseDown }, function(e)
    if e:getProperty(hs.eventtap.event.properties['mouseEventButtonNumber']) ~= config.missionbutton then 
        return false 
    end
    hs.spaces.toggleMissionControl()
    return true
end):start()
