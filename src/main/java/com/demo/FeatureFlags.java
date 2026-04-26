package com.demo;

import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicBoolean;

public class FeatureFlags {
    private static final List<String> VALID_METHODS = Arrays.asList("GET", "POST", "PUT", "DELETE");
    private final ConcurrentHashMap<String, AtomicBoolean> flags = new ConcurrentHashMap<>();

    public FeatureFlags() {
        for (String method : VALID_METHODS) {
            flags.put(method, new AtomicBoolean(false));
        }
    }

    public boolean isValid(String method) {
        return VALID_METHODS.contains(method);
    }

    public void enable(String method) {
        AtomicBoolean flag = flags.get(method);
        if (flag == null) throw new IllegalArgumentException("Unknown method: " + method);
        flag.set(true);
    }

    public void disable(String method) {
        AtomicBoolean flag = flags.get(method);
        if (flag == null) throw new IllegalArgumentException("Unknown method: " + method);
        flag.set(false);
    }

    public boolean isEnabled(String method) {
        AtomicBoolean flag = flags.get(method);
        return flag != null && flag.get();
    }

    public Map<String, Boolean> getAll() {
        Map<String, Boolean> result = new LinkedHashMap<>();
        for (String method : VALID_METHODS) {
            result.put(method, flags.get(method).get());
        }
        return result;
    }
}
