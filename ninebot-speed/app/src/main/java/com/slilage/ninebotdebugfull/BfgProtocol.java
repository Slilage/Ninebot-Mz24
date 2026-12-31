package com.slilage.ninebotdebugfull;

/**
 * Read-only BFG battery metering, ported from Boos4721/NinebotDebug-iOS
 * 2.9.4 (BFGSnapshot / BFGRegister). Registers are read one at a time over
 * the authenticated Encryption2 session; nothing is written or calibrated.
 */
public final class BfgProtocol {
    private BfgProtocol() {
    }

    public enum Register {
        PROFILE(0x10, 0x00, 1),
        CHARGE(0x10, 0x02, 1),
        CAPACITY(0x10, 0x1C, 2),
        DISPLAY_VOLTAGE(0x01, 0x92, 2);

        final int module;
        final int index;
        final int length;

        Register(int module, int index, int length) {
            this.module = module;
            this.index = index;
            this.length = length;
        }

        public byte[] request() {
            return new byte[]{0x5A, (byte) 0xA5, 1, 0x3E, (byte) module, 0x01,
                    (byte) index, (byte) length};
        }

        public boolean isReply(byte[] frame) {
            return valueFrom(frame) >= 0;
        }

        /** Parsed register value, or -1 when the frame is not this reply. */
        public int valueFrom(byte[] frame) {
            if (frame == null || frame.length < 7 + length || frame.length > 9
                    || (frame[0] & 0xFF) != 0x5A || (frame[1] & 0xFF) != 0xA5
                    || (frame[2] & 0xFF) != frame.length - 7
                    || (frame[3] & 0xFF) != module || (frame[4] & 0xFF) != 0x3E
                    || (frame[5] & 0xFF) != 0x04 || (frame[6] & 0xFF) != index) {
                return -1;
            }
            // Some meters return a full word for single-byte reads.
            return length == 1 ? frame[7] & 0xFF
                    : (frame[7] & 0xFF) | ((frame[8] & 0xFF) << 8);
        }
    }

    public static final class Snapshot {
        // BFG voltage codes are zero-based. The DIS configuration starts at one.
        private static final int[] VOLTAGES = {72, 60, 48};
        private static final int[] CAPACITIES = {20000, 10500, 18000, 36000, 10500,
                26000, 14000, 38000, 13000, 22000, 39000, 45000, 46000, 55000,
                52000, 18000};

        public final int profile;
        public final int charge;
        public final int reportedCapacityMAh;
        /** Raw DIS voltage configuration word, or -1 when it did not reply. */
        public final int displayVoltageConfig;

        public Snapshot(int profile, int charge, int reportedCapacityMAh,
                        int displayVoltageConfig) {
            this.profile = profile;
            this.charge = charge;
            this.reportedCapacityMAh = reportedCapacityMAh;
            this.displayVoltageConfig = displayVoltageConfig;
        }

        /** Remaining charge in percent, or -1 when out of range. */
        public int chargePercent() {
            return charge <= 100 ? charge : -1;
        }

        /** Nominal voltage from the profile code, or -1 when unknown. */
        public int nominalVoltage() {
            int code = profile & 0x0F;
            return code < VOLTAGES.length ? VOLTAGES[code] : -1;
        }

        /** Nominal capacity for the profile tier, or -1 when unknown. */
        public int nominalCapacityMAh() {
            if (nominalVoltage() < 0) {
                return -1;
            }
            // The 48 V variant of capacity slot 5 uses 24.5 Ah, not 26 Ah.
            return profile == 0x52 ? 24500 : CAPACITIES[profile >> 4];
        }

        /** DIS configured voltage, or -1 when unread or unknown. */
        public int displayVoltage() {
            if (displayVoltageConfig < 0) {
                return -1;
            }
            int index = (displayVoltageConfig & 0x0F) - 1;
            return index >= 0 && index < VOLTAGES.length ? VOLTAGES[index] : -1;
        }

        public boolean voltageMismatch() {
            int nominal = nominalVoltage();
            int display = displayVoltage();
            return nominal >= 0 && display >= 0 && nominal != display;
        }
    }
}
