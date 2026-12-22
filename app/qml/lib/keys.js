.pragma library
// Keypad, Bluetooth keyboard and soft keys onto actions.

var ACTIONS = {}
ACTIONS[0x1010000] = "activate" // Key_Select: phone OK
ACTIONS[0x1000004] = "activate" // Key_Return
ACTIONS[0x1000005] = "activate" // Key_Enter
ACTIONS[0x1000061] = "back"     // Key_Back: left soft key
ACTIONS[0x1000000] = "back"     // Key_Escape
ACTIONS[0x10000dc] = "menu"     // Key_MenuKB: right soft key
ACTIONS[0x1000055] = "menu"     // Key_Menu

function actionFor(key) {
    return ACTIONS[key] || null
}
