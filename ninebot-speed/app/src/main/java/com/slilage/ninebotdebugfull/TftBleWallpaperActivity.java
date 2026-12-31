package com.slilage.ninebotdebugfull;

import android.app.Activity;
import android.bluetooth.BluetoothDevice;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.io.IOException;
import java.util.HashSet;
import java.util.Set;

@SuppressWarnings("deprecation") // legacy GATT/transition APIs kept for minSdk 26
public final class TftBleWallpaperActivity extends Activity implements TftBleWallpaperLink.Listener {
    private static final int BLE_PERMISSIONS = 3;
    private static final int CROP_IMAGE = 2;
    private static final int ENABLE_BLUETOOTH = 4;
    private static final int PICK_IMAGE = 1;
    private static final String SAVED_IMAGE = "tft_ble_wallpaper_image";
    private TextView choose;
    private TextView copyLog;
    private LinearLayout devices;
    private boolean encoding;
    private final Set<BluetoothDevice> foundDevices = new HashSet<>();
    private byte[] image;
    private TftBleWallpaperLink link;
    private TextView scan;
    private boolean scanning;
    private TextView status;
    private boolean uploading;

    @Override // android.app.Activity
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(AppUi.BG);
        getWindow().setNavigationBarColor(AppUi.BG);
        this.link = new TftBleWallpaperLink(this, this);
        if (state != null) {
            this.image = state.getByteArray(SAVED_IMAGE);
        }
        LinearLayout column = AppUi.column(this);
        column.setBackgroundColor(AppUi.BG);
        column.setPadding(dp(24), dp(16), dp(24), dp(16));
        LinearLayout header = new LinearLayout(this);
        header.setGravity(16);
        UiIconView back = new UiIconView(this, "back", AppUi.TEXT);
        back.setPadding(dp(12), dp(12), dp(12), dp(12));
        back.setBackground(AppUi.shape(this, AppUi.SURFACE, AppUi.BORDER, 16.0f));
        back.setContentDescription("返回");
        back.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftBleWallpaperActivity.this.lambda$onCreate$0(view);
            }
        });
        header.addView(back, new LinearLayout.LayoutParams(dp(48), dp(48)));
        TextView title = AppUi.text(this, "TFT 蓝牙换图", 23.0f, AppUi.TEXT);
        AppUi.bold(title);
        title.setPadding(dp(16), 0, 0, 0);
        header.addView(title);
        column.addView(header, new LinearLayout.LayoutParams(-1, dp(56)));
        ScrollView scroll = new ScrollView(this);
        scroll.setVerticalScrollBarEnabled(false);
        LinearLayout body = AppUi.column(this);
        body.setPadding(0, dp(24), 0, dp(16));
        this.choose = AppUi.button(this, "从相册选择", true);
        this.choose.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftBleWallpaperActivity.this.lambda$onCreate$1(view);
            }
        });
        addRow(body, this.choose, dp(52), 0);
        View hint = AppUi.text(this, "在仪表打开「设置 → 蓝牙换图」（90 秒），再扫描并点选仪表。", 14.0f, AppUi.MUTED);
        addRow(body, hint, -2, dp(16));
        this.scan = AppUi.button(this, "扫描仪表", false);
        this.scan.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftBleWallpaperActivity.this.lambda$onCreate$2(view);
            }
        });
        addRow(body, this.scan, dp(52), dp(12));
        this.status = AppUi.text(this, "", 14.0f, AppUi.MUTED);
        this.status.setAccessibilityLiveRegion(PICK_IMAGE);
        this.status.setVisibility(8);
        addRow(body, this.status, -2, dp(16));
        this.copyLog = AppUi.button(this, "复制诊断", false);
        this.copyLog.setVisibility(8);
        this.copyLog.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftBleWallpaperActivity.this.lambda$onCreate$3(view);
            }
        });
        addRow(body, this.copyLog, dp(48), dp(12));
        this.devices = AppUi.column(this);
        addRow(body, this.devices, -2, dp(8));
        scroll.addView(body);
        column.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1.0f));
        setContentView(column);
        if (this.image != null) {
            showStatus("图片已就绪。", false);
        }
        updateActions();
    }

    public /* synthetic */ void lambda$onCreate$0(View view) {
        finish();
    }

    public /* synthetic */ void lambda$onCreate$1(View view) {
        stopScanning();
        if (!TftWallpaperAdjustActivity.openAlbum(this, PICK_IMAGE)) {
            showStatus("没有可用的相册。", true);
        }
    }

    public /* synthetic */ void lambda$onCreate$2(View view) {
        requestScan();
    }

    public /* synthetic */ void lambda$onCreate$3(View view) {
        copyDiagnostics();
    }

    private void requestScan() {
        String[] permissions;
        if (this.image == null || this.encoding || this.uploading) {
            return;
        }
        if (Build.VERSION.SDK_INT >= 31) {
            permissions = new String[]{"android.permission.BLUETOOTH_SCAN", "android.permission.BLUETOOTH_CONNECT"};
        } else {
            permissions = new String[]{"android.permission.ACCESS_FINE_LOCATION", "android.permission.ACCESS_COARSE_LOCATION"};
        }
        int length = permissions.length;
        for (int i = 0; i < length; i += PICK_IMAGE) {
            String permission = permissions[i];
            if (checkSelfPermission(permission) != 0) {
                requestPermissions(permissions, BLE_PERMISSIONS);
                return;
            }
        }
        startScan();
    }

    private void startScan() {
        if (this.image == null || this.encoding || this.uploading) {
            return;
        }
        if (!this.link.hasAdapter()) {
            showStatus("此设备不支持蓝牙。", true);
            return;
        }
        if (!this.link.isBluetoothEnabled()) {
            try {
                startActivityForResult(new Intent("android.bluetooth.adapter.action.REQUEST_ENABLE"), ENABLE_BLUETOOTH);
            } catch (ActivityNotFoundException e) {
                showStatus("请先打开手机蓝牙。", true);
            }
        } else {
            clearDevices();
            this.scanning = true;
            updateActions();
            showStatus("正在扫描仪表…", false);
            this.link.scan();
        }
    }

    private void stopScanning() {
        this.link.stopScan();
        this.scanning = false;
        clearDevices();
        if (this.image != null) {
            showStatus("图片已就绪。", false);
        }
        updateActions();
    }

    private void clearDevices() {
        this.foundDevices.clear();
        this.devices.removeAllViews();
    }

    @Override // TftBleWallpaperLink.Listener
    public void onDevice(final BluetoothDevice device, int rssi) {
        if (this.foundDevices.add(device)) {
            String label = "仪表 " + this.foundDevices.size() + " · " + rssi + " dBm · 上传";
            TextView row = AppUi.button(this, label, false);
            addRow(this.devices, row, dp(48), dp(8));
            row.setOnClickListener(new View.OnClickListener() {
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    TftBleWallpaperActivity.this.lambda$onDevice$4(device, view);
                }
            });
        }
    }

    public /* synthetic */ void lambda$onDevice$4(BluetoothDevice device, View view) {
        if (this.image == null || this.encoding || this.uploading) {
            return;
        }
        stopScanning();
        this.uploading = true;
        this.copyLog.setVisibility(8);
        updateActions();
        getWindow().addFlags(128);
        showStatus("正在连接仪表…", false);
        this.link.upload(device, this.image);
    }

    @Override // TftBleWallpaperLink.Listener
    public void onScanFinished(String error) {
        this.scanning = false;
        updateActions();
        if (error != null) {
            showStatus(error, true);
        } else if (!this.foundDevices.isEmpty()) {
            showStatus("点选仪表上传图片。", false);
        } else {
            showStatus("未发现换图服务。请确认仪表已打开「蓝牙换图」。", true);
        }
    }

    @Override // TftBleWallpaperLink.Listener
    public void onProgress(String stage, int percent) {
        showStatus(percent < 0 ? stage : stage + " · " + percent + "%", false);
    }

    @Override // TftBleWallpaperLink.Listener
    public void onUploadFinished(String error) {
        this.uploading = false;
        updateActions();
        getWindow().clearFlags(128);
        showStatus(error == null ? "背景已保存。" : error, error != null);
        this.copyLog.setText("复制诊断");
        this.copyLog.setVisibility(0);
    }

    private void copyDiagnostics() {
        ClipboardManager clipboard = getSystemService(ClipboardManager.class);
        String log = this.link.diagnosticLog();
        if (clipboard == null || log.isEmpty()) {
            return;
        }
        clipboard.setPrimaryClip(ClipData.newPlainText("TFT 蓝牙换图诊断", log));
        this.copyLog.setText("已复制");
    }

    @Override // android.app.Activity
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == ENABLE_BLUETOOTH) {
            if (resultCode != -1) {
                showStatus("请先打开手机蓝牙。", true);
                return;
            } else {
                startScan();
                return;
            }
        }
        if (resultCode != -1 || data == null || data.getData() == null) {
            return;
        }
        Uri uri = data.getData();
        if (requestCode == PICK_IMAGE) {
            Intent adjust = new Intent(this, (Class<?>) TftWallpaperAdjustActivity.class).setData(uri).addFlags(PICK_IMAGE);
            startActivityForResult(adjust, CROP_IMAGE);
        } else if (requestCode == CROP_IMAGE) {
            encodeImage(uri, data.getFloatExtra("wallpaper_center_x", 0.5f), data.getFloatExtra("wallpaper_center_y", 0.5f), data.getFloatExtra("wallpaper_zoom", 1.0f));
        }
    }

    @Override // android.app.Activity
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] results) {
        super.onRequestPermissionsResult(requestCode, permissions, results);
        if (requestCode == BLE_PERMISSIONS && results.length > 0) {
            int length = results.length;
            for (int i = 0; i < length; i += PICK_IMAGE) {
                int result = results[i];
                if (result != 0) {
                    showStatus("请授予蓝牙扫描和连接所需权限。", true);
                    return;
                }
            }
            startScan();
        }
    }

    private void encodeImage(final Uri uri, final float centerX, final float centerY, final float zoom) {
        this.encoding = true;
        updateActions();
        showStatus("正在处理图片…", false);
        new Thread(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftBleWallpaperActivity.this.lambda$encodeImage$7(uri, centerX, centerY, zoom);
            }
        }, "tft-ble-wallpaper-image").start();
    }

    public /* synthetic */ void lambda$encodeImage$7(Uri uri, float centerX, float centerY, float zoom) {
        try {
            final byte[] packed = TftWallpaperImage.read(getContentResolver(), uri, centerX, centerY, zoom);
            runOnUiThread(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperActivity.this.lambda$encodeImage$5(packed);
                }
            });
        } catch (IOException | RuntimeException e) {
            runOnUiThread(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperActivity.this.lambda$encodeImage$6();
                }
            });
        }
    }

    public /* synthetic */ void lambda$encodeImage$5(byte[] packed) {
        if (isFinishing() || isDestroyed()) {
            return;
        }
        this.encoding = false;
        this.image = packed;
        updateActions();
        showStatus("图片已就绪。", false);
    }

    public /* synthetic */ void lambda$encodeImage$6() {
        if (isFinishing() || isDestroyed()) {
            return;
        }
        this.encoding = false;
        updateActions();
        showStatus("无法读取所选图片。", true);
    }

    @Override // android.app.Activity
    protected void onSaveInstanceState(Bundle state) {
        super.onSaveInstanceState(state);
        if (this.image != null) {
            state.putByteArray(SAVED_IMAGE, this.image);
        }
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        if (this.link != null) {
            this.link.close();
        }
        super.onDestroy();
    }

    @Override // android.app.Activity
    public void finish() {
        super.finish();
        overridePendingTransition(R.anim.sheet_enter, R.anim.sheet_exit);
    }

    private void showStatus(String value, boolean error) {
        this.status.setVisibility(0);
        this.status.setTextColor(error ? AppUi.ERROR : AppUi.MUTED);
        this.status.setText(value);
    }

    private void updateActions() {
        this.choose.setEnabled(!(this.encoding || this.uploading));
        this.choose.setText(this.image == null ? "从相册选择" : "更换图片");
        this.scan.setEnabled((this.image == null || this.encoding || this.uploading || this.scanning) ? false : true);
        this.scan.setText(this.scanning ? "扫描中…" : "扫描仪表");
    }

    private void addRow(LinearLayout parent, View row, int height, int margin) {
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-1, height);
        params.topMargin = margin;
        parent.addView(row, params);
    }

    private int dp(int value) {
        return AppUi.dp(this, value);
    }
}
