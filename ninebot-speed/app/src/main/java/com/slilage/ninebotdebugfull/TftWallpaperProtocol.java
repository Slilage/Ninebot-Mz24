package com.slilage.ninebotdebugfull;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.zip.Adler32;

final class TftWallpaperProtocol {
    private static final int BEGIN = 118;
    private static final int CHUNK_SIZE = 128;
    private static final int CONTROL = 138;
    private static final int DATA = 119;
    static final int F7_INDEX = 247;
    private static final int FINISH = 120;
    static final int HEIGHT = 145;
    private static final int IMAGE_END = 17924;
    private static final int PIXEL_OFFSET = 524;
    static final int SIZE = 22184;
    static final int WIDTH = 120;
    private static final byte[] MAGIC = {78, 66, 71, 49};
    private static final byte[] OK = ascii("NBG1OK");
    private static final byte[] WAIT = ascii("NBG1WT");
    private static final int PALETTE_OFFSET = 12;
    private static final int WALLPAPER_SLOT = 5;
    private static final int[] DITHER = {0, 8, 2, 10, PALETTE_OFFSET, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, WALLPAPER_SLOT};

    interface Transport {
        void pause(int i) throws Exception;

        void progress(String str, int i);

        byte[] request(int i, int i2, byte[] bArr, int i3) throws Exception;
    }

    private TftWallpaperProtocol() {
    }

    static byte[] pack(int[] pixels) {
        int i;
        if (pixels.length != 17400) {
            throw new IllegalArgumentException("首页背景尺寸无效");
        }
        byte[] image = new byte[SIZE];
        System.arraycopy(MAGIC, 0, image, 0, MAGIC.length);
        int i2 = 4;
        int i3 = 120;
        put16(image, 4, 120);
        int i4 = HEIGHT;
        put16(image, 6, HEIGHT);
        int index = 0;
        while (true) {
            i = 3;
            if (index >= 256) {
                break;
            }
            int r = ((index >>> WALLPAPER_SLOT) * 31) / 7;
            int g = (((index >>> 2) & 7) * 63) / 7;
            int b = ((index & 3) * 31) / 3;
            put16(image, (index * 2) + PALETTE_OFFSET, (r << 11) | (g << WALLPAPER_SLOT) | b);
            index++;
        }
        int y = 0;
        while (y < i4) {
            int x = 0;
            while (x < i3) {
                int offset = (y * 120) + x;
                int pixel = pixels[offset];
                int dither = DITHER[((y & 3) * i2) + (x & 3)];
                int r2 = quantize((pixel >>> 16) & 255, 7, dither);
                int g2 = quantize((pixel >>> 8) & 255, 7, dither);
                int b2 = quantize(pixel & 255, i, dither);
                image[offset + PIXEL_OFFSET] = (byte) ((r2 << WALLPAPER_SLOT) | (g2 << 2) | b2);
                x++;
                i2 = 4;
                i3 = 120;
                i = 3;
            }
            y++;
            i2 = 4;
            i3 = 120;
            i4 = HEIGHT;
            i = 3;
        }
        Adler32 checksum = new Adler32();
        checksum.update(image, PALETTE_OFFSET, 17912);
        int value = (int) checksum.getValue();
        put16(image, 8, value);
        put16(image, 10, value >>> 16);
        byte[] footer = ascii("NBG!");
        System.arraycopy(footer, 0, image, SIZE - footer.length, footer.length);
        return image;
    }

    private static int quantize(int channel, int steps, int dither) {
        return (((channel * steps) * 16) + (dither * 255)) / 4080;
    }

    static void upload(Transport transport, byte[] image) throws Exception {
        byte[] chunk;
        byte[] begin;
        char c;
        int i;
        int length = image.length;
        int i2 = SIZE;
        require(length == SIZE, "首页背景文件长度无效。");
        transport.progress("检查 TFT 固件", 0);
        try {
            require(Arrays.equals(control(transport, "NBG1?!"), OK), "TFT 版本不匹配。");
            boolean completed = false;
            try {
                waitForReady(transport);
                byte[] begin2 = new byte[27];
                put16(begin2, 0, SIZE);
                begin2[4] = 1;
                System.arraycopy(MAGIC, 0, begin2, WALLPAPER_SLOT, MAGIC.length);
                begin2[9] = 1;
                byte[] digest = MessageDigest.getInstance("MD5").digest(image);
                System.arraycopy(digest, 0, begin2, 11, digest.length);
                byte[] ready = transport.request(BEGIN, WALLPAPER_SLOT, begin2, 11);
                int window = (ready[1] & 255) | ((ready[2] & 255) << 8);
                int i3 = -1;
                require(ready[0] == 1 && window >= 1 && window <= 64 && read32(ready, 3) == -1, "TFT 暂未准备好接收背景图。");
                int offset = 0;
                int sequence = 0;
                while (offset < i2) {
                    int end = Math.min(offset + CHUNK_SIZE, i2);
                    int index = sequence % window;
                    byte[] chunk2 = Arrays.copyOfRange(image, offset, end);
                    if (index == window - 1) {
                        chunk = chunk2;
                    } else if (end == i2) {
                        chunk = chunk2;
                    } else {
                        transport.request(DATA, index, chunk2, i3);
                        begin = begin2;
                        i = i2;
                        c = 4;
                        transport.pause(25);
                        offset += CHUNK_SIZE;
                        sequence++;
                        i2 = i;
                        begin2 = begin;
                        i3 = -1;
                        continue;
                    }
                    int received = read32(transport.request(DATA, index, chunk, 4), 0);
                    require(received == sequence, "背景图传输不完整，已停止。");
                    begin = begin2;
                    i = SIZE;
                    c = 4;
                    transport.progress("正在发送背景图", ((end * 90) / SIZE) + 4);
                    transport.pause(25);
                    offset += CHUNK_SIZE;
                    sequence++;
                    i2 = i;
                    begin2 = begin;
                    i3 = -1;
                }
                transport.progress("正在校验背景图", 97);
                transport.request(120, 0, new byte[0], 0);
                require(Arrays.equals(control(transport, "NBG1ON"), OK), "TFT 校验背景图失败。");
                completed = true;
            } finally {
                if (!completed) {
                    try {
                        control(transport, "NBG1AB");
                    } catch (Exception ignored) {
                    }
                }
            }
        } catch (Exception error) {
            throw new IOException("请先写入配套的 MZMIX2024 背景版 TFT 固件。", error);
        }
    }

    private static void waitForReady(Transport transport) throws Exception {
        long deadline = System.nanoTime() + 3000000000L;
        byte[] reply = control(transport, "NBG1ST");
        while (Arrays.equals(reply, WAIT) && System.nanoTime() < deadline) {
            transport.pause(100);
            reply = control(transport, "NBG1ST");
        }
        require(Arrays.equals(reply, OK), "TFT 暂未准备好换图，请稍后再试。");
    }

    private static byte[] control(Transport transport, String value) throws Exception {
        return transport.request(CONTROL, WALLPAPER_SLOT, ascii(value), 6);
    }

    static byte[] tunnelRequest(int command, int index, byte[] data) {
        if (data == null || data.length > 255 || command < 0 || command > 255 || index < 0 || index > 255) {
            throw new IllegalArgumentException("壁纸隧道请求字段无效");
        }
        byte[] wrapped = new byte[data.length + 4];
        wrapped[0] = 87;
        wrapped[1] = (byte) command;
        wrapped[2] = (byte) index;
        wrapped[3] = (byte) data.length;
        System.arraycopy(data, 0, wrapped, 4, data.length);
        return wrapped;
    }

    static byte[] tunnelFrame(int command, int index, byte[] data) {
        byte[] wrapped = tunnelRequest(command, index, data);
        byte[] frame = new byte[wrapped.length + 7];
        frame[0] = 90;
        frame[1] = -91;
        frame[2] = (byte) wrapped.length;
        frame[3] = 62;
        frame[4] = 1;
        frame[WALLPAPER_SLOT] = 112;
        frame[6] = -9;
        System.arraycopy(wrapped, 0, frame, 7, wrapped.length);
        return frame;
    }

    public static boolean isTunnelReply(byte[] frame, int command, int length) {
        if (length < 0 || length > 255) {
            return false;
        }
        int wrappedLength = length + 4;
        int responseIndex = command == CONTROL ? WALLPAPER_SLOT : 0;
        return frame != null && frame.length == wrappedLength + 7 && (frame[2] & 255) == wrappedLength && frame[0] == 90 && (frame[1] & 255) == 165 && frame[3] == 1 && frame[4] == 62 && (frame[WALLPAPER_SLOT] & 255) == 113 && (frame[6] & 255) == F7_INDEX && frame[7] == 87 && (frame[8] & 255) == command && (frame[9] & 255) == responseIndex && (255 & frame[10]) == length;
    }

    static byte[] unwrapTunnelReply(byte[] frame, int command, int length) {
        if (!isTunnelReply(frame, command, length)) {
            throw new IllegalArgumentException("DIS 壁纸隧道回执无效");
        }
        return Arrays.copyOfRange(frame, 11, frame.length);
    }

    private static byte[] ascii(String value) {
        return value.getBytes(StandardCharsets.US_ASCII);
    }

    private static void put16(byte[] data, int offset, int value) {
        data[offset] = (byte) value;
        data[offset + 1] = (byte) (value >>> 8);
    }

    private static int read32(byte[] data, int offset) {
        return (data[offset] & 255) | ((data[offset + 1] & 255) << 8) | ((data[offset + 2] & 255) << 16) | (data[offset + 3] << 24);
    }

    private static void require(boolean condition, String message) throws IOException {
        if (!condition) {
            throw new IOException(message);
        }
    }
}
