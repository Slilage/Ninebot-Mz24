package com.slilage.ninebotdebugfull;

import java.util.Arrays;

final class TftBleWallpaperFrames {
    private static final int COMMAND_OFFSET = 8;
    private static final int CONTROL = 138;
    private static final int HEADER_SIZE = 11;
    private static final int INDEX_OFFSET = 9;
    private static final int LENGTH_OFFSET = 10;
    private static final int MAX_PAYLOAD = 128;
    static final int MIN_MTU = 142;
    private static final int TOKEN_OFFSET = 4;
    private static final int WALLPAPER_SLOT = 5;
    private static final byte[] REQUEST_MAGIC = {78, 66, 87, 49};
    private static final byte[] REPLY_MAGIC = {78, 66, 82, 49};

    private TftBleWallpaperFrames() {
    }

    static byte[] request(byte[] token, int command, int index, byte[] payload) {
        if (token.length != TOKEN_OFFSET || payload.length > MAX_PAYLOAD || (command & (-256)) != 0 || (index & (-256)) != 0) {
            throw new IllegalArgumentException("TFT 壁纸请求字段无效。");
        }
        byte[] frame = Arrays.copyOf(REQUEST_MAGIC, payload.length + HEADER_SIZE);
        System.arraycopy(token, 0, frame, TOKEN_OFFSET, token.length);
        frame[COMMAND_OFFSET] = (byte) command;
        frame[INDEX_OFFSET] = (byte) index;
        frame[LENGTH_OFFSET] = (byte) payload.length;
        System.arraycopy(payload, 0, frame, HEADER_SIZE, payload.length);
        return frame;
    }

    static byte[] reply(byte[] frame, byte[] token, int command, int requestIndex, int responseLength) {
        int expectedIndex = command == CONTROL ? WALLPAPER_SLOT : responseLength < 0 ? requestIndex : 0;
        int expectedLength = Math.max(responseLength, 0);
        if (frame == null || frame.length != expectedLength + HEADER_SIZE || (frame[COMMAND_OFFSET] & 255) != command || (frame[INDEX_OFFSET] & 255) != expectedIndex || (frame[LENGTH_OFFSET] & 255) != expectedLength) {
            return null;
        }
        for (int i = 0; i < REPLY_MAGIC.length; i++) {
            if (frame[i] != REPLY_MAGIC[i] || frame[i + TOKEN_OFFSET] != token[i]) {
                return null;
            }
        }
        return Arrays.copyOfRange(frame, HEADER_SIZE, frame.length);
    }
}
