package com.yeh.mzmix2024;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * 可手动维护的车型表。
 *
 * 匹配规则：BLE 广播名/车辆 SN 的前四位。
 * 同一代号可能对应多个车型，例如 2PDA。
 */
public final class VehicleModelCatalog {
    private static final Map<String, List<ModelEntry>> MODELS = new LinkedHashMap<>();

    static {
        // ===== 手动维护区：修改四位代号或车型名称只需要改这里 =====
        add("0WDA", "MzMIX 2024");
        // ===== 手动维护区结束 =====
    }

    private VehicleModelCatalog() {
    }

    private static void add(String code, String name) {
        String normalized = code.toUpperCase(Locale.US);
        MODELS.computeIfAbsent(normalized, ignored -> new ArrayList<>())
                .add(new ModelEntry(normalized, name));
    }

    public static Match find(String advertisedSerial) {
        String serial = normalize(advertisedSerial);
        if (serial.length() < 4) {
            return null;
        }
        List<ModelEntry> entries = MODELS.get(serial.substring(0, 4));
        if (entries == null || entries.isEmpty()) {
            return null;
        }

        Set<String> names = new LinkedHashSet<>();
        for (ModelEntry entry : entries) {
            names.add(entry.name);
        }
        return new Match(
                entries.get(0).code,
                String.join(" / ", names)
        );
    }

    public static String displayName(String advertisedSerial) {
        Match match = find(advertisedSerial);
        return match == null ? null : match.displayName;
    }

    public static String scanLabel(String advertisedSerial) {
        Match match = find(advertisedSerial);
        if (match == null) {
            return null;
        }
        return match.displayName + " (" + match.code + ")";
    }

    public static boolean isKnownSerial(String advertisedSerial) {
        String serial = normalize(advertisedSerial);
        if (!serial.matches("^[A-Z0-9]{14,15}$")) {
            return false;
        }
        return MODELS.containsKey(serial.substring(0, 4));
    }

    private static String normalize(String value) {
        return value == null ? "" : value.trim().toUpperCase(Locale.US);
    }

    private static final class ModelEntry {
        final String code;
        final String name;

        ModelEntry(String code, String name) {
            this.code = code;
            this.name = name;
        }
    }

    public static final class Match {
        public final String code;
        public final String displayName;

        Match(String code, String displayName) {
            this.code = code;
            this.displayName = displayName;
        }
    }
}
