package com.slilage.ninebotdebugfull;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.Gravity;
import android.view.View;
import android.view.animation.DecelerateInterpolator;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * Bright-logo splash (user request 2027-01-01): white background, bright
 * blue gradient emblem, MiSans title. Elegant entrance, then fade to home.
 * No announcement, no disclaimer, no update check.
 */
@SuppressWarnings("deprecation") // legacy GATT/transition APIs kept for minSdk 26
public final class SplashActivity extends Activity {
    private final Handler handler = new Handler(Looper.getMainLooper());
    private boolean navigated;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(0xFFF7FBFF);
        getWindow().setNavigationBarColor(0xFFF7FBFF);

        LinearLayout root = AppUi.column(this);
        root.setBackgroundColor(0xFFF7FBFF);
        root.setGravity(Gravity.CENTER_HORIZONTAL);

        View topSpace = AppUi.space(this, 1);
        root.addView(topSpace, new LinearLayout.LayoutParams(1, 0, 1.15f));

        ImageView logo = new ImageView(this);
        logo.setImageResource(R.drawable.logo_bright);
        logo.setScaleType(ImageView.ScaleType.FIT_CENTER);
        logo.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
        int logoSize = AppUi.dp(this, 208);
        LinearLayout.LayoutParams logoLp = new LinearLayout.LayoutParams(logoSize, logoSize);
        logoLp.gravity = Gravity.CENTER_HORIZONTAL;
        root.addView(logo, logoLp);

        TextView title = AppUi.text(this, "九号速度", 34, 0xFF0A2342);
        AppUi.bold(title);
        title.setGravity(Gravity.CENTER);
        title.setLetterSpacing(0.08f);
        LinearLayout.LayoutParams titleLp = new LinearLayout.LayoutParams(-2, -2);
        titleLp.gravity = Gravity.CENTER_HORIZONTAL;
        titleLp.topMargin = AppUi.dp(this, 28);
        root.addView(title, titleLp);

        TextView slogan = AppUi.text(this, "连接 · 速度 · 自定义", 14, 0xFF5B7A99);
        slogan.setGravity(Gravity.CENTER);
        slogan.setLetterSpacing(0.12f);
        LinearLayout.LayoutParams sloganLp = new LinearLayout.LayoutParams(-2, -2);
        sloganLp.gravity = Gravity.CENTER_HORIZONTAL;
        sloganLp.topMargin = AppUi.dp(this, 14);
        root.addView(slogan, sloganLp);

        LinearLayout dots = new LinearLayout(this);
        dots.setOrientation(LinearLayout.HORIZONTAL);
        dots.setGravity(Gravity.CENTER);
        int[] dotColors = {0xFF00E5FF, 0xFF00A3FF, 0xFF0057FF};
        for (int color : dotColors) {
            View dot = new View(this);
            dot.setBackground(AppUi.shape(this, color, 0, 4));
            LinearLayout.LayoutParams dotLp = new LinearLayout.LayoutParams(
                    AppUi.dp(this, 7), AppUi.dp(this, 7));
            dotLp.leftMargin = AppUi.dp(this, 6);
            dotLp.rightMargin = AppUi.dp(this, 6);
            dots.addView(dot, dotLp);
        }
        LinearLayout.LayoutParams dotsLp = new LinearLayout.LayoutParams(-2, -2);
        dotsLp.gravity = Gravity.CENTER_HORIZONTAL;
        dotsLp.topMargin = AppUi.dp(this, 34);
        root.addView(dots, dotsLp);

        View bottomSpace = AppUi.space(this, 1);
        root.addView(bottomSpace, new LinearLayout.LayoutParams(1, 0, 1.35f));

        setContentView(root);

        DecelerateInterpolator ease = new DecelerateInterpolator(1.6f);
        logo.setAlpha(0f);
        logo.setScaleX(0.9f);
        logo.setScaleY(0.9f);
        logo.setTranslationY(AppUi.dp(this, 14));
        logo.animate().alpha(1f).scaleX(1f).scaleY(1f).translationY(0f)
                .setDuration(620).setInterpolator(ease).start();

        title.setAlpha(0f);
        title.setTranslationY(AppUi.dp(this, 16));
        title.animate().alpha(1f).translationY(0f)
                .setStartDelay(260).setDuration(520).setInterpolator(ease).start();

        slogan.setAlpha(0f);
        slogan.animate().alpha(1f)
                .setStartDelay(430).setDuration(460).setInterpolator(ease).start();

        dots.setAlpha(0f);
        dots.animate().alpha(1f)
                .setStartDelay(580).setDuration(420).setInterpolator(ease).start();

        handler.postDelayed(() -> {
            root.animate().alpha(0f).setDuration(240)
                    .setInterpolator(new DecelerateInterpolator())
                    .withEndAction(this::goHome).start();
        }, 1550);
    }

    private void goHome() {
        if (navigated || isFinishing() || isDestroyed()) return;
        navigated = true;
        startActivity(new Intent(this, VehicleHandshakeActivity.class));
        overridePendingTransition(R.anim.splash_fade_in, R.anim.splash_fade_out);
        finish();
    }

    @Override
    protected void onDestroy() {
        handler.removeCallbacksAndMessages(null);
        super.onDestroy();
    }
}
