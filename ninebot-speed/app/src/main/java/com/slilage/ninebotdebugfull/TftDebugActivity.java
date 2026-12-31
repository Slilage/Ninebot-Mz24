package com.slilage.ninebotdebugfull;

import android.app.Activity;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothGattCallback;
import android.bluetooth.BluetoothGattCharacteristic;
import android.bluetooth.BluetoothGattDescriptor;
import android.bluetooth.BluetoothGattService;
import android.bluetooth.BluetoothManager;
import android.bluetooth.le.BluetoothLeScanner;
import android.bluetooth.le.ScanCallback;
import android.bluetooth.le.ScanFilter;
import android.bluetooth.le.ScanResult;
import android.bluetooth.le.ScanSettings;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.ParcelUuid;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.Locale;
import java.util.UUID;

@SuppressWarnings("deprecation") // legacy GATT/transition APIs kept for minSdk 26
public final class TftDebugActivity extends Activity {
    private static final int PERMISSION_REQUEST = 7421;
    private static final long POLL_INTERVAL_MS = 350;
    private static final long REQUEST_TIMEOUT_MS = 6000;
    private TextView action;
    private BluetoothAdapter adapter;
    private Runnable afterPairing;
    private BroadcastReceiver bondReceiver;
    private BluetoothGattDescriptor cccd;
    private LinearLayout devicesView;
    private boolean exitAfterStop;
    private BluetoothGatt gatt;
    private boolean pairingRequested;
    private byte[] reply;
    private BluetoothGattCharacteristic rx;
    private BluetoothLeScanner scanner;
    private boolean scanning;
    private TextView snapshotView;
    private Stage stage;
    private TextView status;
    private boolean stopRequested;
    private int token;
    private BluetoothGattCharacteristic tx;
    private boolean writeConfirmed;
    private static final UUID SERVICE = UUID.fromString("0f8e808d-ae2d-4c13-b5e2-d5d24070d021");
    private static final UUID WRITE = UUID.fromString("0f8e808d-ae2d-4c13-b5e2-d5d24070d022");
    private static final UUID NOTIFY = UUID.fromString("0f8e808d-ae2d-4c13-b5e2-d5d24070d023");
    private static final UUID CCCD = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb");
    private static final ParcelUuid ADVERTISED_SERVICE = new ParcelUuid(SERVICE);
    private static final SecureRandom RANDOM = new SecureRandom();
    private final Handler main = new Handler(Looper.getMainLooper());
    private final ArrayList<BluetoothDevice> devices = new ArrayList<>();
    private final Runnable deadline = new Runnable() {
        @Override // java.lang.Runnable
        public final void run() {
            TftDebugActivity.this.lambda$new$0();
        }
    };
    private final Runnable poll = new Runnable() {
        @Override // java.lang.Runnable
        public final void run() {
            TftDebugActivity.this.lambda$new$1();
        }
    };
    private final Runnable scanDeadline = new Runnable() {
        @Override // java.lang.Runnable
        public final void run() {
            TftDebugActivity.this.stopScan();
        }
    };
    private final ScanCallback scanCallback = new AnonymousClass1();
    private final BluetoothGattCallback callbacks = new AnonymousClass2();
    private final Runnable stop = new Runnable() {
        @Override // java.lang.Runnable
        public final void run() {
            TftDebugActivity.this.lambda$new$9();
        }
    };

    private enum Stage {
        CONNECT,
        DISCOVER,
        MTU,
        SUBSCRIBE,
        START,
        SNAPSHOT,
        STOP
    }

    public /* synthetic */ void lambda$new$0() {
        fail("等待仪表响应超时");
    }

    public /* synthetic */ void lambda$new$1() {
        send(Stage.SNAPSHOT, TftDebugProtocol.snapshot(this.token));
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(AppUi.BG);
        getWindow().setNavigationBarColor(AppUi.BG);
        setContentView(createContent());
        requestPermissionsThenScan();
    }

    private View createContent() {
        LinearLayout column = AppUi.column(this);
        column.setBackgroundColor(AppUi.BG);
        column.setPadding(dp(24), dp(16), dp(24), dp(20));
        LinearLayout header = new LinearLayout(this);
        header.setGravity(16);
        UiIconView back = new UiIconView(this, "back", AppUi.TEXT);
        back.setPadding(dp(12), dp(12), dp(12), dp(12));
        back.setBackground(AppUi.shape(this, AppUi.SURFACE, AppUi.BORDER, 16.0f));
        back.setContentDescription("返回");
        back.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftDebugActivity.this.lambda$createContent$2(view);
            }
        });
        header.addView(back, new LinearLayout.LayoutParams(dp(48), dp(48)));
        TextView title = AppUi.text(this, "TFT 调试日志", 23.0f, AppUi.TEXT);
        AppUi.bold(title);
        title.setPadding(dp(14), 0, 0, 0);
        header.addView(title, new LinearLayout.LayoutParams(0, dp(52), 1.0f));
        TextView scan = AppUi.text(this, "扫描", 13.0f, AppUi.ACCENT);
        scan.setGravity(17);
        scan.setBackground(AppUi.shape(this, AppUi.SURFACE, AppUi.BORDER, 14.0f));
        scan.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftDebugActivity.this.lambda$createContent$3(view);
            }
        });
        header.addView(scan, new LinearLayout.LayoutParams(dp(64), dp(42)));
        column.addView(header);
        this.status = AppUi.text(this, "扫描 TFT 调试服务", 12.0f, AppUi.MUTED);
        this.status.setPadding(dp(4), dp(14), dp(4), dp(10));
        column.addView(this.status);
        this.devicesView = AppUi.column(this);
        ScrollView deviceScroll = new ScrollView(this);
        deviceScroll.addView(this.devicesView);
        column.addView(deviceScroll, new LinearLayout.LayoutParams(-1, dp(100)));
        LinearLayout actions = new LinearLayout(this);
        actions.setOrientation(0);
        this.action = AppUi.button(this, "停止", false);
        this.action.setEnabled(false);
        this.action.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftDebugActivity.this.lambda$createContent$4(view);
            }
        });
        actions.addView(this.action, new LinearLayout.LayoutParams(0, dp(48), 1.0f));
        TextView refresh = AppUi.button(this, "重新扫描", true);
        LinearLayout.LayoutParams refreshParams = new LinearLayout.LayoutParams(0, dp(48), 1.0f);
        refreshParams.leftMargin = dp(10);
        refresh.setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TftDebugActivity.this.lambda$createContent$5(view);
            }
        });
        actions.addView(refresh, refreshParams);
        LinearLayout.LayoutParams actionParams = new LinearLayout.LayoutParams(-1, -2);
        actionParams.topMargin = dp(10);
        column.addView(actions, actionParams);
        TextView label = AppUi.text(this, "状态快照", 12.0f, AppUi.MUTED);
        label.setPadding(dp(4), dp(22), dp(4), dp(8));
        column.addView(label);
        this.snapshotView = AppUi.text(this, "未连接", 12.0f, AppUi.TEXT);
        this.snapshotView.setTypeface(Fonts.semibold(this));
        this.snapshotView.setGravity(8388659);
        this.snapshotView.setPadding(dp(14), dp(14), dp(14), dp(14));
        this.snapshotView.setBackground(AppUi.shape(this, AppUi.SURFACE, AppUi.BORDER, 14.0f));
        ScrollView scroll = new ScrollView(this);
        scroll.setVerticalScrollBarEnabled(false);
        scroll.addView(this.snapshotView, new ViewGroup.LayoutParams(-1, -1));
        column.addView(scroll, new LinearLayout.LayoutParams(-1, 0, 1.0f));
        return column;
    }

    public /* synthetic */ void lambda$createContent$2(View view) {
        finish();
    }

    public /* synthetic */ void lambda$createContent$3(View view) {
        requestPermissionsThenScan();
    }

    public /* synthetic */ void lambda$createContent$4(View view) {
        stopDebug();
    }

    public /* synthetic */ void lambda$createContent$5(View view) {
        requestPermissionsThenScan();
    }

    private void requestPermissionsThenScan() {
        if (this.exitAfterStop) {
            return;
        }
        if (Build.VERSION.SDK_INT >= 31) {
            ArrayList<String> missing = new ArrayList<>();
            if (checkSelfPermission("android.permission.BLUETOOTH_SCAN") != 0) {
                missing.add("android.permission.BLUETOOTH_SCAN");
            }
            if (checkSelfPermission("android.permission.BLUETOOTH_CONNECT") != 0) {
                missing.add("android.permission.BLUETOOTH_CONNECT");
            }
            if (!missing.isEmpty()) {
                requestPermissions(missing.toArray(new String[0]), PERMISSION_REQUEST);
                return;
            }
        } else if (checkSelfPermission("android.permission.ACCESS_FINE_LOCATION") != 0) {
            requestPermissions(new String[]{"android.permission.ACCESS_FINE_LOCATION"}, PERMISSION_REQUEST);
            return;
        }
        startScan();
    }

    @Override // android.app.Activity
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] results) {
        super.onRequestPermissionsResult(requestCode, permissions, results);
        if (requestCode != PERMISSION_REQUEST) {
            return;
        }
        boolean granted = results.length > 0;
        int length = results.length;
        for (int i = 0; i < length; i++) {
            int result = results[i];
            granted &= result == 0;
        }
        if (granted) {
            startScan();
        } else {
            setStatus("需要蓝牙权限才能扫描 TFT");
        }
    }

    private void startScan() {
        BluetoothManager manager = (BluetoothManager) getSystemService("bluetooth");
        this.adapter = manager == null ? null : manager.getAdapter();
        if (this.adapter == null || !this.adapter.isEnabled()) {
            setStatus("请先打开手机蓝牙");
            return;
        }
        this.scanner = this.adapter.getBluetoothLeScanner();
        if (this.scanner == null) {
            setStatus("手机不支持 BLE 扫描");
            return;
        }
        stopScan();
        closeConnection();
        this.devices.clear();
        renderDevices();
        try {
            ScanFilter filter = new ScanFilter.Builder().setServiceUuid(ADVERTISED_SERVICE).build();
            this.scanner.startScan(Collections.singletonList(filter), new ScanSettings.Builder().setScanMode(2).build(), this.scanCallback);
            this.scanning = true;
            this.main.removeCallbacks(this.scanDeadline);
            this.main.postDelayed(this.scanDeadline, 12000L);
            setStatus("正在扫描 TFT 专用服务…");
        } catch (SecurityException e) {
            setStatus("蓝牙扫描权限不可用");
        }
    }

    public void stopScan() {
        this.main.removeCallbacks(this.scanDeadline);
        if (!this.scanning || this.scanner == null) {
            return;
        }
        try {
            this.scanner.stopScan(this.scanCallback);
        } catch (SecurityException e) {
        }
        this.scanning = false;
        renderDevices();
    }

    /* renamed from: TftDebugActivity$1, reason: invalid class name */
    class AnonymousClass1 extends ScanCallback {
        AnonymousClass1() {
        }

        @Override // android.bluetooth.le.ScanCallback
        public void onScanResult(int callbackType, final ScanResult result) {
            TftDebugActivity.this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass1.this.lambda$onScanResult$0(result);
                }
            });
        }

        public /* synthetic */ void lambda$onScanResult$0(ScanResult result) {
            BluetoothDevice device = result.getDevice();
            if (!TftDebugActivity.this.scanning || device == null || TftDebugActivity.this.devices.contains(device)) {
                return;
            }
            TftDebugActivity.this.devices.add(device);
            TftDebugActivity.this.renderDevices();
        }

        @Override // android.bluetooth.le.ScanCallback
        public void onScanFailed(final int errorCode) {
            TftDebugActivity.this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass1.this.lambda$onScanFailed$1(errorCode);
                }
            });
        }

        public /* synthetic */ void lambda$onScanFailed$1(int errorCode) {
            if (TftDebugActivity.this.scanning) {
                TftDebugActivity.this.stopScan();
                TftDebugActivity.this.setStatus("BLE 扫描失败 · " + errorCode);
            }
        }
    }

    public void renderDevices() {
        if (this.devicesView == null) {
            return;
        }
        this.devicesView.removeAllViews();
        Iterator<BluetoothDevice> it = this.devices.iterator();
        while (it.hasNext()) {
            final BluetoothDevice device = it.next();
            TextView item = AppUi.button(this, safeName(device), false);
            item.setOnClickListener(new View.OnClickListener() {
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    TftDebugActivity.this.lambda$renderDevices$6(device, view);
                }
            });
            this.devicesView.addView(item, new LinearLayout.LayoutParams(-1, dp(48)));
        }
        if (this.scanning || !this.devices.isEmpty() || this.gatt != null) {
            return;
        }
        setStatus("未发现 TFT 调试服务");
    }

    public /* synthetic */ void lambda$renderDevices$6(BluetoothDevice device, View view) {
        connect(device);
    }

    private void connect(BluetoothDevice device) {
        if (this.exitAfterStop) {
            return;
        }
        stopScan();
        closeConnection();
        this.token = RANDOM.nextInt();
        this.stage = Stage.CONNECT;
        setStatus("连接 " + safeName(device) + "…");
        try {
            this.gatt = device.connectGatt(this, false, this.callbacks, 2);
            if (this.gatt == null) {
                fail("无法连接仪表");
            } else {
                armTimeout(REQUEST_TIMEOUT_MS);
            }
        } catch (SecurityException e) {
            fail("连接权限不可用");
        }
    }

    /* renamed from: TftDebugActivity$2, reason: invalid class name */
    class AnonymousClass2 extends BluetoothGattCallback {
        AnonymousClass2() {
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onConnectionStateChange(final BluetoothGatt link, final int result, final int state) {
            TftDebugActivity.this.post(link, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass2.this.lambda$onConnectionStateChange$0(result, state, link);
                }
            });
        }

        public /* synthetic */ void lambda$onConnectionStateChange$0(int result, int state, BluetoothGatt link) {
            if (result != 0 || state == 0) {
                TftDebugActivity.this.fail("已断开 · GATT " + result);
                return;
            }
            if (state == 2 && TftDebugActivity.this.stage == Stage.CONNECT) {
                TftDebugActivity.this.stage = Stage.DISCOVER;
                TftDebugActivity.this.setStatus("已连接 · 获取服务…");
                if (link.discoverServices()) {
                    TftDebugActivity.this.armTimeout(TftDebugActivity.REQUEST_TIMEOUT_MS);
                } else {
                    TftDebugActivity.this.fail("无法读取蓝牙服务");
                }
            }
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onMtuChanged(final BluetoothGatt link, final int mtu, final int result) {
            TftDebugActivity.this.post(link, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass2.this.lambda$onMtuChanged$1(result, mtu, link);
                }
            });
        }

        public /* synthetic */ void lambda$onMtuChanged$1(int result, int mtu, BluetoothGatt link) {
            if (TftDebugActivity.this.stage != Stage.MTU) {
                return;
            }
            if (result != 0 || mtu < 58) {
                TftDebugActivity.this.fail("MTU " + mtu + " 无法接收完整快照 · GATT " + result);
                return;
            }
            TftDebugActivity.this.stage = Stage.SUBSCRIBE;
            TftDebugActivity.this.subscribe(link);
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onServicesDiscovered(final BluetoothGatt link, final int result) {
            TftDebugActivity.this.post(link, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass2.this.lambda$onServicesDiscovered$2(result, link);
                }
            });
        }

        public /* synthetic */ void lambda$onServicesDiscovered$2(int result, BluetoothGatt link) {
            if (TftDebugActivity.this.stage != Stage.DISCOVER) {
                return;
            }
            if (result != 0) {
                TftDebugActivity.this.fail("服务发现失败 · GATT " + result);
                return;
            }
            BluetoothGattService service = link.getService(TftDebugActivity.SERVICE);
            if (service == null) {
                TftDebugActivity.this.fail("未找到 TFT 调试服务");
                return;
            }
            TftDebugActivity.this.tx = service.getCharacteristic(TftDebugActivity.WRITE);
            TftDebugActivity.this.rx = service.getCharacteristic(TftDebugActivity.NOTIFY);
            TftDebugActivity.this.cccd = TftDebugActivity.this.rx == null ? null : TftDebugActivity.this.rx.getDescriptor(TftDebugActivity.CCCD);
            if (TftDebugActivity.this.tx == null || TftDebugActivity.this.cccd == null || (TftDebugActivity.this.tx.getProperties() & 8) == 0 || (TftDebugActivity.this.rx.getProperties() & 16) == 0) {
                TftDebugActivity.this.fail("调试服务特征不完整");
                return;
            }
            TftDebugActivity.this.stage = Stage.MTU;
            if (link.requestMtu(251)) {
                TftDebugActivity.this.armTimeout(TftDebugActivity.REQUEST_TIMEOUT_MS);
            } else {
                TftDebugActivity.this.fail("无法请求调试所需的蓝牙 MTU");
            }
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onDescriptorWrite(final BluetoothGatt link, final BluetoothGattDescriptor descriptor, final int result) {
            TftDebugActivity.this.post(link, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass2.this.lambda$onDescriptorWrite$4(descriptor, result, link);
                }
            });
        }

        public /* synthetic */ void lambda$onDescriptorWrite$4(BluetoothGattDescriptor descriptor, int result, final BluetoothGatt link) {
            if (TftDebugActivity.this.stage != Stage.SUBSCRIBE || !TftDebugActivity.CCCD.equals(descriptor.getUuid()) || !TftDebugActivity.NOTIFY.equals(descriptor.getCharacteristic().getUuid())) {
                return;
            }
            if (result == 0) {
                TftDebugActivity.this.setStatus("已订阅 · 等待 TFT 确认调试模式");
                TftDebugActivity.this.send(Stage.START, TftDebugProtocol.enable(TftDebugActivity.this.token));
            } else if (!TftDebugActivity.this.retryAfterPairing(link, result, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass2.this.lambda$onDescriptorWrite$3(link);
                }
            })) {
                TftDebugActivity.this.fail("通知订阅失败 · GATT " + result);
            }
        }

        public /* synthetic */ void lambda$onDescriptorWrite$3(BluetoothGatt link) {
            TftDebugActivity.this.subscribe(link);
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onCharacteristicWrite(BluetoothGatt link, final BluetoothGattCharacteristic characteristic, final int result) {
            TftDebugActivity.this.post(link, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftDebugActivity.AnonymousClass2.this.lambda$onCharacteristicWrite$5(characteristic, result);
                }
            });
        }

        public /* synthetic */ void lambda$onCharacteristicWrite$5(BluetoothGattCharacteristic characteristic, int result) {
            if (!TftDebugActivity.WRITE.equals(characteristic.getUuid()) || !TftDebugActivity.this.awaitingReply()) {
                return;
            }
            if (result != 0) {
                TftDebugActivity.this.fail("调试命令失败 · GATT " + result);
            } else {
                TftDebugActivity.this.writeConfirmed = true;
                TftDebugActivity.this.completeExchange();
            }
        }

        public /* synthetic */ void lambda$onCharacteristicChanged$6(byte[] value) {
            TftDebugActivity.this.receive(value);
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onCharacteristicChanged(BluetoothGatt link, BluetoothGattCharacteristic characteristic, final byte[] value) {
            if (TftDebugActivity.NOTIFY.equals(characteristic.getUuid())) {
                TftDebugActivity.this.post(link, new Runnable() {
                    @Override // java.lang.Runnable
                    public final void run() {
                        TftDebugActivity.AnonymousClass2.this.lambda$onCharacteristicChanged$6(value);
                    }
                });
            }
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onCharacteristicChanged(BluetoothGatt link, BluetoothGattCharacteristic characteristic) {
            byte[] value = characteristic.getValue();
            if (value != null) {
                onCharacteristicChanged(link, characteristic, value.clone());
            }
        }
    }

    public void post(final BluetoothGatt link, final Runnable action) {
        this.main.post(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftDebugActivity.this.lambda$post$7(link, action);
            }
        });
    }

    public /* synthetic */ void lambda$post$7(BluetoothGatt link, Runnable action) {
        if (link != this.gatt) {
            return;
        }
        try {
            action.run();
        } catch (SecurityException e) {
            fail("蓝牙权限不可用");
        }
    }

    public void armTimeout(long milliseconds) {
        this.main.removeCallbacks(this.deadline);
        this.main.postDelayed(this.deadline, milliseconds);
    }

    public void subscribe(BluetoothGatt link) {
        boolean started = true;
        if (!link.setCharacteristicNotification(this.rx, true)) {
            fail("无法启用 TFT 通知");
            return;
        }
        byte[] value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE;
        if (Build.VERSION.SDK_INT >= 33) {
            if (link.writeDescriptor(this.cccd, value) != 0) {
                started = false;
            }
        } else if (!this.cccd.setValue(value) || !link.writeDescriptor(this.cccd)) {
            started = false;
        }
        if (started) {
            armTimeout(REQUEST_TIMEOUT_MS);
        } else {
            fail("提交通知订阅失败");
        }
    }

    public boolean retryAfterPairing(BluetoothGatt link, int result, Runnable retry) {
        if (result != 5 && result != 15) {
            return false;
        }
        BluetoothDevice device = link.getDevice();
        if (this.pairingRequested || device == null) {
            return false;
        }
        try {
            int bond = device.getBondState();
            if (bond != 10 && bond != 11) {
                return false;
            }
            registerBondReceiver();
            if (this.bondReceiver == null) {
                return false;
            }
            this.pairingRequested = true;
            this.afterPairing = retry;
            if (bond == 10 && !device.createBond()) {
                return false;
            }
            setStatus("请在 Android 系统配对提示中确认 TFT");
            armTimeout(25000L);
            return true;
        } catch (SecurityException e) {
            return false;
        }
    }

    private void registerBondReceiver() {
        if (this.bondReceiver != null) {
            return;
        }
        this.bondReceiver = new BroadcastReceiver() {
            @Override // android.content.BroadcastReceiver
            public void onReceive(Context context, Intent intent) {
                if ("android.bluetooth.device.action.BOND_STATE_CHANGED".equals(intent.getAction())) {
                    BluetoothDevice changed = Build.VERSION.SDK_INT >= 33 ? intent.getParcelableExtra("android.bluetooth.device.extra.DEVICE", BluetoothDevice.class) : (BluetoothDevice) intent.getParcelableExtra("android.bluetooth.device.extra.DEVICE");
                    if (changed == null || TftDebugActivity.this.gatt == null || !changed.equals(TftDebugActivity.this.gatt.getDevice())) {
                        return;
                    }
                    int state = intent.getIntExtra("android.bluetooth.device.extra.BOND_STATE", Integer.MIN_VALUE);
                    if (state == 12 && TftDebugActivity.this.afterPairing != null) {
                        Runnable retry = TftDebugActivity.this.afterPairing;
                        TftDebugActivity.this.afterPairing = null;
                        TftDebugActivity.this.post(TftDebugActivity.this.gatt, retry);
                    } else if (state == 10 && TftDebugActivity.this.afterPairing != null) {
                        TftDebugActivity.this.fail("TFT 系统配对未完成");
                    }
                }
            }
        };
        try {
            IntentFilter filter = new IntentFilter("android.bluetooth.device.action.BOND_STATE_CHANGED");
            if (Build.VERSION.SDK_INT >= 33) {
                registerReceiver(this.bondReceiver, filter, 2);
            } else {
                registerReceiver(this.bondReceiver, filter);
            }
        } catch (RuntimeException e) {
            this.bondReceiver = null;
        }
    }

    public void send(Stage operation, byte[] packet) {
        BluetoothGatt link = this.gatt;
        if (link == null || this.tx == null) {
            return;
        }
        this.stage = operation;
        this.reply = null;
        boolean started = false;
        this.writeConfirmed = false;
        try {
            this.tx.setWriteType(2);
            if (Build.VERSION.SDK_INT >= 33) {
                if (link.writeCharacteristic(this.tx, packet, 2) == 0) {
                    started = true;
                }
            } else if (this.tx.setValue(packet) && link.writeCharacteristic(this.tx)) {
                started = true;
            }
            if (started) {
                armTimeout(REQUEST_TIMEOUT_MS);
            } else {
                fail("调试命令提交失败");
            }
        } catch (SecurityException e) {
            fail("写入调试命令权限不可用");
        }
    }

    public void receive(byte[] frame) {
        if (!awaitingReply() || this.reply != null) {
            return;
        }
        if (isAck(frame, this.token, this.stage == Stage.SNAPSHOT ? 1 : 0) || (this.stage == Stage.SNAPSHOT && TftDebugProtocol.parse(frame, this.token) != null)) {
            this.reply = frame;
            completeExchange();
        }
    }

    public boolean awaitingReply() {
        return this.stage == Stage.START || this.stage == Stage.SNAPSHOT || this.stage == Stage.STOP;
    }

    public void completeExchange() {
        if (!this.writeConfirmed || this.reply == null) {
            return;
        }
        this.main.removeCallbacks(this.deadline);
        if (this.stage == Stage.SNAPSHOT) {
            TftDebugProtocol.Snapshot snapshot = TftDebugProtocol.parse(this.reply, this.token);
            if (snapshot == null || !snapshot.active) {
                fail("TFT 已退出调试模式");
                return;
            }
            showSnapshot(snapshot);
        } else if (this.reply[15] != 79 || this.reply[16] != 75) {
            fail("TFT 未确认调试命令");
            return;
        } else if (this.stage == Stage.STOP) {
            fail("调试已停止");
            return;
        } else {
            this.action.setEnabled(true);
            setStatus("调试已开启");
        }
        this.stage = null;
        this.main.postDelayed(this.stopRequested ? this.stop : this.poll, POLL_INTERVAL_MS);
    }

    private static boolean isAck(byte[] frame, int expectedToken, int index) {
        if (frame == null || frame.length != 17 || frame[0] != 78 || frame[1] != 66 || frame[2] != 82 || frame[3] != 49) {
            return false;
        }
        ByteBuffer data = ByteBuffer.wrap(frame).order(ByteOrder.LITTLE_ENDIAN);
        data.position(4);
        return data.getInt() == expectedToken && (data.get() & 255) == 144 && (data.get() & 255) == index && (data.get() & 255) == 6 && frame[11] == 68 && frame[12] == 66 && frame[13] == 71 && frame[14] == 49;
    }

    private void showSnapshot(TftDebugProtocol.Snapshot value) {
        StringBuilder events = new StringBuilder();
        Iterator<Integer> it = value.events.iterator();
        while (it.hasNext()) {
            int event = it.next().intValue();
            if (events.length() > 0) {
                events.append(' ');
            }
            events.append(String.format(Locale.US, "%02X", Integer.valueOf(event & 255)));
        }
        final String text = String.format(Locale.US, "page %d · native %d · select %d\nqueue %d · speed %s km/h · power %s W\nvoltage %s V · current %s A\ntick %d · sequence %d\nevents %s", Integer.valueOf(value.page), Integer.valueOf(value.nativePage), Integer.valueOf(value.selection), Integer.valueOf(value.queueDepth), tenths(value.speed), signed(value.power), centivolts(value.voltage), deciamps(value.current), Long.valueOf(value.tick), Long.valueOf(value.sequence), events.length() == 0 ? "—" : events.toString());
        runOnUiThread(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftDebugActivity.this.lambda$showSnapshot$8(text);
            }
        });
    }

    public /* synthetic */ void lambda$showSnapshot$8(String text) {
        if (this.snapshotView != null) {
            this.snapshotView.setText(text);
        }
    }

    public /* synthetic */ void lambda$new$9() {
        send(Stage.STOP, TftDebugProtocol.disable(this.token));
    }

    private void stopDebug() {
        this.main.removeCallbacks(this.poll);
        this.stopRequested = true;
        this.action.setEnabled(false);
        if (!awaitingReply()) {
            this.stop.run();
        }
    }

    public void fail(String message) {
        closeConnection();
        setStatus(message);
        if (this.exitAfterStop) {
            finishPage();
        }
    }

    private void closeConnection() {
        this.main.removeCallbacks(this.poll);
        this.main.removeCallbacks(this.stop);
        this.main.removeCallbacks(this.deadline);
        this.stage = null;
        this.stopRequested = false;
        if (this.action != null) {
            this.action.setEnabled(false);
        }
        this.pairingRequested = false;
        this.afterPairing = null;
        BluetoothGatt old = this.gatt;
        this.gatt = null;
        this.tx = null;
        this.rx = null;
        this.cccd = null;
        if (old != null) {
            try {
                old.disconnect();
            } catch (SecurityException e) {
            }
            try {
                old.close();
            } catch (SecurityException e2) {
            }
        }
    }

    private static String tenths(int value) {
        return value == 65535 ? "--" : String.format(Locale.US, "%.1f", Double.valueOf(value / 10.0d));
    }

    private static String signed(int value) {
        return value == -1 ? "--" : Integer.toString(value);
    }

    private static String centivolts(int value) {
        return value == 65535 ? "--.--" : String.format(Locale.US, "%.2f", Double.valueOf(value / 100.0d));
    }

    private static String deciamps(int value) {
        return value == 65535 ? "--.-" : String.format(Locale.US, "%.1f", Double.valueOf(value / 10.0d));
    }

    private String safeName(BluetoothDevice device) {
        try {
            String name = device.getName();
            if (name != null && !name.isEmpty()) {
                return name;
            }
            return device.getAddress();
        } catch (SecurityException e) {
            return "TFT · " + device.getAddress();
        }
    }

    public /* synthetic */ void lambda$setStatus$10(String text) {
        if (this.status != null) {
            this.status.setText(text);
        }
    }

    public void setStatus(final String text) {
        runOnUiThread(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftDebugActivity.this.lambda$setStatus$10(text);
            }
        });
    }

    private int dp(int value) {
        return AppUi.dp(this, value);
    }

    @Override // android.app.Activity
    public void finish() {
        if (this.exitAfterStop) {
            return;
        }
        if (this.gatt != null && (this.action.isEnabled() || this.stopRequested)) {
            this.exitAfterStop = true;
            if (!this.stopRequested) {
                stopDebug();
                return;
            }
            return;
        }
        finishPage();
    }

    private void finishPage() {
        super.finish();
        overridePendingTransition(R.anim.sheet_enter, R.anim.sheet_exit);
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        stopScan();
        if (this.bondReceiver != null) {
            try {
                unregisterReceiver(this.bondReceiver);
            } catch (RuntimeException e) {
            }
            this.bondReceiver = null;
        }
        closeConnection();
        super.onDestroy();
    }
}
