package com.slilage.ninebotdebugfull;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * DIS OTA 分包计划（上游 v2.9.3）：默认 128B 稳定模式；224B 扇区对齐
 * 快速模式仅在用户手动开启（fastRequested）且 MTU 足够时使用，属实验
 * 功能。F90M / Fz110 方案或 F90M 序列号锁定 128B 稳定模式，即使手动
 * 开启快速模式也不生效。分包不跨 4096 扇区边界。
 */
final class DisOtaPlan {
    private static final int FAST = 224;
    private static final int FAST_MIN_MTU = 240;
    private static final int SECTOR = 4096;
    private static final int STANDARD = 128;

    final boolean fast;
    final boolean locked;
    private final byte[] firmware;
    private final List<Integer> offsets = new ArrayList<>();

    DisOtaPlan(byte[] firmware, int mtu, boolean f90mProfile, String serial,
               boolean fastRequested) {
        this.firmware = firmware;
        this.locked = f90mProfile || VehicleModelCatalog.isF90mSerial(serial);
        this.fast = fastRequested && !locked && mtu >= FAST_MIN_MTU;
        int limit = fast ? FAST : STANDARD;
        int offset = 0;
        while (offset < firmware.length) {
            offsets.add(offset);
            int remaining = Math.min(SECTOR - (offset % SECTOR), firmware.length - offset);
            offset += Math.min(limit, remaining);
        }
    }

    int packetCount() {
        return offsets.size();
    }

    int offset(int index) {
        return offsets.get(index);
    }

    byte[] packet(int index) {
        int start = offsets.get(index);
        int end = index + 1 < offsets.size() ? offsets.get(index + 1) : firmware.length;
        // 标准模式末包补零到 128B（copyOfRange 越界部分为 0）。
        return Arrays.copyOfRange(firmware, start, fast ? end : start + STANDARD);
    }
}
