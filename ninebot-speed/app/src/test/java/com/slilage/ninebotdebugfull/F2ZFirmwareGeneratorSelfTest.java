package com.slilage.ninebotdebugfull;

import java.nio.file.Files;
import java.nio.file.Path;

public final class F2ZFirmwareGeneratorSelfTest {
    private static int assertions;

    public static void main(String[] args) throws Exception {
        Path assets = args.length > 0 ? Path.of(args[0]) : Path.of("app/src/main/assets");
        byte[] base = Files.readAllBytes(assets.resolve(F2ZFirmwareGenerator.BASE_ASSET));
        require(base.length == F2ZFirmwareGenerator.BASE_SIZE, "base size");
        require(F2ZFirmwareGenerator.BASE_SHA256.equals(F2ZFirmwareGenerator.sha256Hex(base)),
                "base sha256");

        F2ZFirmwareGenerator.Result def =
                F2ZFirmwareGenerator.generate(base, new F2ZFirmwareGenerator.Config());
        require(def.bytes.length == 430160, "default size");
        require(F2ZFirmwareGenerator.DEFAULT_ENCRYPTED_SHA256.equals(def.sha256),
                "default encrypted sha256 matches upstream v2.9.2");
        require(def.fileName.startsWith("F2Z110MAX_DIS2401_"), "default file name prefix");
        // TEA 回解应得到明文容器
        byte[] plain = new NinebotTea().decrypt(def.bytes);
        require(plain.length == F2ZFirmwareGenerator.BASE_SIZE, "decrypted size");

        F2ZFirmwareGenerator.Config custom = new F2ZFirmwareGenerator.Config();
        custom.parkingMode = 0;
        custom.runningEnabled = false;
        custom.displayEnabled = false;
        F2ZFirmwareGenerator.Result other = F2ZFirmwareGenerator.generate(base, custom);
        require(!other.sha256.equals(def.sha256), "custom config changes output");

        boolean rejected = false;
        try {
            F2ZFirmwareGenerator.Config bad = new F2ZFirmwareGenerator.Config();
            bad.parkingMode = 1;
            F2ZFirmwareGenerator.generate(base, bad);
        } catch (IllegalArgumentException expected) {
            rejected = true;
        }
        require(rejected, "invalid mode rejected");
        System.out.println("F2ZFirmwareGeneratorSelfTest PASS (" + assertions + " assertions)");
    }

    private static void require(boolean condition, String label) {
        assertions++;
        if (!condition) throw new AssertionError(label);
    }
}
