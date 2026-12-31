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
import android.bluetooth.le.ScanRecord;
import android.bluetooth.le.ScanResult;
import android.bluetooth.le.ScanSettings;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.ParcelUuid;
import android.os.SystemClock;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Arrays;
import java.util.Collections;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.TimeUnit;

@SuppressWarnings("deprecation") // legacy GATT/transition APIs kept for minSdk 26
final class TftBleWallpaperLink {
    private static final long BOND_REPORT_DELAY_MS = 3000;
    private static final int CONTROL = 138;
    private static final int DATA = 119;
    private static final long FRAME_TIMEOUT_MS = 6000;
    private static final long PAIRING_TIMEOUT_MS = 25000;
    private static final int TOTAL_CHUNKS = 174;
    private final BluetoothAdapter adapter;
    private boolean closed;
    private final Activity context;
    private final Listener listener;
    private ScanCallback scanCallback;
    private Runnable scanDeadline;
    private BluetoothLeScanner scanner;
    private Session session;
    private static final UUID SERVICE = UUID.fromString("0f8e808d-ae2d-4c13-b5e2-d5d24070d021");
    private static final UUID WRITE = UUID.fromString("0f8e808d-ae2d-4c13-b5e2-d5d24070d022");
    private static final UUID NOTIFY = UUID.fromString("0f8e808d-ae2d-4c13-b5e2-d5d24070d023");
    private static final UUID CCCD = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb");
    private static final ParcelUuid ADVERTISED_SERVICE = new ParcelUuid(SERVICE);
    private static final byte[] CAPABILITY = bytes("NBG1?!");
    private static final byte[] CONFIRM = bytes("NBG1ON");
    private static final byte[] DENIED = bytes("NBG1NO");
    private static final byte[] WAIT = bytes("NBG1WT");
    private static final byte[] OK = bytes("NBG1OK");
    private static final SecureRandom TOKENS = new SecureRandom();
    private final Handler main = new Handler(Looper.getMainLooper());
    private final StringBuilder diagnostics = new StringBuilder();
    private final BluetoothGattCallback callbacks = new AnonymousClass2();

    interface GattStep {
        void apply(Session session);
    }

    interface Listener {
        void onDevice(BluetoothDevice bluetoothDevice, int i);

        void onProgress(String str, int i);

        void onScanFinished(String str);

        void onUploadFinished(String str);
    }

    private enum Stage {
        CONNECT,
        DISCOVER,
        MTU,
        SUBSCRIBE,
        UPLOAD
    }

    TftBleWallpaperLink(Activity context, Listener listener) {
        this.context = context;
        this.listener = listener;
        BluetoothManager manager = context.getSystemService(BluetoothManager.class);
        this.adapter = manager == null ? null : manager.getAdapter();
    }

    boolean hasAdapter() {
        return this.adapter != null;
    }

    boolean isBluetoothEnabled() {
        try {
            if (this.adapter != null) {
                return this.adapter.isEnabled();
            }
            return false;
        } catch (SecurityException e) {
            return false;
        }
    }

    void scan() {
        if (this.closed || this.session != null) {
            return;
        }
        stopScan();
        try {
            this.scanner = this.adapter.getBluetoothLeScanner();
            if (this.scanner == null) {
                this.listener.onScanFinished("无法启动蓝牙扫描。");
                return;
            }
            this.scanCallback = new AnonymousClass1();
            ScanFilter filter = new ScanFilter.Builder().setServiceUuid(ADVERTISED_SERVICE).build();
            this.scanner.startScan(Collections.singletonList(filter), new ScanSettings.Builder().setScanMode(2).build(), this.scanCallback);
            this.scanDeadline = new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.this.lambda$scan$0();
                }
            };
            this.main.postDelayed(this.scanDeadline, 15000L);
        } catch (RuntimeException e) {
            stopScan();
            this.listener.onScanFinished("无法启动蓝牙扫描，请检查蓝牙和权限。");
        }
    }

    /* renamed from: TftBleWallpaperLink$1, reason: invalid class name */
    class AnonymousClass1 extends ScanCallback {
        AnonymousClass1() {
        }

        @Override // android.bluetooth.le.ScanCallback
        public void onScanResult(int callbackType, final ScanResult result) {
            TftBleWallpaperLink.this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.AnonymousClass1.this.lambda$onScanResult$0(result);
                }
            });
        }

        public /* synthetic */ void lambda$onScanResult$0(ScanResult result) {
            if (TftBleWallpaperLink.this.scanCallback == this) {
                TftBleWallpaperLink.this.observe(result);
            }
        }

        @Override // android.bluetooth.le.ScanCallback
        public void onScanFailed(final int errorCode) {
            TftBleWallpaperLink.this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.AnonymousClass1.this.lambda$onScanFailed$1(errorCode);
                }
            });
        }

        public /* synthetic */ void lambda$onScanFailed$1(int errorCode) {
            if (TftBleWallpaperLink.this.scanCallback != this) {
                return;
            }
            TftBleWallpaperLink.this.stopScan();
            TftBleWallpaperLink.this.listener.onScanFinished("扫描失败（蓝牙状态 " + errorCode + "）。");
        }
    }

    public /* synthetic */ void lambda$scan$0() {
        stopScan();
        this.listener.onScanFinished(null);
    }

    public void observe(ScanResult result) {
        ScanRecord advertisement = result.getScanRecord();
        if (advertisement == null || advertisement.getServiceUuids() == null || !advertisement.getServiceUuids().contains(ADVERTISED_SERVICE) || !result.isConnectable()) {
            return;
        }
        this.listener.onDevice(result.getDevice(), result.getRssi());
    }

    void stopScan() {
        if (this.scanDeadline != null) {
            this.main.removeCallbacks(this.scanDeadline);
        }
        this.scanDeadline = null;
        ScanCallback oldCallback = this.scanCallback;
        this.scanCallback = null;
        BluetoothLeScanner oldScanner = this.scanner;
        this.scanner = null;
        if (oldScanner != null && oldCallback != null) {
            try {
                oldScanner.stopScan(oldCallback);
            } catch (SecurityException e) {
            }
        }
    }

    void upload(BluetoothDevice device, byte[] image) {
        if (this.closed || this.session != null) {
            return;
        }
        stopScan();
        final Session attempt = new Session(device, image);
        this.session = attempt;
        this.diagnostics.setLength(0);
        this.diagnostics.append("TFT BLE wallpaper · Android ").append(Build.VERSION.SDK_INT).append(" · ").append(Instant.now()).append('\n');
        attempt.bondState = readBondState(device);
        log(attempt, "连接开始 · 配对状态 " + bondLabel(attempt.bondState));
        observeBondState(attempt);
        try {
            attempt.gatt = device.connectGatt(this.context, false, this.callbacks, 2);
            if (attempt.gatt == null) {
                lambda$startTransfer$5(attempt, "无法连接仪表。");
            } else {
                deadline(attempt, 12000L, new Runnable() {
                    @Override // java.lang.Runnable
                    public final void run() {
                        TftBleWallpaperLink.this.lambda$upload$1(attempt);
                    }
                });
            }
        } catch (RuntimeException e) {
            lambda$startTransfer$5(attempt, "无法连接仪表，请检查蓝牙和权限。");
        }
    }

    public /* synthetic */ void lambda$upload$1(Session attempt) {
        lambda$startTransfer$5(attempt, "连接仪表超时。");
    }

    public void discover(final Session attempt) {
        attempt.stage = Stage.DISCOVER;
        log(attempt, "已连接，发现服务");
        if (!attempt.gatt.discoverServices()) {
            lambda$startTransfer$5(attempt, "无法读取仪表蓝牙服务。");
        } else {
            deadline(attempt, 10000L, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.this.lambda$discover$2(attempt);
                }
            });
        }
    }

    public /* synthetic */ void lambda$discover$2(Session attempt) {
        lambda$startTransfer$5(attempt, "读取仪表蓝牙服务超时。");
    }

    public void services(final Session attempt, int status) {
        if (status != 0) {
            lambda$startTransfer$5(attempt, "读取仪表蓝牙服务失败（GATT " + status + "）。");
            return;
        }
        BluetoothGattService service = attempt.gatt.getService(SERVICE);
        if (service != null) {
            attempt.writer = service.getCharacteristic(WRITE);
            attempt.receiver = service.getCharacteristic(NOTIFY);
        }
        if (!supports(attempt.writer, 8) || !supports(attempt.receiver, 16)) {
            lambda$startTransfer$5(attempt, "此设备未提供独立 TFT 换图服务。");
            return;
        }
        attempt.stage = Stage.MTU;
        log(attempt, "已匹配 TFT 换图服务");
        if (!attempt.gatt.requestMtu(251)) {
            lambda$startTransfer$5(attempt, "无法协商换图所需的蓝牙 MTU。");
        } else {
            deadline(attempt, FRAME_TIMEOUT_MS, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.this.lambda$services$3(attempt);
                }
            });
        }
    }

    public /* synthetic */ void lambda$services$3(Session attempt) {
        lambda$startTransfer$5(attempt, "蓝牙 MTU 协商超时。");
    }

    private static boolean supports(BluetoothGattCharacteristic characteristic, int property) {
        return (characteristic == null || (characteristic.getProperties() & property) == 0) ? false : true;
    }

    public void subscribe(Session attempt, int mtu, int status) {
        log(attempt, "MTU " + mtu + " · GATT " + status);
        if (status != 0 || mtu < 142) {
            lambda$startTransfer$5(attempt, "当前蓝牙 MTU 无法传输图片（至少 142）。");
            return;
        }
        BluetoothGattDescriptor descriptor = attempt.receiver.getDescriptor(CCCD);
        if (descriptor == null || !attempt.gatt.setCharacteristicNotification(attempt.receiver, true)) {
            lambda$startTransfer$5(attempt, "无法启用仪表蓝牙回执。");
        } else {
            attempt.stage = Stage.SUBSCRIBE;
            subscribeDescriptor(attempt, descriptor);
        }
    }

    public void subscribeDescriptor(final Session attempt, BluetoothGattDescriptor descriptor) {
        if (!writeDescriptor(attempt.gatt, descriptor)) {
            lambda$startTransfer$5(attempt, "仪表未接受蓝牙订阅。");
        } else {
            deadline(attempt, FRAME_TIMEOUT_MS, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.this.lambda$subscribeDescriptor$4(attempt);
                }
            });
        }
    }

    public /* synthetic */ void lambda$subscribeDescriptor$4(Session attempt) {
        lambda$startTransfer$5(attempt, "等待仪表确认蓝牙订阅超时。");
    }

    private static boolean writeDescriptor(BluetoothGatt gatt, BluetoothGattDescriptor descriptor) {
        byte[] value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE;
        return Build.VERSION.SDK_INT >= 33 ? gatt.writeDescriptor(descriptor, value) == 0 : descriptor.setValue(value) && gatt.writeDescriptor(descriptor);
    }

    public void startTransfer(final Session attempt) {
        clearDeadline(attempt);
        attempt.stage = Stage.UPLOAD;
        log(attempt, "TFT 确认订阅，开始壁纸协议");
        new Thread(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftBleWallpaperLink.this.lambda$startTransfer$6(attempt);
            }
        }, "tft-ble-wallpaper-transfer").start();
    }

    public /* synthetic */ void lambda$startTransfer$6(final Session attempt) {
        String failure = null;
        try {
            TftWallpaperProtocol.upload(new DirectTransport(attempt), attempt.image);
        } catch (Exception error) {
            Throwable cause = error.getCause();
            failure = cause instanceof IOException ? cause.getMessage() : error.getMessage();
            if (failure == null || failure.isEmpty()) {
                failure = "蓝牙换图失败。";
            }
        }
        final String result = failure;
        this.main.post(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftBleWallpaperLink.this.lambda$startTransfer$5(attempt, result);
            }
        });
    }

    public void submit(Session attempt, Exchange exchange) {
        if (this.session != attempt || attempt.ended) {
            exchange.future.completeExceptionally(new IOException("仪表蓝牙连接已结束。"));
        } else if (attempt.exchange != null) {
            lambda$startTransfer$5(attempt, "仪表仍在处理上一条换图指令。");
            exchange.future.completeExceptionally(new IOException("换图请求发生重叠。"));
        } else {
            attempt.exchange = exchange;
            sendExchange(attempt, exchange);
        }
    }

    public void sendExchange(final Session attempt, final Exchange exchange) {
        try {
            if (!writeFrame(attempt, exchange.frame)) {
                lambda$startTransfer$5(attempt, "Android 未能发送换图指令。");
            } else {
                deadline(attempt, FRAME_TIMEOUT_MS, new Runnable() {
                    @Override // java.lang.Runnable
                    public final void run() {
                        TftBleWallpaperLink.this.lambda$sendExchange$7(exchange, attempt);
                    }
                });
            }
        } catch (RuntimeException e) {
            lambda$startTransfer$5(attempt, "蓝牙写入中断。");
        }
    }

    public /* synthetic */ void lambda$sendExchange$7(Exchange exchange, Session attempt) {
        if (exchange.confirm && !attempt.committed) {
            lambda$startTransfer$5(attempt, "未收到仪表保存确认，请检查 TFT 首页。");
            return;
        }
        if (!exchange.attWriteConfirmed) {
            lambda$startTransfer$5(attempt, "等待仪表写入响应超时。");
        } else if (exchange.capability) {
            lambda$startTransfer$5(attempt, "仪表未确认蓝牙换图，请打开仪表「蓝牙换图」并确认已写入配套 TFT 固件。");
        } else {
            lambda$startTransfer$5(attempt, "等待仪表换图回执超时。");
        }
    }

    private static boolean writeFrame(Session attempt, byte[] frame) {
        if (Build.VERSION.SDK_INT >= 33) {
            return attempt.gatt.writeCharacteristic(attempt.writer, frame, 2) == 0;
        }
        attempt.writer.setWriteType(2);
        return attempt.writer.setValue(frame) && attempt.gatt.writeCharacteristic(attempt.writer);
    }

    public void completeExchange(Session attempt, Exchange exchange) {
        if (!exchange.attWriteConfirmed || exchange.reply == null) {
            return;
        }
        clearDeadline(attempt);
        attempt.exchange = null;
        exchange.future.complete(exchange.reply);
    }

    public boolean retryAfterPairing(final Session attempt, int status, Runnable retry) {
        if ((status != 5 && status != 15) || attempt.pairingRequested || attempt.bondReceiver == null) {
            return false;
        }
        int bondState = readBondState(attempt.device);
        updateBondState(attempt, attempt.bondState, bondState);
        if (bondState == 10) {
            if (!attempt.device.createBond()) {
                return false;
            }
        } else if (bondState != 11) {
            return false;
        }
        attempt.pairingRequested = true;
        attempt.afterPairing = retry;
        log(attempt, "仪表要求系统配对 · GATT " + status);
        this.listener.onProgress("请在 Android 系统提示中完成仪表配对。", -1);
        deadline(attempt, PAIRING_TIMEOUT_MS, new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftBleWallpaperLink.this.lambda$retryAfterPairing$8(attempt);
            }
        });
        return true;
    }

    public /* synthetic */ void lambda$retryAfterPairing$8(Session attempt) {
        lambda$startTransfer$5(attempt, "等待仪表配对超时。");
    }

    /* renamed from: TftBleWallpaperLink$2, reason: invalid class name */
    class AnonymousClass2 extends BluetoothGattCallback {
        AnonymousClass2() {
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onConnectionStateChange(BluetoothGatt gatt, final int status, final int state) {
            TftBleWallpaperLink.this.post(gatt, new GattStep() {
                @Override // TftBleWallpaperLink.GattStep
                public final void apply(TftBleWallpaperLink.Session session) {
                    TftBleWallpaperLink.AnonymousClass2.this.lambda$onConnectionStateChange$0(status, state, session);
                }
            });
        }

        public /* synthetic */ void lambda$onConnectionStateChange$0(int status, int state, Session attempt) {
            if (status != 0 || state == 0) {
                String error = "仪表蓝牙已断开（GATT " + status + "）。";
                if (attempt.exchange != null && attempt.exchange.confirm) {
                    error = error + " 请检查 TFT 首页是否已换图。";
                }
                TftBleWallpaperLink.this.log(attempt, "连接结束 · GATT " + status + " · " + attempt.stage);
                TftBleWallpaperLink.this.finish(attempt, error, true);
                return;
            }
            if (state == 2 && attempt.stage == Stage.CONNECT) {
                TftBleWallpaperLink.this.discover(attempt);
            }
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onServicesDiscovered(BluetoothGatt gatt, final int status) {
            TftBleWallpaperLink.this.post(gatt, new GattStep() {
                @Override // TftBleWallpaperLink.GattStep
                public final void apply(TftBleWallpaperLink.Session session) {
                    TftBleWallpaperLink.AnonymousClass2.this.lambda$onServicesDiscovered$1(status, session);
                }
            });
        }

        public /* synthetic */ void lambda$onServicesDiscovered$1(int status, Session attempt) {
            if (attempt.stage == Stage.DISCOVER) {
                TftBleWallpaperLink.this.services(attempt, status);
            }
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onMtuChanged(BluetoothGatt gatt, final int mtu, final int status) {
            TftBleWallpaperLink.this.post(gatt, new GattStep() {
                @Override // TftBleWallpaperLink.GattStep
                public final void apply(TftBleWallpaperLink.Session session) {
                    TftBleWallpaperLink.AnonymousClass2.this.lambda$onMtuChanged$2(mtu, status, session);
                }
            });
        }

        public /* synthetic */ void lambda$onMtuChanged$2(int mtu, int status, Session attempt) {
            if (attempt.stage == Stage.MTU) {
                TftBleWallpaperLink.this.subscribe(attempt, mtu, status);
            }
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onDescriptorWrite(BluetoothGatt gatt, final BluetoothGattDescriptor descriptor, final int status) {
            TftBleWallpaperLink.this.post(gatt, new GattStep() {
                @Override // TftBleWallpaperLink.GattStep
                public final void apply(TftBleWallpaperLink.Session session) {
                    TftBleWallpaperLink.AnonymousClass2.this.lambda$onDescriptorWrite$4(descriptor, status, session);
                }
            });
        }

        public /* synthetic */ void lambda$onDescriptorWrite$4(final BluetoothGattDescriptor descriptor, int status, final Session attempt) {
            if (attempt.stage != Stage.SUBSCRIBE || !TftBleWallpaperLink.CCCD.equals(descriptor.getUuid()) || !TftBleWallpaperLink.NOTIFY.equals(descriptor.getCharacteristic().getUuid())) {
                return;
            }
            if (status == 0) {
                TftBleWallpaperLink.this.startTransfer(attempt);
            } else if (!TftBleWallpaperLink.this.retryAfterPairing(attempt, status, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.AnonymousClass2.this.lambda$onDescriptorWrite$3(attempt, descriptor);
                }
            })) {
                TftBleWallpaperLink.this.lambda$startTransfer$5(attempt, "仪表蓝牙订阅失败（GATT " + status + "）。");
            }
        }

        public /* synthetic */ void lambda$onDescriptorWrite$3(Session attempt, BluetoothGattDescriptor descriptor) {
            TftBleWallpaperLink.this.subscribeDescriptor(attempt, descriptor);
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onCharacteristicWrite(BluetoothGatt gatt, BluetoothGattCharacteristic ch, final int status) {
            if (TftBleWallpaperLink.WRITE.equals(ch.getUuid())) {
                TftBleWallpaperLink.this.post(gatt, new GattStep() {
                    @Override // TftBleWallpaperLink.GattStep
                    public final void apply(TftBleWallpaperLink.Session session) {
                        TftBleWallpaperLink.AnonymousClass2.this.lambda$onCharacteristicWrite$6(status, session);
                    }
                });
            }
        }

        public /* synthetic */ void lambda$onCharacteristicWrite$6(int status, final Session attempt) {
            final Exchange exchange = attempt.exchange;
            if (exchange == null || exchange.attWriteConfirmed) {
                return;
            }
            if (status != 0) {
                if (exchange.reply == null && TftBleWallpaperLink.this.retryAfterPairing(attempt, status, new Runnable() {
                    @Override // java.lang.Runnable
                    public final void run() {
                        TftBleWallpaperLink.AnonymousClass2.this.lambda$onCharacteristicWrite$5(attempt, exchange);
                    }
                })) {
                    return;
                }
                TftBleWallpaperLink.this.lambda$startTransfer$5(attempt, "仪表写入失败（GATT " + status + "）。");
                return;
            }
            exchange.attWriteConfirmed = true;
            TftBleWallpaperLink.this.completeExchange(attempt, exchange);
        }

        public /* synthetic */ void lambda$onCharacteristicWrite$5(Session attempt, Exchange exchange) {
            TftBleWallpaperLink.this.sendExchange(attempt, exchange);
        }

        private void notification(BluetoothGatt gatt, UUID uuid, byte[] value) {
            if (!TftBleWallpaperLink.NOTIFY.equals(uuid) || value == null) {
                return;
            }
            final byte[] frame = value.clone();
            TftBleWallpaperLink.this.post(gatt, new GattStep() {
                @Override // TftBleWallpaperLink.GattStep
                public final void apply(TftBleWallpaperLink.Session session) {
                    TftBleWallpaperLink.AnonymousClass2.this.lambda$notification$7(frame, session);
                }
            });
        }

        public /* synthetic */ void lambda$notification$7(byte[] frame, Session attempt) {
            Exchange exchange = attempt.exchange;
            if (exchange == null || exchange.reply != null) {
                return;
            }
            exchange.reply = TftBleWallpaperFrames.reply(frame, attempt.token, exchange.command, exchange.index, exchange.responseLength);
            if (exchange.reply == null) {
                return;
            }
            if (exchange.confirm && Arrays.equals(exchange.reply, TftBleWallpaperLink.OK)) {
                attempt.committed = true;
                TftBleWallpaperLink.this.log(attempt, "TFT 已确认保存");
            }
            if (exchange.capability) {
                TftBleWallpaperLink.this.log(attempt, Arrays.equals(exchange.reply, TftBleWallpaperLink.OK) ? "TFT 已允许换图" : "TFT 未允许换图");
            }
            if (exchange.command == TftBleWallpaperLink.CONTROL && Arrays.equals(exchange.reply, TftBleWallpaperLink.WAIT) && !attempt.waitingForTft) {
                TftBleWallpaperLink.this.log(attempt, "TFT 正在准备换图");
                attempt.waitingForTft = true;
            }
            if (exchange.command == TftBleWallpaperLink.DATA) {
                TftBleWallpaperLink.this.recordDataReceipt(attempt, exchange);
            }
            TftBleWallpaperLink.this.completeExchange(attempt, exchange);
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onCharacteristicChanged(BluetoothGatt gatt, BluetoothGattCharacteristic ch, byte[] value) {
            notification(gatt, ch.getUuid(), value);
        }

        @Override // android.bluetooth.BluetoothGattCallback
        public void onCharacteristicChanged(BluetoothGatt gatt, BluetoothGattCharacteristic ch) {
            if (Build.VERSION.SDK_INT < 33) {
                notification(gatt, ch.getUuid(), ch.getValue());
            }
        }
    }

    public void post(final BluetoothGatt gatt, final GattStep step) {
        this.main.post(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TftBleWallpaperLink.this.lambda$post$9(gatt, step);
            }
        });
    }

    public /* synthetic */ void lambda$post$9(BluetoothGatt gatt, GattStep step) {
        Session attempt = this.session;
        if (attempt == null || attempt.ended || attempt.gatt != gatt) {
            return;
        }
        try {
            step.apply(attempt);
        } catch (RuntimeException e) {
            lambda$startTransfer$5(attempt, "蓝牙操作中断。");
        }
    }

    private void deadline(Session attempt, long millis, Runnable action) {
        clearDeadline(attempt);
        attempt.deadline = action;
        this.main.postDelayed(action, millis);
    }

    private void clearDeadline(Session attempt) {
        if (attempt.deadline != null) {
            this.main.removeCallbacks(attempt.deadline);
        }
        attempt.deadline = null;
    }

    /* renamed from: finish, reason: merged with bridge method [inline-methods] */
    public void lambda$startTransfer$5(Session attempt, String error) {
        finish(attempt, error, false);
    }

    public void finish(final Session attempt, String error, boolean observeAfterDisconnect) {
        if (this.session != attempt || attempt.ended) {
            return;
        }
        attempt.ended = true;
        attempt.endedAt = SystemClock.elapsedRealtime();
        attempt.endError = attempt.committed ? null : error;
        attempt.afterPairing = null;
        clearDeadline(attempt);
        if (attempt.exchange != null) {
            Exchange pending = attempt.exchange;
            log(attempt, "结束时等待命令 0x" + Integer.toHexString(pending.command) + " · 索引 " + pending.index + " · ATT 写入确认 " + pending.attWriteConfirmed + " · TFT 回执 " + (pending.reply != null));
            pending.future.completeExceptionally(new IOException(error != null ? error : "仪表蓝牙连接已结束。"));
            attempt.exchange = null;
        }
        if (attempt.gatt != null) {
            try {
                attempt.gatt.disconnect();
            } catch (SecurityException e) {
            }
            try {
                attempt.gatt.close();
            } catch (SecurityException e2) {
            }
        }
        if (!this.closed && !attempt.committed && observeAfterDisconnect) {
            this.listener.onProgress("连接已断开，正在确认配对状态…", -1);
            deadline(attempt, BOND_REPORT_DELAY_MS, new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.this.lambda$finish$10(attempt);
                }
            });
        } else {
            lambda$finish$10(attempt);
        }
    }

    /* renamed from: completeFinish, reason: merged with bridge method [inline-methods] */
    public void lambda$finish$10(Session attempt) {
        String detail;
        if (this.session != attempt) {
            return;
        }
        this.session = null;
        clearDeadline(attempt);
        updateBondState(attempt, attempt.bondState, readBondState(attempt.device));
        if (attempt.bondReceiver != null) {
            this.context.unregisterReceiver(attempt.bondReceiver);
        }
        String summary = transferSummary(attempt);
        log(attempt, summary + " · 配对状态 " + bondLabel(attempt.bondState));
        String error = attempt.endError;
        if (error != null) {
            log(attempt, error);
            if (attempt.bondFailed) {
                detail = "检测到仪表配对未完成。";
            } else {
                detail = "仪表配对状态：" + bondLabel(attempt.bondState) + "。";
            }
            error = error + "\n" + detail + "\n" + summary;
        }
        if (!this.closed) {
            this.listener.onUploadFinished(error);
        }
    }

    void close() {
        this.closed = true;
        stopScan();
        if (this.session == null) {
            return;
        }
        if (!this.session.ended) {
            lambda$startTransfer$5(this.session, "已退出蓝牙换图。");
        } else {
            lambda$finish$10(this.session);
        }
    }

    String diagnosticLog() {
        return this.diagnostics.toString();
    }

    public void recordDataReceipt(Session attempt, Exchange exchange) {
        if (exchange.responseLength == 4) {
            byte[] reply = exchange.reply;
            int sequence = (reply[0] & 255) | ((reply[1] & 255) << 8) | ((reply[2] & 255) << 16) | (reply[3] << 24);
            if (sequence != attempt.confirmedChunks) {
                log(attempt, "TFT 窗口序号 " + sequence + "，预期 " + attempt.confirmedChunks);
                return;
            }
        }
        attempt.confirmedChunks++;
        attempt.confirmedBytes += exchange.dataLength;
        if (attempt.confirmedChunks == 1 || attempt.confirmedChunks % 16 == 0 || attempt.confirmedChunks == TOTAL_CHUNKS || exchange.responseLength == 4) {
            log(attempt, transferSummary(attempt));
        }
    }

    private String transferSummary(Session attempt) {
        long now = attempt.ended ? attempt.endedAt : SystemClock.elapsedRealtime();
        long millis = now - attempt.startedAt;
        int percent = (attempt.confirmedBytes * 100) / 22184;
        return "已确认 " + attempt.confirmedChunks + "/" + TOTAL_CHUNKS + " 块（" + percent + "%） · 用时 " + millis + " ms";
    }

    public void log(Session attempt, String event) {
        this.diagnostics.append('+').append(SystemClock.elapsedRealtime() - attempt.startedAt).append(" ms · ").append(event).append('\n');
    }

    /* renamed from: TftBleWallpaperLink$3, reason: invalid class name */
    class AnonymousClass3 extends BroadcastReceiver {
        final /* synthetic */ Session val$attempt;

        AnonymousClass3(Session session) {
            this.val$attempt = session;
        }

        @Override // android.content.BroadcastReceiver
        public void onReceive(Context ignored, Intent intent) {
            if (TftBleWallpaperLink.this.session != this.val$attempt || !"android.bluetooth.device.action.BOND_STATE_CHANGED".equals(intent.getAction()) || !this.val$attempt.device.equals(TftBleWallpaperLink.bondDevice(intent))) {
                return;
            }
            int previous = intent.getIntExtra("android.bluetooth.device.extra.PREVIOUS_BOND_STATE", Integer.MIN_VALUE);
            int current = intent.getIntExtra("android.bluetooth.device.extra.BOND_STATE", Integer.MIN_VALUE);
            TftBleWallpaperLink.this.updateBondState(this.val$attempt, previous, current);
            if (this.val$attempt.ended || this.val$attempt.afterPairing == null) {
                return;
            }
            if (current == 12) {
                final Runnable retry = this.val$attempt.afterPairing;
                this.val$attempt.afterPairing = null;
                TftBleWallpaperLink.this.post(this.val$attempt.gatt, new GattStep() {
                    @Override // TftBleWallpaperLink.GattStep
                    public final void apply(TftBleWallpaperLink.Session session) {
                        retry.run();
                    }
                });
            } else if (current == 10) {
                TftBleWallpaperLink.this.lambda$startTransfer$5(this.val$attempt, "仪表配对未完成。");
            }
        }
    }

    private void observeBondState(Session attempt) {
        BroadcastReceiver receiver = new AnonymousClass3(attempt);
        IntentFilter filter = new IntentFilter("android.bluetooth.device.action.BOND_STATE_CHANGED");
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                this.context.registerReceiver(receiver, filter, 2);
            } else {
                this.context.registerReceiver(receiver, filter);
            }
            attempt.bondReceiver = receiver;
        } catch (RuntimeException e) {
            log(attempt, "系统配对状态监听不可用");
        }
    }

    public static BluetoothDevice bondDevice(Intent intent) {
        if (Build.VERSION.SDK_INT >= 33) {
            return intent.getParcelableExtra("android.bluetooth.device.extra.DEVICE", BluetoothDevice.class);
        }
        return (BluetoothDevice) intent.getParcelableExtra("android.bluetooth.device.extra.DEVICE");
    }

    public void updateBondState(Session attempt, int previous, int current) {
        if (current == Integer.MIN_VALUE) {
            return;
        }
        if (previous != current || attempt.bondState != current) {
            log(attempt, "仪表配对：" + bondLabel(previous) + " → " + bondLabel(current));
        }
        if (current == 10 && (previous == 11 || attempt.bondState == 11)) {
            attempt.bondFailed = true;
        } else if (current == 12 || current == 11) {
            attempt.bondFailed = false;
        }
        attempt.bondState = current;
    }

    private static int readBondState(BluetoothDevice device) {
        try {
            return device.getBondState();
        } catch (SecurityException e) {
            return Integer.MIN_VALUE;
        }
    }

    private static String bondLabel(int state) {
        switch (state) {
            case 10:
                return "未配对";
            case 11:
                return "配对中";
            case 12:
                return "已配对";
            default:
                return "未知";
        }
    }

    final class DirectTransport implements TftWallpaperProtocol.Transport {
        private final Session attempt;

        DirectTransport(Session attempt) {
            this.attempt = attempt;
        }

        @Override // TftWallpaperProtocol.Transport
        public void progress(final String stage, final int percent) {
            TftBleWallpaperLink.this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.DirectTransport.this.lambda$progress$0(stage, percent);
                }
            });
        }

        public /* synthetic */ void lambda$progress$0(String stage, int percent) {
            if (TftBleWallpaperLink.this.session != this.attempt || this.attempt.ended) {
                return;
            }
            TftBleWallpaperLink.this.listener.onProgress(stage, percent);
        }

        @Override // TftWallpaperProtocol.Transport
        public byte[] request(int command, int index, byte[] data, int responseLength) throws Exception {
            final Exchange exchange = new Exchange(this.attempt.token, command, index, data, responseLength);
            TftBleWallpaperLink.this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    TftBleWallpaperLink.DirectTransport.this.lambda$request$1(exchange);
                }
            });
            try {
                byte[] reply = exchange.future.get(39000L, TimeUnit.MILLISECONDS);
                if (exchange.capability && Arrays.equals(reply, TftBleWallpaperLink.DENIED)) {
                    throw new IOException("仪表尚未开放换图或有任务在进行。请在仪表打开「设置 → 蓝牙换图」后重试。");
                }
                return reply;
            } catch (ExecutionException error) {
                throw new IOException(error.getCause().getMessage(), error);
            }
        }

        public /* synthetic */ void lambda$request$1(Exchange exchange) {
            TftBleWallpaperLink.this.submit(this.attempt, exchange);
        }

        @Override // TftWallpaperProtocol.Transport
        public void pause(int millis) throws InterruptedException {
            Thread.sleep(millis);
        }
    }

    static final class Session {
        Runnable afterPairing;
        boolean bondFailed;
        BroadcastReceiver bondReceiver;
        int bondState;
        boolean committed;
        int confirmedBytes;
        int confirmedChunks;
        Runnable deadline;
        final BluetoothDevice device;
        String endError;
        boolean ended;
        long endedAt;
        Exchange exchange;
        BluetoothGatt gatt;
        final byte[] image;
        boolean pairingRequested;
        BluetoothGattCharacteristic receiver;
        boolean waitingForTft;
        BluetoothGattCharacteristic writer;
        final byte[] token = new byte[4];
        final long startedAt = SystemClock.elapsedRealtime();
        Stage stage = Stage.CONNECT;

        Session(BluetoothDevice device, byte[] image) {
            TftBleWallpaperLink.TOKENS.nextBytes(this.token);
            this.device = device;
            this.image = image;
        }
    }

    static final class Exchange {
        boolean attWriteConfirmed;
        final boolean capability;
        final int command;
        final boolean confirm;
        final int dataLength;
        final byte[] frame;
        final CompletableFuture<byte[]> future = new CompletableFuture<>();
        final int index;
        byte[] reply;
        final int responseLength;

        Exchange(byte[] token, int command, int index, byte[] data, int responseLength) {
            this.frame = TftBleWallpaperFrames.request(token, command, index, data);
            this.command = command;
            this.index = index;
            this.responseLength = responseLength;
            this.dataLength = data.length;
            this.capability = command == TftBleWallpaperLink.CONTROL && Arrays.equals(data, TftBleWallpaperLink.CAPABILITY);
            this.confirm = command == TftBleWallpaperLink.CONTROL && Arrays.equals(data, TftBleWallpaperLink.CONFIRM);
        }
    }

    private static byte[] bytes(String value) {
        return value.getBytes(StandardCharsets.US_ASCII);
    }
}
