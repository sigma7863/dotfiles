local clickTimer = nil

-- VivaldiでDiscord DMか判定
function isDiscordDM()
    local script = [[
        tell application "Vivaldi"
            if it is running then
                try
                    return URL of active tab of front window
                end try
            end if
        end tell
    ]]
    
    local ok, url = hs.osascript.applescript(script)
    if ok and url then
        return string.find(url, "discord.com/channels/@me")
    end
    return false
end

-- 開始
function startClick()
    clickTimer = hs.timer.doEvery(0.00000001, function()
        if isDiscordDM() then
            hs.eventtap.leftClick(hs.mouse.absolutePosition())
        end
    end)
end

-- 停止
function stopClick()
    if clickTimer then
        clickTimer:stop()
        clickTimer = nil
    end
end

-- トグル（cmd + shift + D）
hs.hotkey.bind({"cmd", "shift"}, "D", function()
    if clickTimer then
        stopClick()
        print("停止")
    else
        startClick()
        print("開始")
    end
end)