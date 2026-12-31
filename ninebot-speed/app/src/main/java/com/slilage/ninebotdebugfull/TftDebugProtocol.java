package com.slilage.ninebotdebugfull;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.ArrayList;
import java.util.List;

final class TftDebugProtocol {
    static final int COMMAND = 144;
    static final int SNAPSHOT_BYTES = 44;
    private static final byte[] REQUEST_MAGIC = {78, 66, 87, 49};
    private static final byte[] REPLY_MAGIC = {78, 66, 82, 49};
    private static final byte[] SNAPSHOT_MAGIC = {68, 66, 71, 49, 1};

    private TftDebugProtocol() {
    }

    static byte[] request(int token, int index, byte[] payload) {
        if ((index & (-256)) != 0 || payload.length > 128) {
            throw new IllegalArgumentException("TFT 调试请求字段无效");
        }
        ByteBuffer frame = ByteBuffer.allocate(payload.length + 11).order(ByteOrder.LITTLE_ENDIAN);
        frame.put(REQUEST_MAGIC).putInt(token).put((byte) -112).put((byte) index).put((byte) payload.length).put(payload);
        return frame.array();
    }

    static byte[] enable(int token) {
        return request(token, 0, new byte[]{68, 66, 71, 49, 79, 78});
    }

    static byte[] disable(int token) {
        return request(token, 0, new byte[]{68, 66, 71, 49, 79, 70});
    }

    static byte[] snapshot(int token) {
        return request(token, 1, new byte[0]);
    }

    static Snapshot parse(byte[] frame, int expectedToken) {
        if (frame == null || frame.length != 55) {
            return null;
        }
        ByteBuffer data = ByteBuffer.wrap(frame).order(ByteOrder.LITTLE_ENDIAN);
        for (byte value : REPLY_MAGIC) {
            if (data.get() != value) {
                return null;
            }
        }
        if (data.getInt() != expectedToken || (data.get() & 255) != COMMAND || (data.get() & 255) != 1 || (data.get() & 255) != SNAPSHOT_BYTES) {
            return null;
        }
        byte[] body = new byte[SNAPSHOT_BYTES];
        data.get(body);
        for (int i = 0; i < SNAPSHOT_MAGIC.length; i++) {
            if (body[i] != SNAPSHOT_MAGIC[i]) {
                return null;
            }
        }
        ByteBuffer values = ByteBuffer.wrap(body).order(ByteOrder.LITTLE_ENDIAN);
        Snapshot snapshot = new Snapshot();
        snapshot.active = body[5] != 0;
        snapshot.page = body[6] & 255;
        snapshot.nativePage = body[7] & 255;
        snapshot.selection = body[8] & 255;
        snapshot.queueDepth = body[9] & 255;
        snapshot.speed = values.getShort(10) & 65535;
        snapshot.power = values.getShort(12);
        snapshot.voltage = values.getShort(14) & 65535;
        snapshot.current = values.getShort(16) & 65535;
        snapshot.tick = values.getInt(18) & 4294967295L;
        snapshot.sequence = values.getInt(22) & 4294967295L;
        int count = Math.min(body[26] & 255, 8);
        snapshot.events = new ArrayList<>(count);
        for (int i2 = 0; i2 < count; i2++) {
            int event = values.getShort((i2 * 2) + 28) & 65535;
            if (event != 65535) {
                snapshot.events.add(Integer.valueOf(event));
            }
        }
        return snapshot;
    }

    static final class Snapshot {
        boolean active;
        int current;
        List<Integer> events;
        int nativePage;
        int page;
        int power;
        int queueDepth;
        int selection;
        long sequence;
        int speed;
        long tick;
        int voltage;

        Snapshot() {
        }
    }
}
