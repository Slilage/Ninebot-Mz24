package com.slilage.ninebotdebugfull;

import android.content.Context;
import android.content.res.ColorStateList;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.graphics.drawable.StateListDrawable;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * Shared visual primitives. 我们风格：白色扁平无阴影、MiSans 大字粗体、
 * 中性蓝灰（与 iOS 全功能版同一配色）。
 */
final class AppUi {
    static final int BG = 0xFFF7F9FB;
    static final int SURFACE = 0xFFFFFFFF;
    static final int SURFACE_ALT = 0xFFEEF2F6;
    static final int BORDER = 0xFFD8E0E8;
    static final int TEXT = 0xFF1C2B38;
    static final int MUTED = 0xFF6B7A89;
    static final int ACCENT = 0xFF3A5A7C;
    static final int INK = 0xFFFFFFFF;
    static final int ERROR = 0xFFC0392B;

    private AppUi() { }

    static int dp(Context context, float value) {
        return Math.round(context.getResources().getDisplayMetrics().density * value);
    }

    /** Flat design: no elevation, translationZ, outline shadow or text shadow anywhere. */
    static void flatten(View view) {
        view.setElevation(0f);
        view.setTranslationZ(0f);
        view.setOutlineProvider(null);
        if (view instanceof TextView) {
            ((TextView) view).setShadowLayer(0f, 0f, 0f, 0);
        }
    }

    static void bold(TextView view) {
        flatten(view);
        view.setTypeface(Fonts.bold(view.getContext()));
    }

    static TextView text(Context context, CharSequence value, float size, int color) {
        TextView view = new TextView(context);
        flatten(view);
        view.setText(value);
        // MiSans, one size step up: Semibold body, Bold for larger/title text
        view.setTextSize(size + 2f);
        view.setTypeface(size >= 17f ? Fonts.bold(context) : Fonts.semibold(context));
        view.setTextColor(color);
        view.setIncludeFontPadding(false);
        view.setGravity(Gravity.CENTER_VERTICAL);
        view.setFontFeatureSettings("kern");
        return view;
    }

    static LinearLayout column(Context context) {
        LinearLayout view = new LinearLayout(context);
        view.setOrientation(LinearLayout.VERTICAL);
        flatten(view);
        return view;
    }

    static LinearLayout card(Context context) {
        LinearLayout view = column(context);
        int inset = dp(context, 20);
        view.setPadding(inset, inset, inset, inset);
        view.setBackground(shape(context, SURFACE, BORDER, 22));
        flatten(view);
        return view;
    }

    static GradientDrawable shape(Context context, int fill, int border, float radius) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(fill);
        drawable.setCornerRadius(dp(context, radius));
        if (border != 0) drawable.setStroke(dp(context, 1), border);
        return drawable;
    }

    static TextView button(Context context, CharSequence label, boolean accent) {
        TextView view = text(context, label, 15, accent ? INK : TEXT);
        styleControl(view, accent);
        return view;
    }

    static void styleButton(Button view, boolean accent) {
        flatten(view);
        view.setAllCaps(false);
        view.setStateListAnimator(null);
        view.setBackgroundTintList(null);
        styleControl(view, accent);
    }

    private static void styleControl(TextView view, boolean accent) {
        flatten(view);
        Context context = view.getContext();
        view.setGravity(Gravity.CENTER);
        view.setTextSize(16);
        view.setTypeface(Fonts.bold(context));
        view.setMinHeight(dp(context, 48));
        view.setMinimumHeight(dp(context, 48));
        view.setPadding(dp(context, 16), dp(context, 10), dp(context, 16), dp(context, 10));
        view.setIncludeFontPadding(false);
        view.setTextColor(new ColorStateList(
                new int[][]{new int[]{-android.R.attr.state_enabled}, new int[]{}},
                new int[]{0xFFB4C0CC, accent ? INK : TEXT}));
        StateListDrawable states = new StateListDrawable();
        states.addState(new int[]{-android.R.attr.state_enabled},
                shape(context, SURFACE_ALT, BORDER, 16));
        states.addState(new int[]{},
                shape(context, accent ? ACCENT : SURFACE_ALT, accent ? 0 : BORDER, 16));
        view.setBackground(new RippleDrawable(
                ColorStateList.valueOf(accent ? 0x303A5A7C : 0x203A5A7C), states, null));
        view.setClickable(true);
        view.setFocusable(true);
        AppMotion.pressFeedback(view);
    }

    static void input(EditText input) {
        flatten(input);
        Context context = input.getContext();
        input.setBackground(shape(context, SURFACE_ALT, BORDER, 14));
        input.setTextColor(TEXT);
        input.setHintTextColor(MUTED);
        input.setTextSize(18);
        input.setTypeface(Fonts.semibold(context));
        input.setPadding(dp(context, 16), dp(context, 12), dp(context, 16), dp(context, 12));
        input.setMinHeight(dp(context, 48));
        input.setIncludeFontPadding(false);
        input.setSelectAllOnFocus(true);
        input.setHighlightColor(0x603A5A7C);
    }

    static View divider(Context context) {
        View view = new View(context);
        view.setBackgroundColor(BORDER);
        view.setLayoutParams(new LinearLayout.LayoutParams(-1, dp(context, 1)));
        return view;
    }

    static View space(Context context, float height) {
        View view = new View(context);
        view.setLayoutParams(new LinearLayout.LayoutParams(1, dp(context, height)));
        return view;
    }
}
