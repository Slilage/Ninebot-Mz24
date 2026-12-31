package com.slilage.ninebotdebugfull;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.Locale;

/**
 * F2z 110 Max DIS 2401 灯效固件生成（上游 v2.9.2）。
 * 只改两路灯效配置字与容器 CRC，底包固定为版本六 DIS 2401。
 */
final class F2ZFirmwareGenerator {
    static final String BASE_ASSET = "F2Z_110MAX_DIS_2401_lighting_base.bin";
    static final String BASE_SHA256 =
            "eee3fe2abb4b8f6d9bfd48ee614c2651f0749c97040eb074fe95f327917fedaa";
    static final int BASE_SIZE = 430156;
    static final String DEFAULT_ENCRYPTED_SHA256 =
            "7dd254148e523a4a1795a79ba817fe2a7533627b0e0bbdc8fe37dc55e078198f";

    private static final int CONFIG_MAGIC = 1279743542;
    private static final int CONFIG_MAGIC_OFFSET = 424928;
    private static final int CONTAINER_CRC_OFFSET = 16;
    private static final int CONTAINER_HEADER_SIZE = 1024;
    private static final int DECLARED_IMAGE_SIZE = 429128;
    private static final int FREQUENCY_HZ = 4;
    private static final int PARKING_COLOR2 = 55295;
    private static final int POWER_COLOR1 = 16738740;
    private static final int POWER_COLOR2 = 55295;
    private static final int RUNNING_COLOR2 = 16732120;
    private static final int CODE_SIGNATURE_OFFSET = 423316;
    private static final int ENCRYPTED_SIZE = 430160;
    private static final int[] OFFSETS = {
            424932, 424936, 424940, 424944, 424948, 424952, 424956, 424960,
            424964, 424968, 424972, 424976, 424980, 424984, 424988, 424992,
            424996, 425000, 425004, 425008
    };
    private static final byte[] MAGIC = "RAW D3X2FCT\0".getBytes(StandardCharsets.US_ASCII);
    private static final byte[] CODE_SIGNATURE = hex("2de9ff5083b00020");
    private static final int[] CRC_TABLE = new int[256];

    static {
        for (int n = 0; n < 256; n++) {
            int c = n;
            for (int k = 0; k < 8; k++) {
                c = (c & 1) != 0 ? (c >>> 1) ^ 0xEDB88320 : c >>> 1;
            }
            CRC_TABLE[n] = c;
        }
    }

    private F2ZFirmwareGenerator() { }

    static final class Config {
        int parkingMode = 2;
        int parkingShift = 3;
        int parkingColor = POWER_COLOR1;
        boolean runningEnabled = true;
        int runningMode = 2;
        int runningShift = 3;
        int runningColor = 8900346;
        boolean displayEnabled = true;
    }

    static final class Result {
        final byte[] bytes;
        final String fileName;
        final String sha256;
        final String summary;

        Result(byte[] bytes, String sha256, String fileName, String summary) {
            this.bytes = bytes;
            this.sha256 = sha256;
            this.fileName = fileName;
            this.summary = summary;
        }
    }

    static Result generate(byte[] base, Config config) throws Exception {
        if (base == null || base.length != BASE_SIZE) {
            throw new SecurityException("内置底包大小不正确");
        }
        if (!BASE_SHA256.equalsIgnoreCase(sha256Hex(base))) {
            throw new SecurityException("内置底包校验失败，已停止生成");
        }
        if (config == null) {
            throw new IllegalArgumentException("缺少灯效参数");
        }
        int[] derived = deriveConfig(config);
        byte[] plain = base.clone();
        if (!Arrays.equals(Arrays.copyOfRange(plain, 0, MAGIC.length), MAGIC)) {
            throw new SecurityException("底包车型容器不匹配");
        }
        if (!Arrays.equals(Arrays.copyOfRange(plain, CODE_SIGNATURE_OFFSET,
                CODE_SIGNATURE_OFFSET + CODE_SIGNATURE.length), CODE_SIGNATURE)) {
            throw new SecurityException("版本六附加代码入口特征不匹配");
        }
        if (read32(plain, CONFIG_MAGIC_OFFSET) != CONFIG_MAGIC) {
            throw new SecurityException("版本六参数区标识不匹配");
        }
        int declaredSize = read32(plain, 12);
        if (declaredSize != DECLARED_IMAGE_SIZE
                || declaredSize + CONTAINER_HEADER_SIZE + 4 != plain.length) {
            throw new SecurityException("底包镜像长度不匹配");
        }
        for (int i = 0; i < OFFSETS.length; i++) {
            write32(plain, OFFSETS[i], derived[i]);
        }
        write32(plain, CONTAINER_CRC_OFFSET,
                crc32(plain, CONTAINER_HEADER_SIZE, declaredSize + CONTAINER_HEADER_SIZE));
        boolean[] allowed = new boolean[plain.length];
        for (int i = 0; i < 4; i++) {
            allowed[CONTAINER_CRC_OFFSET + i] = true;
        }
        for (int offset : OFFSETS) {
            for (int i = 0; i < 4; i++) {
                allowed[offset + i] = true;
            }
        }
        for (int i = 0; i < plain.length; i++) {
            if (plain[i] != base[i] && !allowed[i]) {
                throw new SecurityException(
                        "检测到预期之外的固件修改：0x" + Integer.toHexString(i));
            }
        }
        byte[] encrypted = new NinebotTea().encrypt(plain);
        if (encrypted.length != ENCRYPTED_SIZE) {
            throw new IllegalStateException("固件包大小异常：" + encrypted.length);
        }
        return new Result(encrypted, sha256Hex(encrypted), fileName(config), summary(config));
    }

    static String fileName(Config config) {
        String running = config.runningEnabled ? modeName(config.runningMode) : "已关闭";
        return "F2Z110MAX_DIS2401_P档" + modeName(config.parkingMode)
                + "_行车" + running + "_单色_版本六.bin";
    }

    static String summary(Config config) {
        return "P 档 " + modeName(config.parkingMode) + " · 行车 "
                + (config.runningEnabled ? modeName(config.runningMode) : "已关闭");
    }

    static String modeName(int mode) {
        return mode == 0 ? "常亮" : mode == 2 ? "呼吸" : "未知";
    }

    static String sha256Hex(byte[] data) throws Exception {
        byte[] digest = MessageDigest.getInstance("SHA-256").digest(data);
        StringBuilder out = new StringBuilder(digest.length * 2);
        for (byte value : digest) {
            out.append(String.format(Locale.US, "%02x", value & 0xFF));
        }
        return out.toString();
    }

    private static int[] deriveConfig(Config config) {
        validate(config.parkingMode, config.parkingShift, config.parkingColor, "P 档");
        validate(config.runningMode, config.runningShift, config.runningColor, "行车灯");
        int[] words = new int[OFFSETS.length];
        words[0] = 1;
        words[1] = 10000;
        words[2] = 3000;
        words[3] = 100;
        words[4] = 250;
        words[5] = 0;
        words[6] = 50;
        words[7] = packedWord(1, FREQUENCY_HZ, POWER_COLOR1);
        words[8] = POWER_COLOR2;
        words[9] = 3;
        words[10] = packedWord(config.parkingMode, FREQUENCY_HZ, config.parkingColor);
        words[11] = PARKING_COLOR2;
        words[12] = config.parkingShift;
        words[13] = config.runningEnabled
                ? packedWord(config.runningMode, FREQUENCY_HZ, config.runningColor) : 0;
        words[14] = config.runningEnabled ? RUNNING_COLOR2 : 0;
        words[15] = config.runningEnabled ? config.runningShift : 0;
        words[16] = config.displayEnabled ? 1 : 0;
        words[17] = 1;
        words[18] = 0;
        words[19] = 60;
        return words;
    }

    private static void validate(int mode, int shift, int color, String label) {
        if (mode != 0 && mode != 2) {
            throw new IllegalArgumentException(label + "灯效仅支持常亮或呼吸");
        }
        if (shift < 1 || shift > 5) {
            throw new IllegalArgumentException(label + "呼吸周期无效");
        }
        if (color < 0 || color > 16777215) {
            throw new IllegalArgumentException(label + "颜色格式无效");
        }
    }

    private static int packedWord(int mode, int hz, int color) {
        int packedMode = (((hz - 1) << 3) | mode) & 0xFF;
        return (packedMode << 24) | (color & 16777215);
    }

    private static int crc32(byte[] data, int start, int end) {
        int crc = -1;
        for (int i = start; i < end; i++) {
            crc = CRC_TABLE[((data[i] & 0xFF) ^ crc) & 0xFF] ^ (crc >>> 8);
        }
        return ~crc;
    }

    private static int read32(byte[] data, int offset) {
        return (data[offset] & 0xFF)
                | ((data[offset + 1] & 0xFF) << 8)
                | ((data[offset + 2] & 0xFF) << 16)
                | ((data[offset + 3] & 0xFF) << 24);
    }

    private static void write32(byte[] data, int offset, int value) {
        data[offset] = (byte) (value & 0xFF);
        data[offset + 1] = (byte) ((value >>> 8) & 0xFF);
        data[offset + 2] = (byte) ((value >>> 16) & 0xFF);
        data[offset + 3] = (byte) ((value >>> 24) & 0xFF);
    }

    private static byte[] hex(String value) {
        byte[] out = new byte[value.length() / 2];
        for (int i = 0; i < out.length; i++) {
            out[i] = (byte) Integer.parseInt(value.substring(i * 2, i * 2 + 2), 16);
        }
        return out;
    }
}
