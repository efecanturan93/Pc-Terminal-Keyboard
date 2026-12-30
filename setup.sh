#!/usr/bin/env bash
set -e

echo "🚀 TuşTakım Android (InputMethodService) projesi oluşturuluyor..."

# 1. Klasör Yapısı
mkdir -p .github/workflows
mkdir -p app/src/main/java/com/tustakim/keyboard
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/xml

# 2. Root build.gradle.kts & settings.gradle.kts
cat << 'INNER_EOF' > settings.gradle.kts
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "TusTakim"
include(":app")
INNER_EOF

cat << 'INNER_EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.2.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.22" apply false
}
INNER_EOF

cat << 'INNER_EOF' > gradle.properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
INNER_EOF

# 3. app/build.gradle.kts (Sıfır gereksiz bağımlılık, hafif APK)
cat << 'INNER_EOF' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.tustakim.keyboard"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.tustakim.keyboard"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.12.0")
    implementation("androidx.appcompat:appcompat:1.6.1")
}
INNER_EOF

# 4. AndroidManifest.xml (Sıfır İzinli! İnternet/Depolama izni yok)
cat << 'INNER_EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <application
        android:allowBackup="true"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@style/Theme.AppCompat.NoActionBar">

        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".TusTakimIME"
            android:label="@string/app_name"
            android:permission="android.permission.BIND_INPUT_METHOD"
            android:exported="true">
            <intent-filter>
                <action android:name="android.view.InputMethod" />
            </intent-filter>
            <meta-data
                android:name="android.view.im"
                android:resource="@xml/method" />
        </service>
    </application>
</manifest>
INNER_EOF

# 5. res/xml/method.xml
cat << 'INNER_EOF' > app/src/main/res/xml/method.xml
<?xml version="1.0" encoding="utf-8"?>
<input-method xmlns:android="http://schemas.android.com/apk/res/android">
    <subtype
        android:label="Türkçe (PC)"
        android:imeSubtypeLocale="tr_TR"
        android:imeSubtypeMode="keyboard" />
</input-method>
INNER_EOF

# 6. res/values/strings.xml & colors.xml
cat << 'INNER_EOF' > app/src/main/res/values/strings.xml
<resources>
    <string name="app_name">TuşTakım</string>
</resources>
INNER_EOF

cat << 'INNER_EOF' > app/src/main/res/values/colors.xml
<resources>
    <color name="kb_bg">#0F1419</color>
    <color name="key_bg">#1C232B</color>
    <color name="key_fn_bg">#161B22</color>
    <color name="key_accent">#1D9BF0</color>
    <color name="key_active">#2B7A78</color>
    <color name="key_text">#E6EDF3</color>
    <color name="key_border">#2D333B</color>
</resources>
INNER_EOF

# 7. Tuş Arkaplan Çizimleri (Drawable)
cat << 'INNER_EOF' > app/src/main/res/drawable/bg_key.xml
<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_pressed="true">
        <shape android:shape="rectangle">
            <solid android:color="#2D3748" />
            <corners android:radius="5dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="@color/key_bg" />
            <stroke android:width="1dp" android:color="@color/key_border" />
            <corners android:radius="5dp" />
        </shape>
    </item>
</selector>
INNER_EOF

cat << 'INNER_EOF' > app/src/main/res/drawable/bg_key_accent.xml
<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_pressed="true">
        <shape android:shape="rectangle">
            <solid android:color="#1A8CD8" />
            <corners android:radius="5dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="@color/key_accent" />
            <corners android:radius="5dp" />
        </shape>
    </item>
</selector>
INNER_EOF

# 8. MainActivity.kt (Klavyeyi tek tıkla etkinleştirmek için basit ayar ekranı)
cat << 'INNER_EOF' > app/src/main/java/com/tustakim/keyboard/MainActivity.kt
package com.tustakim.keyboard

import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.view.Gravity
import android.view.inputmethod.InputMethodManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat

class MainActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(ContextCompat.getColor(context, R.color.kb_bg))
            setPadding(48, 48, 48, 48)
        }

        val title = TextView(this).apply {
            text = "TuşTakım"
            textSize = 28f
            setTextColor(ContextCompat.getColor(context, R.color.key_accent))
            gravity = Gravity.CENTER
        }

        val desc = TextView(this).apply {
            text = "Sıfır izinli Türkçe Q/F ve tam PC klavyesi."
            textSize = 14f
            setTextColor(ContextCompat.getColor(context, R.color.key_text))
            gravity = Gravity.CENTER
            setPadding(0, 16, 0, 48)
        }

        val btnEnable = Button(this).apply {
            text = "1. Klavyeyi Ayarlardan Etkinleştir"
            setBackgroundColor(ContextCompat.getColor(context, R.color.key_accent))
            setTextColor(ContextCompat.getColor(context, R.color.key_text))
            setOnClickListener {
                startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS))
            }
        }

        val btnSelect = Button(this).apply {
            text = "2. Klavye Olarak TuşTakım'ı Seç"
            setBackgroundColor(ContextCompat.getColor(context, R.color.key_bg))
            setTextColor(ContextCompat.getColor(context, R.color.key_text))
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = 24 }
            layoutParams = params
            setOnClickListener {
                val imm = getSystemService(INPUT_METHOD_SERVICE) as InputMethodManager
                imm.showInputMethodPicker()
            }
        }

        layout.addView(title)
        layout.addView(desc)
        layout.addView(btnEnable)
        layout.addView(btnSelect)
        setContentView(layout)
    }
}
INNER_EOF

# 9. TusTakimIME.kt (Dinamik, Hızlı, TR-Q / TR-F / US + Tel/PC Modu + Parçacıklar)
cat << 'INNER_EOF' > app/src/main/java/com/tustakim/keyboard/TusTakimIME.kt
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
INNER_EOF

# 10. GitHub Actions APK Build Workflow
cat << 'INNER_EOF' > .github/workflows/build.yml
name: Build TusTakim APK

on:
  push:
    branches: [ main, master ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'
      - name: Setup Gradle
        uses: gradle/actions/setup-gradle@v3
        with:
          gradle-version: 8.5
      - name: Build Debug APK
        run: gradle assembleDebug
      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: TusTakim-APK
          path: app/build/outputs/apk/debug/app-debug.apk
INNER_EOF

echo "✅ TuşTakım kurulumu tamamlandı! Şimdi GitHub'a pushlayıp Actions sekmesinden APK'yı indirebilirsin."
