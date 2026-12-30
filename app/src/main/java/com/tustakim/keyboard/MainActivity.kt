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
