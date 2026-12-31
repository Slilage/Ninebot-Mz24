package com.slilage.ninebotdebugfull;

import android.content.Context;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.util.Locale;

/**
 * Vehicle-page BFG battery card, mirroring the Boos4721/NinebotDebug-iOS
 * 2.9.4 entry: same title, subtitle, button and result rows, in this app's
 * white flat MiSans style. Read-only; one read per tap.
 */
final class BfgCard extends LinearLayout {
    interface OnRead {
        void onRead();
    }

    private final TextView readButton;
    private final TextView authHint;
    private final LinearLayout results;
    private final TextView[] values = new TextView[6];
    private final TextView mismatch;
    private BfgProtocol.Snapshot snapshot;
    private boolean reading;

    BfgCard(Context context, final OnRead onRead) {
        super(context);
        setOrientation(VERTICAL);
        int inset = AppUi.dp(context, 20.0f);
        setPadding(inset, inset, inset, inset);
        setBackground(AppUi.shape(context, AppUi.SURFACE, AppUi.BORDER, 22.0f));
        AppUi.flatten(this);

        TextView title = AppUi.text(context, "BFG 电池计量", 17.0f, AppUi.TEXT);
        title.setTypeface(Fonts.bold(context));
        addView(title);
        TextView subtitle = AppUi.text(context, "只读诊断 · 读取电量、容量和电压配置",
                12.0f, AppUi.MUTED);
        subtitle.setPadding(0, AppUi.dp(context, 6.0f), 0, 0);
        addView(subtitle);

        LinearLayout actionRow = new LinearLayout(context);
        actionRow.setOrientation(HORIZONTAL);
        actionRow.setGravity(16);
        actionRow.setPadding(0, AppUi.dp(context, 16.0f), 0, 0);
        this.readButton = AppUi.button(context, "读取电池信息", false);
        this.readButton.setEnabled(false);
        this.readButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                onRead.onRead();
            }
        });
        actionRow.addView(this.readButton,
                new LayoutParams(-2, AppUi.dp(context, 48.0f)));
        this.authHint = AppUi.text(context, "请先连接并认证车辆", 11.0f, AppUi.MUTED);
        this.authHint.setPadding(AppUi.dp(context, 12.0f), 0, 0, 0);
        actionRow.addView(this.authHint, new LayoutParams(0, -2, 1.0f));
        addView(actionRow);

        this.results = AppUi.column(context);
        this.results.setPadding(0, AppUi.dp(context, 10.0f), 0, 0);
        this.results.setVisibility(GONE);
        String[] labels = {"剩余电量", "容量档位", "档位标称容量", "模块上报容量",
                "BFG 标称电压", "仪表电压配置"};
        for (int i = 0; i < labels.length; i++) {
            if (i > 0) {
                this.results.addView(AppUi.divider(context));
            }
            LinearLayout row = new LinearLayout(context);
            row.setOrientation(HORIZONTAL);
            row.setGravity(16);
            row.setPadding(0, AppUi.dp(context, 9.0f), 0, AppUi.dp(context, 9.0f));
            TextView label = AppUi.text(context, labels[i], 13.0f, AppUi.MUTED);
            row.addView(label, new LayoutParams(0, -2, 1.0f));
            this.values[i] = AppUi.text(context, "—", 14.0f, AppUi.TEXT);
            this.values[i].setTypeface(Fonts.bold(context));
            this.values[i].setGravity(8388629);
            row.addView(this.values[i], new LayoutParams(-2, -2));
            this.results.addView(row);
        }
        this.mismatch = AppUi.text(context,
                "仪表与 BFG 电压配置不一致，请核对电池和仪表型号。", 11.0f, AppUi.ERROR);
        this.mismatch.setPadding(0, AppUi.dp(context, 10.0f), 0, 0);
        this.mismatch.setVisibility(GONE);
        this.results.addView(this.mismatch);
        TextView footnote = AppUi.text(context,
                "电压为配置值。上报容量由模块提供，不能单独用于判断电池健康。",
                11.0f, AppUi.MUTED);
        footnote.setPadding(0, AppUi.dp(context, 10.0f), 0, 0);
        this.results.addView(footnote);
        addView(this.results);
    }

    /** Refresh button/hint for the current connection and busy state. */
    void refresh(boolean authenticated, boolean ready) {
        this.readButton.setEnabled(ready && !this.reading);
        this.readButton.setText(this.reading ? "读取中…"
                : this.snapshot == null ? "读取电池信息" : "重新读取");
        this.authHint.setVisibility(authenticated ? GONE : VISIBLE);
    }

    void beginRead() {
        this.snapshot = null;
        this.reading = true;
        this.results.setVisibility(GONE);
        this.readButton.setEnabled(false);
        this.readButton.setText("读取中…");
    }

    void showSnapshot(BfgProtocol.Snapshot value) {
        this.snapshot = value;
        this.reading = false;
        int charge = value.chargePercent();
        this.values[0].setText(charge >= 0 ? charge + "%" : "未知");
        this.values[1].setText(String.format(Locale.US, "0x%02X", value.profile));
        int nominalCapacity = value.nominalCapacityMAh();
        this.values[2].setText(nominalCapacity >= 0
                ? String.format(Locale.US, "%,d mAh", nominalCapacity) : "未知");
        this.values[3].setText(value.reportedCapacityMAh == 0xFFFF ? "未知"
                : String.format(Locale.US, "%,d mAh", value.reportedCapacityMAh));
        int nominalVoltage = value.nominalVoltage();
        this.values[4].setText(nominalVoltage >= 0 ? nominalVoltage + " V" : "未知");
        int displayVoltage = value.displayVoltage();
        this.values[5].setText(displayVoltage >= 0 ? displayVoltage + " V"
                : value.displayVoltageConfig < 0 ? "未读取到" : "未知");
        this.mismatch.setVisibility(value.voltageMismatch() ? VISIBLE : GONE);
        this.results.setVisibility(VISIBLE);
    }

    void showFailure() {
        this.snapshot = null;
        this.reading = false;
        this.results.setVisibility(GONE);
    }

    /** Disconnect clears the reading, as upstream does. */
    void clear() {
        showFailure();
        this.readButton.setText("读取电池信息");
    }
}
