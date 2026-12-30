package com.tustakim.keyboard

import android.inputmethodservice.InputMethodService
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.content.ContextCompat

class TusTakimIME : InputMethodService() {

    private var isShift = false
    private var isCaps = false
    private var isCtrl = false
    private var isAlt = false
    private var isAltGr = false
    private var isPcMode = true // true: Tam PC, false: Kompakt Tel
    private var layoutMode = "TR-Q" // TR-Q, TR-F, US, SYM, NUM

    private lateinit var rootLayout: LinearLayout
    private lateinit var rowsContainer: LinearLayout
    private lateinit var modeBar: LinearLayout
    private val modifierButtons = mutableMapOf<String, Button>()

    override fun onCreateInputView(): View {
        rootLayout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(ContextCompat.getColor(context, R.color.kb_bg))
            setPadding(4, 6, 4, 10)
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        buildTopBar()
        buildSnippetsBar()

        rowsContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }
        rootLayout.addView(rowsContainer)

        renderKeys()
        return rootLayout
    }

    private fun buildTopBar() {
        modeBar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(4, 2, 4, 6)
        }

        val modes = listOf("TR-Q", "TR-F", "US", "()", "123")
        modes.forEach { m ->
            val btn = createMiniChip(m) {
                layoutMode = m
                renderKeys()
            }
            modeBar.addView(btn)
        }

        val spacer = View(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
        }
        modeBar.addView(spacer)

        val togglePc = createMiniChip(if (isPcMode) "PC" else "TEL") {
            isPcMode = !isPcMode
            (it as Button).text = if (isPcMode) "PC" else "TEL"
            renderKeys()
        }
        togglePc.setTextColor(ContextCompat.getColor(this, R.color.key_accent))
        modeBar.addView(togglePc)

        rootLayout.addView(modeBar)
    }

    private fun buildSnippetsBar() {
        val scroll = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            setPadding(4, 0, 4, 6)
        }
        val strip = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        val snippets = listOf("git status", "ls -la", "sudo ", "grep ", "docker ", "const ", "function ")
        snippets.forEach { snip ->
            val btn = createMiniChip(snip.trim()) {
                currentInputConnection?.commitText(snip, 1)
            }
            strip.addView(btn)
        }
        scroll.addView(strip)
        rootLayout.addView(scroll)
    }

    private fun createMiniChip(label: String, onClick: (View) -> Unit): Button {
        return Button(this).apply {
            text = label
            textSize = 11f
            isAllCaps = false
            setTextColor(ContextCompat.getColor(context, R.color.key_text))
            setBackgroundResource(R.drawable.bg_key)
            setPadding(18, 4, 18, 4)
            minimumWidth = 0
            minimumHeight = 0
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                dpToPx(28)
            ).apply { rightMargin = dpToPx(4) }
            layoutParams = params
            setOnClickListener(onClick)
        }
    }

    private fun renderKeys() {
        rowsContainer.removeAllViews()
        modifierButtons.clear()

        if (isPcMode) {
            // F-Satırı (Esc + F1..F12 + Del)
            addRow(
                listOf("Esc", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12", "Del"),
                heightDp = 30
            )
            // Navigasyon & Kısayol Satırı
            addRow(
                listOf("Home", "End", "PgUp", "PgDn", "Geri Al", "Yinele", "Kopyala", "Yapıştır"),
                heightDp = 30
            )
        } else {
            // Kompakt Tel modunda üstte sadece en gerekli kısayol şeridi
            addRow(listOf("Esc", "Tab", "Ctrl", "Alt", "AltGr", "←", "↑", "↓", "→"), heightDp = 32)
        }

        when (layoutMode) {
            "()" -> {
                addRow(listOf("!", "@", "#", "$", "%", "^", "&", "*", "(", ")"))
                addRow(listOf("{", "}", "[", "]", "<", ">", "|", "\\", "/", "?"))
                addRow(listOf(";", ":", "\"", "'", "~", "`", "-", "_", "+", "="))
                addRow(listOf("ABC", ",", ".", "←", "↑", "↓", "→", "⌫"))
            }
            "123" -> {
                addRow(listOf("7", "8", "9", "/", "⌫"))
                addRow(listOf("4", "5", "6", "*", "-"))
                addRow(listOf("1", "2", "3", "+", "="))
                addRow(listOf("ABC", "0", ".", "Enter"))
            }
            else -> {
                if (isPcMode) {
                    addRow(listOf("\"", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "*", "-", "⌫"))
                }
                val r1 = when (layoutMode) {
                    "TR-F" -> listOf("f", "g", "ğ", "ı", "o", "d", "r", "n", "h", "p", "q", "w")
                    "US"   -> listOf("q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "[", "]")
                    else   -> listOf("q", "w", "e", "r", "t", "y", "u", "ı", "o", "p", "ğ", "ü")
                }
                val r2 = when (layoutMode) {
                    "TR-F" -> listOf("u", "i", "e", "a", "ü", "t", "k", "m", "l", "y", "ş")
                    "US"   -> listOf("a", "s", "d", "f", "g", "h", "j", "k", "l", ";", "'")
                    else   -> listOf("a", "s", "d", "f", "g", "h", "j", "k", "l", "ş", "i")
                }
                val r3 = when (layoutMode) {
                    "TR-F" -> listOf("j", "ö", "v", "c", "ç", "z", "s", "b", ".", ",")
                    "US"   -> listOf("z", "x", "c", "v", "b", "n", "m", ",", ".", "/")
                    else   -> listOf("<", "z", "x", "c", "v", "b", "n", "m", "ö", "ç", ".")
                }

                addRow((if (isPcMode) listOf("Tab") else emptyList()) + r1)
                addRow((if (isPcMode) listOf("Caps") else emptyList()) + r2 + listOf("Enter"))
                addRow(listOf("Shift") + r3 + (if (isPcMode) listOf("↑") else listOf("⌫")))
            }
        }

        // Alt Kontrol Satırı
        val bottomRow = if (isPcMode) {
            listOf("Ctrl", "Alt", "SPACE", "AltGr", "←", "↓", "→")
        } else {
            listOf("()", "123", "SPACE", ".", "Enter")
        }
        addRow(bottomRow, heightDp = 38)
        updateModifierVisuals()
    }

    private fun addRow(keys: List<String>, heightDp: Int = 36) {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dpToPx(heightDp)
            ).apply { bottomMargin = dpToPx(3) }
        }

        keys.forEach { key ->
            val weight = when (key) {
                "SPACE" -> 3.6f
                "Enter", "Shift", "Tab", "Caps" -> 1.5f
                else -> 1f
            }
            val btn = Button(this).apply {
                text = when {
                    key == "SPACE" -> "TuşTakım ($layoutMode)"
                    key.length == 1 && (isShift || isCaps) -> key.uppercase()
                    else -> key
                }
                textSize = if (key.length > 2) 10f else 13f
                isAllCaps = false
                setPadding(2, 0, 2, 0)
                minimumWidth = 0
                minimumHeight = 0
                setTextColor(ContextCompat.getColor(context, R.color.key_text))
                setBackgroundResource(
                    if (key == "Esc" || key == "Enter") R.drawable.bg_key_accent
                    else R.drawable.bg_key
                )
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, weight).apply {
                    rightMargin = dpToPx(2)
                    leftMargin = dpToPx(2)
                }
                setOnClickListener { handleKeyPress(key) }
            }
            if (key in listOf("Shift", "Caps", "Ctrl", "Alt", "AltGr")) {
                modifierButtons[key] = btn
            }
            row.addView(btn)
        }
        rowsContainer.addView(row)
    }

    private fun handleKeyPress(key: String) {
        val ic = currentInputConnection ?: return

        when (key) {
            "Shift" -> { isShift = !isShift; renderKeys(); return }
            "Caps"  -> { isCaps = !isCaps; renderKeys(); return }
            "Ctrl"  -> { isCtrl = !isCtrl; updateModifierVisuals(); return }
            "Alt"   -> { isAlt = !isAlt; updateModifierVisuals(); return }
            "AltGr" -> { isAltGr = !isAltGr; updateModifierVisuals(); return }
            "ABC"   -> { layoutMode = "TR-Q"; renderKeys(); return }
            "()"    -> { layoutMode = "()"; renderKeys(); return }
            "123"   -> { layoutMode = "123"; renderKeys(); return }
            "SPACE" -> { ic.commitText(" ", 1); return }
            "⌫"     -> { ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DEL)); return }
            "Del"   -> { ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_FORWARD_DEL)); return }
            "Enter" -> { ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER)); return }
            "Tab"   -> { ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_TAB)); return }
            "Esc"   -> { ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ESCAPE)); return }
            "←"     -> { sendNav(KeyEvent.KEYCODE_DPAD_LEFT); return }
            "→"     -> { sendNav(KeyEvent.KEYCODE_DPAD_RIGHT); return }
            "↑"     -> { sendNav(KeyEvent.KEYCODE_DPAD_UP); return }
            "↓"     -> { sendNav(KeyEvent.KEYCODE_DPAD_DOWN); return }
            "Home"  -> { sendNav(KeyEvent.KEYCODE_MOVE_HOME); return }
            "End"   -> { sendNav(KeyEvent.KEYCODE_MOVE_END); return }
            "PgUp"  -> { sendNav(KeyEvent.KEYCODE_PAGE_UP); return }
            "PgDn"  -> { sendNav(KeyEvent.KEYCODE_PAGE_DOWN); return }
            "Kopyala"  -> { ic.performContextMenuAction(android.R.id.copy); return }
            "Yapıştır" -> { ic.performContextMenuAction(android.R.id.paste); return }
            "Geri Al"  -> { sendCtrlCombo(KeyEvent.KEYCODE_Z); return }
            "Yinele"   -> { sendCtrlCombo(KeyEvent.KEYCODE_Y); return }
        }

        if (key.startsWith("F") && key.length <= 3) {
            val fNum = key.drop(1).toIntOrNull()
            if (fNum in 1..12) {
                ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_F1 + (fNum!! - 1)))
                return
            }
        }

        // AltGr + 7/8/9/0 geliştirici karakterleri
        if (isAltGr) {
            val altGrChar = when (key) {
                "7" -> "{"
                "8" -> "["
                "9" -> "]"
                "0" -> "}"
                "q" -> "@"
                else -> key
            }
            ic.commitText(altGrChar, 1)
            isAltGr = false
            updateModifierVisuals()
            return
        }

        // Ctrl + harf kısayolları
        if (isCtrl && key.length == 1) {
            val code = KeyEvent.keyCodeFromString("KEYCODE_${key.uppercase()}")
            if (code != KeyEvent.KEYCODE_UNKNOWN) {
                sendCtrlCombo(code)
            }
            isCtrl = false
            updateModifierVisuals()
            return
        }

        val out = if (isShift || isCaps) key.uppercase() else key
        ic.commitText(out, 1)
        if (isShift) {
            isShift = false
            renderKeys()
        }
    }

    private fun sendNav(code: Int) {
        currentInputConnection?.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, code))
        currentInputConnection?.sendKeyEvent(KeyEvent(KeyEvent.ACTION_UP, code))
    }

    private fun sendCtrlCombo(keyCode: Int) {
        val meta = KeyEvent.META_CTRL_ON or KeyEvent.META_CTRL_LEFT_ON
        currentInputConnection?.sendKeyEvent(
            KeyEvent(0, 0, KeyEvent.ACTION_DOWN, keyCode, 0, meta)
        )
        currentInputConnection?.sendKeyEvent(
            KeyEvent(0, 0, KeyEvent.ACTION_UP, keyCode, 0, meta)
        )
    }

    private fun updateModifierVisuals() {
        val activeColor = ContextCompat.getColor(this, R.color.key_accent)
        val normalColor = ContextCompat.getColor(this, R.color.key_text)
        modifierButtons["Shift"]?.setTextColor(if (isShift) activeColor else normalColor)
        modifierButtons["Caps"]?.setTextColor(if (isCaps) activeColor else normalColor)
        modifierButtons["Ctrl"]?.setTextColor(if (isCtrl) activeColor else normalColor)
        modifierButtons["Alt"]?.setTextColor(if (isAlt) activeColor else normalColor)
        modifierButtons["AltGr"]?.setTextColor(if (isAltGr) activeColor else normalColor)
    }

    private fun dpToPx(dp: Int): Int = (dp * resources.displayMetrics.density).toInt()
}
