package com.yeh.mzmix2024;

import android.content.Context;
import android.content.res.ColorStateList;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.graphics.drawable.StateListDrawable;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Shared visual primitives for the application. */
final class AppUi {
    static final int BG = 0xFF000000;
    static final int SURFACE = 0xFF16181D;
    static final int SURFACE_ALT = 0xFF22252C;
    static final int BORDER = 0xFF2E323B;
    static final int TEXT = 0xFFF2F4F7;
    static final int MUTED = 0xFF9AA3AF;
    static final int ACCENT = 0xFF0E9F8A;
    static final int INK = 0xFFFFFFFF;
    static final int ERROR = 0xFFFF6B6B;

    private AppUi() { }

    private static Typeface regularFont;
    private static Typeface mediumFont;
    private static Typeface boldFont;

    static Typeface font(Context context, int weight) {
        try {
            if (weight >= 700) {
                if (boldFont == null) boldFont = context.getResources().getFont(R.font.google_sans_flex_bold);
                return boldFont;
            }
            if (weight >= 500) {
                if (mediumFont == null) mediumFont = context.getResources().getFont(R.font.google_sans_flex_medium);
                return mediumFont;
            }
            if (regularFont == null) regularFont = context.getResources().getFont(R.font.google_sans_flex_regular);
            return regularFont;
        } catch (Exception e) {
            return Typeface.create("sans-serif", weight >= 700 ? Typeface.BOLD : Typeface.NORMAL);
        }
    }


    static int dp(Context context, float value) {
        return Math.round(context.getResources().getDisplayMetrics().density * value);
    }

    static TextView text(Context context, CharSequence value, float size, int color) {
        TextView view = new TextView(context);
        view.setText(value);
        view.setTextSize(size);
        view.setTextColor(color);
        view.setIncludeFontPadding(false);
        view.setGravity(Gravity.CENTER_VERTICAL);
        view.setFontFeatureSettings("kern");
        view.setTypeface(font(context, 400));
        return view;
    }

    static LinearLayout column(Context context) {
        LinearLayout view = new LinearLayout(context);
        view.setOrientation(LinearLayout.VERTICAL);
        return view;
    }

    static LinearLayout card(Context context) {
        LinearLayout view = column(context);
        int inset = dp(context, 20);
        view.setPadding(inset, inset, inset, inset);
        view.setBackground(shape(context, SURFACE, BORDER, 28));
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
        TextView view = text(context, label, 14, accent ? INK : TEXT);
        styleControl(view, accent);
        return view;
    }

    static void styleButton(Button view, boolean accent) {
        view.setAllCaps(false);
        view.setStateListAnimator(null);
        view.setBackgroundTintList(null);
        styleControl(view, accent);
    }

    private static void styleControl(TextView view, boolean accent) {
        Context context = view.getContext();
        view.setGravity(Gravity.CENTER);
        view.setTextSize(14);
        view.setTypeface(font(context, 500));
        view.setMinHeight(dp(context, 48));
        view.setMinimumHeight(dp(context, 48));
        view.setPadding(dp(context, 16), dp(context, 10), dp(context, 16), dp(context, 10));
        view.setIncludeFontPadding(false);
        view.setTextColor(new ColorStateList(
                new int[][]{new int[]{-android.R.attr.state_enabled}, new int[]{}},
                new int[]{0xFF6B7280, accent ? INK : TEXT}));
        StateListDrawable states = new StateListDrawable();
        states.addState(new int[]{-android.R.attr.state_enabled}, shape(context, SURFACE_ALT, 0, 15));
        states.addState(new int[]{}, shape(context, accent ? ACCENT : SURFACE_ALT, 0, 15));
        view.setBackground(new RippleDrawable(ColorStateList.valueOf(accent ? 0x30FFFFFF : 0x30FFFFFF), states, null));
        view.setClickable(true);
        view.setFocusable(true);
        AppMotion.pressFeedback(view);
    }

    static void input(EditText input) {
        Context context = input.getContext();
        input.setBackground(shape(context, SURFACE_ALT, BORDER, 14));
        input.setTextColor(TEXT);
        input.setHintTextColor(MUTED);
        input.setTextSize(16);
        input.setPadding(dp(context, 16), dp(context, 12), dp(context, 16), dp(context, 12));
        input.setMinHeight(dp(context, 48));
        input.setIncludeFontPadding(false);
        input.setSelectAllOnFocus(true);
        input.setHighlightColor(0x600E9F8A);
        input.setTypeface(font(context, 400));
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
