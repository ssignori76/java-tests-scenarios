package com.demo;

import com.sun.management.OperatingSystemMXBean;
import java.lang.management.ManagementFactory;
import java.util.ArrayList;
import java.util.List;

public class StressMemory {
    private static final int CHUNK_MB = 64;

    public static void main(String[] args) {
        int targetPercent = 80;
        if (args.length > 0) {
            try {
                int p = Integer.parseInt(args[0]);
                if (p < 1) p = 1;
                if (p > 95) {
                    System.out.println("Warning: capped at 95% to avoid system instability");
                    p = 95;
                }
                targetPercent = p;
            } catch (NumberFormatException e) {
                System.err.println("Invalid percentage: " + args[0] + " — using " + targetPercent);
            }
        }

        OperatingSystemMXBean osBean =
            (OperatingSystemMXBean) ManagementFactory.getOperatingSystemMXBean();
        long totalPhysicalBytes = osBean.getTotalPhysicalMemorySize();
        long targetBytes = (long) (totalPhysicalBytes * targetPercent / 100.0);
        long totalMB = totalPhysicalBytes / (1024 * 1024);
        long targetMB = targetBytes / (1024 * 1024);

        System.out.printf("System RAM : %d MB%n", totalMB);
        System.out.printf("Target     : %d%% = %d MB%n", targetPercent, targetMB);
        System.out.printf("Chunk size : %d MB%n", CHUNK_MB);
        System.out.println("Allocating... CTRL+C to release");

        List<byte[]> held = new ArrayList<>();
        long allocatedBytes = 0;

        while (allocatedBytes < targetBytes) {
            long remaining = targetBytes - allocatedBytes;
            int chunkSize = (int) Math.min((long) CHUNK_MB * 1024 * 1024, remaining);
            try {
                byte[] chunk = new byte[chunkSize];
                // touch every page to force physical allocation (no lazy mapping)
                for (int i = 0; i < chunk.length; i += 4096) {
                    chunk[i] = 1;
                }
                held.add(chunk);
                allocatedBytes += chunkSize;
                long allocMB = allocatedBytes / (1024 * 1024);
                int pct = targetMB > 0 ? (int) (allocMB * 100 / targetMB) : 100;
                System.out.printf("Allocated %d MB / %d MB (%d%%)%n", allocMB, targetMB, pct);
            } catch (OutOfMemoryError e) {
                System.err.println("OutOfMemoryError — increase -Xmx or reduce the percentage");
                break;
            }
        }

        System.out.println("Target reached. Holding memory — CTRL+C to release");
        try {
            Thread.currentThread().join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        // hold reference to prevent GC
        System.out.println("Released " + held.size() + " chunk(s)");
    }
}
