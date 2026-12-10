package com.zero21.trading_app

import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Configures true edge-to-edge rendering across Android 5–16+ (3-button, 2-button,
 * gesture, and physical button navigation) and synchronizes status/navigation bar
 * icon contrast & background immediately when Flutter switches themes.
 */
class MainActivity : FlutterActivity() {
    companion object {
        private const val SYSTEM_UI_CHANNEL = "com.zero21.trading_app/system_ui"
    }

    private var lastIsDark: Boolean? = null
    private var lastBarColor: Int? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val nightMask = resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
        val initialDark = nightMask == Configuration.UI_MODE_NIGHT_YES
        val initialColor = if (initialDark) 0xFF09090B.toInt() else 0xFFFFFFFF.toInt()
        applySystemBars(isDark = initialDark, barColor = initialColor)
    }

    override fun onPostResume() {
        super.onPostResume()
        val isDark = lastIsDark
        val barColor = lastBarColor
        if (isDark != null && barColor != null) {
            applySystemBars(isDark = isDark, barColor = barColor)
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) {
            val isDark = lastIsDark
            val barColor = lastBarColor
            if (isDark != null && barColor != null) {
                applySystemBars(isDark = isDark, barColor = barColor)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_UI_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "applySystemUi") {
                    val isDark = call.argument<Boolean>("isDark") ?: false
                    val navColor = (call.argument<Number>("navColor")?.toLong()
                        ?: if (isDark) 0xFF09090BL else 0xFFFFFFFFL).toInt()
                    runOnUiThread {
                        applySystemBars(isDark = isDark, barColor = navColor)
                        result.success(null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    private fun applySystemBars(isDark: Boolean, barColor: Int) {
        lastIsDark = isDark
        lastBarColor = barColor

        WindowCompat.setDecorFitsSystemWindows(window, false)
        window.decorView.setBackgroundColor(barColor)

        if (Build.VERSION.SDK_INT < 35) {
            window.clearFlags(
                WindowManager.LayoutParams.FLAG_TRANSLUCENT_STATUS or
                    WindowManager.LayoutParams.FLAG_TRANSLUCENT_NAVIGATION
            )
            window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Prevents Android 10–16+ from painting an unwanted frosted grey/white
            // scrim behind 2-button and 3-button system navigation bars.
            window.isNavigationBarContrastEnforced = false
            window.isStatusBarContrastEnforced = false
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && Build.VERSION.SDK_INT < 35) {
            window.navigationBarDividerColor = Color.TRANSPARENT
        }

        if (Build.VERSION.SDK_INT < 35) {
            window.statusBarColor = Color.TRANSPARENT
            // Transparent edge-to-edge on API 26+ (light nav icons supported);
            // dark backing on API 21–25 where system nav icons are always white.
            window.navigationBarColor =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    Color.TRANSPARENT
                } else {
                    0xFF09090B.toInt()
                }
        }

        val controller = WindowInsetsControllerCompat(window, window.decorView)
        controller.isAppearanceLightStatusBars = !isDark
        controller.isAppearanceLightNavigationBars = !isDark
    }
}
