package com.slilage.ninebotdebugfull;

public final class DisOtaPlanSelfTest {
    private static int assertions;

    public static void main(String[] args) {
        byte[] firmware = new byte[103688];
        for (int i = 0; i < firmware.length; i++) {
            firmware[i] = (byte) i;
        }
        // 默认（未手动开快速）128B 稳定模式，即使 MTU 足够、非 F90M
        DisOtaPlan standard = new DisOtaPlan(firmware, 517, false, "0WDA0000000000", false);
        require(!standard.locked && !standard.fast, "default standard 128");
        require(standard.packet(0).length == 128, "standard packet 128");
        require(standard.offset(0) == 0 && standard.offset(1) == 128, "standard offsets");
        // 手动开快速 + MTU 足够 + 非 F90M 才走 224B 扇区对齐
        DisOtaPlan fast = new DisOtaPlan(firmware, 517, false, "0WDA0000000000", true);
        require(!fast.locked && fast.fast, "manual fast 224");
        require(fast.packet(0).length == 224, "fast packet 224");
        require(fast.packetCount() < standard.packetCount(), "fast fewer packets");
        require(fast.offset(0) == 0 && fast.offset(1) == 224, "fast offsets");
        // F90M 方案锁定 128B，即使手动开快速、MTU 足够
        DisOtaPlan locked = new DisOtaPlan(firmware, 517, true, null, true);
        require(locked.locked && !locked.fast, "f90m profile locked to standard");
        require(locked.packet(0).length == 128, "locked packet 128");
        // F90M 序列号（N9DF）同样锁定，手动开快速也不生效
        DisOtaPlan bySerial = new DisOtaPlan(firmware, 517, false, "N9DF0000000000", true);
        require(bySerial.locked && !bySerial.fast, "f90m serial locked");
        // MTU 不足降级标准模式（非锁定），手动开快速也不生效
        DisOtaPlan slow = new DisOtaPlan(firmware, 100, false, null, true);
        require(!slow.locked && !slow.fast, "low mtu standard");
        require(slow.packet(0).length == 128, "low mtu packet 128");
        // MTU 恰为 240 可走快速，239 不行
        require(new DisOtaPlan(firmware, 240, false, null, true).fast, "mtu 240 fast");
        require(!new DisOtaPlan(firmware, 239, false, null, true).fast, "mtu 239 standard");
        // 末包补零到 128
        byte[] tail = locked.packet(locked.packetCount() - 1);
        require(tail.length == 128, "tail padded to 128");
        // 车型表：Fz110 / F90M
        require("Fz110".equals(VehicleModelCatalog.displayName("N9DP0000000000")), "Fz110 catalog");
        require("F90M".equals(VehicleModelCatalog.displayName("N9DF0000000000")), "F90M catalog");
        require(VehicleModelCatalog.isF90mSerial("N9DF0000000000"), "isF90mSerial");
        require("****0000".equals(VehicleModelCatalog.visibleDeviceName("N9DF0000000000")),
                "f90m name masked");
        require("F90M".equals(VehicleModelCatalog.scanLabel("N9DF0000000000")), "f90m scan label");
        System.out.println("DisOtaPlanSelfTest PASS (" + assertions + " assertions)");
    }

    private static void require(boolean condition, String label) {
        assertions++;
        if (!condition) throw new AssertionError(label);
    }
}
