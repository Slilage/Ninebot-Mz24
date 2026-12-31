package com.slilage.ninebotdebugfull;

import android.content.Context;
import android.graphics.Typeface;

/** MiSans (Xiaomi) bundled fonts: Semibold for body, Bold for titles/buttons. */
final class Fonts {
    private static Typeface semibold;
    private static Typeface bold;

    private Fonts() { }

    static synchronized Typeface semibold(Context context) {
        if (semibold == null) {
            semibold = Typeface.createFromAsset(
                    context.getApplicationContext().getAssets(), "fonts/MiSans-Semibold.ttf");
        }
        return semibold;
    }

    static synchronized Typeface bold(Context context) {
        if (bold == null) {
            bold = Typeface.createFromAsset(
                    context.getApplicationContext().getAssets(), "fonts/MiSans-Bold.ttf");
        }
        return bold;
    }
}
