#Requires AutoHotkey v2.0
#Include Lib\AutoHotInterception.ahk ; 确保路径指向你下载的 AHI 库
Persistent()
; 初始化 AHI
AHI := AutoHotInterception()

; 获取你的鼠标 ID (可以通过 AHI 目录下的 Monitor.exe 查找，或者动态获取)
; 建议先运行 Monitor.exe 确定你鼠标的 ID，这里假设鼠标 ID 为 1
mouseId := AHI.GetMouseId(0x046D, 0xC548) ; 你也可以用 VID/PID 精确锁定

; 初始化变量
global IsMagpieScaling := true
MagpieMsg := DllCall("RegisterWindowMessage", "Str", "MagpieScalingChanged", "UInt")
OnMessage(MagpieMsg, MagpieMessageHandler)

MagpieMessageHandler(wParam, lParam, msg, hwnd) {
    global IsMagpieScaling
    IsMagpieScaling := (wParam = 1)
    
    ; 动态切换拦截状态
    if (IsMagpieScaling) {
        AHI.SubscribeMouseButton(mouseId, 2, true, OnMButtonEvent) ; 2 代表中键
    } else {
        AHI.UnsubscribeMouseButton(mouseId, 2)
    }
}

; 核心回调函数：处理中键物理信号
; state 为 1 表示按下，0 表示弹起
OnMButtonEvent(state) {
    if (state) {
        ; 物理上按下中键时，发送键盘 LCtrl 按下
        ; AHI.SendKeyEvent 可以发送纯物理级的键盘信号
        AHI.SendKeyEvent(AHI.GetKeyboardId(0x046D, 0xC548), GetKeySC("LCtrl"), 1)
    } else {
        ; 物理上弹起中键时，发送键盘 LCtrl 弹起
        AHI.SendKeyEvent(AHI.GetKeyboardId(0x046D, 0xC548), GetKeySC("LCtrl"), 0)
    }
}