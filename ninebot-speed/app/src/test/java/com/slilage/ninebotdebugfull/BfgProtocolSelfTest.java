package com.slilage.ninebotdebugfull;

import java.util.Arrays;

/**
 * BFG read-only metering vectors, mirroring the simulated replies in
 * Boos4721/NinebotDebug-iOS 2.9.4 BFGReadTests. No real vehicle involved.
 */
public final class BfgProtocolSelfTest {
    private static int assertions;

    public static void main(String[] args) throws Exception {
        // Exact read requests: 5A A5 01 3E <module> 01 <register> <length>
        require(hex(BfgProtocol.Register.PROFILE.request()).equals("5aa5013e10010001"),
                "profile request");
        require(hex(BfgProtocol.Register.CHARGE.request()).equals("5aa5013e10010201"),
                "charge request");
        require(hex(BfgProtocol.Register.CAPACITY.request()).equals("5aa5013e10011c02"),
                "capacity request");
        require(hex(BfgProtocol.Register.DISPLAY_VOLTAGE.request())
                .equals("5aa5013e01019202"), "display voltage request");

        // Simulated replies from upstream: profile 0x52, charge 86,
        // reported 24500 mAh, DIS voltage word 0xAB03.
        int profile = BfgProtocol.Register.PROFILE.valueFrom(
                unhex("5aa501103e040052"));
        int charge = BfgProtocol.Register.CHARGE.valueFrom(
                unhex("5aa501103e040256"));
        int capacity = BfgProtocol.Register.CAPACITY.valueFrom(
                unhex("5aa502103e041cb45f"));
        int display = BfgProtocol.Register.DISPLAY_VOLTAGE.valueFrom(
                unhex("5aa502013e049203ab"));
        require(profile == 0x52 && charge == 86 && capacity == 24500
                && display == 0xAB03, "simulated replies parse");

        BfgProtocol.Snapshot sample =
                new BfgProtocol.Snapshot(profile, charge, capacity, display);
        require(sample.chargePercent() == 86, "charge percent");
        require(sample.nominalVoltage() == 48, "0x52 nominal voltage 48");
        require(sample.nominalCapacityMAh() == 24500, "0x52 nominal capacity 24500");
        require(sample.displayVoltage() == 48, "DIS word low nibble 3 -> 48");
        require(!sample.voltageMismatch(), "voltages agree");

        BfgProtocol.Snapshot other = new BfgProtocol.Snapshot(0x51, 0, 26000, 1);
        require(other.nominalVoltage() == 60, "0x51 nominal voltage 60");
        require(other.nominalCapacityMAh() == 26000, "slot 5 usual capacity 26000");
        require(other.displayVoltage() == 72, "DIS code 1 -> 72");
        require(other.voltageMismatch(), "voltage mismatch detected");
        require(other.chargePercent() == 0, "zero charge valid");

        BfgProtocol.Snapshot unknown = new BfgProtocol.Snapshot(0xFF, 255, 0, 0);
        require(unknown.chargePercent() == -1, "charge >100 unknown");
        require(unknown.nominalVoltage() == -1, "unknown voltage code");
        require(unknown.nominalCapacityMAh() == -1, "unknown nominal capacity");
        require(unknown.displayVoltage() == -1, "DIS code 0 unknown");
        require(!unknown.voltageMismatch(), "unknown never mismatches");

        BfgProtocol.Snapshot noDisplay =
                new BfgProtocol.Snapshot(0x52, 86, 24500, -1);
        require(noDisplay.displayVoltage() == -1
                && noDisplay.chargePercent() == 86
                && noDisplay.reportedCapacityMAh == 24500,
                "missing DIS reply preserves BFG sample");

        // Capacity tier table (48 V code), slot 5 is the 24.5 Ah exception.
        int[] capacities = {20000, 10500, 18000, 36000, 10500, 24500, 14000,
                38000, 13000, 22000, 39000, 45000, 46000, 55000, 52000, 18000};
        for (int slot = 0; slot < capacities.length; slot++) {
            BfgProtocol.Snapshot tier =
                    new BfgProtocol.Snapshot((slot << 4) | 2, 50, 0, -1);
            require(tier.nominalCapacityMAh() == capacities[slot],
                    "capacity slot " + slot);
        }
        require(new BfgProtocol.Snapshot(0x50, 50, 0, -1).nominalVoltage() == 72,
                "voltage code 0 -> 72");
        require(new BfgProtocol.Snapshot(0x53, 50, 0, -1).nominalVoltage() == -1,
                "voltage code 3 unknown");

        // Reply validation: header, module, register, lengths.
        byte[] reply = unhex("5aa502103e041cb45f");
        require(BfgProtocol.Register.CAPACITY.isReply(reply), "capacity reply valid");
        require(!BfgProtocol.Register.DISPLAY_VOLTAGE.isReply(reply),
                "capacity reply is not display reply");
        require(!BfgProtocol.Register.CAPACITY.isReply(
                Arrays.copyOf(reply, reply.length - 1)), "truncated reply rejected");
        require(!BfgProtocol.Register.PROFILE.isReply(new byte[0]),
                "empty reply rejected");
        require(!BfgProtocol.Register.CAPACITY.isReply(null), "null rejected");
        for (int i = 0; i < 7; i++) {
            byte[] bad = reply.clone();
            bad[i] ^= 1;
            require(!BfgProtocol.Register.CAPACITY.isReply(bad),
                    "header byte " + i + " validated");
        }
        // Some meters return a full word for single-byte reads.
        require(BfgProtocol.Register.PROFILE.valueFrom(
                unhex("5aa502103e04005299")) == 0x52, "word reply for profile");
        require(BfgProtocol.Register.CHARGE.valueFrom(
                unhex("5aa502103e04025600")) == 86, "word reply for charge");
        // Oversized frames are not BFG replies.
        require(!BfgProtocol.Register.CAPACITY.isReply(
                unhex("5aa503103e041cb45f00")), "oversized reply rejected");

        // Replies survive the actual Encryption2 framing used on the wire.
        NinebotEncryption2 codec = new NinebotEncryption2("NINEBOT_TEST");
        codec.establish(unhex("00112233445566778899aabbccddeeff"),
                unhex("ffeeddccbbaa99887766554433221100"));
        byte[] wire = codec.encryptFrame(2, reply);
        NinebotEncryption2.DecryptedFrame decoded = codec.decryptFrame(wire);
        require(decoded.valid && Arrays.equals(decoded.plain, reply)
                && BfgProtocol.Register.CAPACITY.valueFrom(decoded.plain) == 24500,
                "Encryption2 round trip");

        System.out.println("BfgProtocolSelfTest PASS (" + assertions + " assertions)");
    }

    private static String hex(byte[] value) {
        StringBuilder out = new StringBuilder();
        for (byte b : value) {
            out.append(String.format("%02x", b & 255));
        }
        return out.toString();
    }

    private static byte[] unhex(String value) {
        byte[] out = new byte[value.length() / 2];
        for (int i = 0; i < out.length; i++) {
            out[i] = (byte) Integer.parseInt(value.substring(i * 2, i * 2 + 2), 16);
        }
        return out;
    }

    private static void require(boolean valid, String message) {
        if (!valid) {
            throw new AssertionError(message);
        }
        assertions++;
    }
}
