package com.demo;

public class StressCPU {
    public static void main(String[] args) {
        int threads = Runtime.getRuntime().availableProcessors();
        if (args.length > 0) {
            try {
                int t = Integer.parseInt(args[0]);
                if (t > 0) threads = t;
            } catch (NumberFormatException e) {
                System.err.println("Invalid thread count: " + args[0] + " — using " + threads);
            }
        }

        System.out.println("CPU stress active on " + threads + " thread(s) — CTRL+C to stop");

        for (int i = 0; i < threads; i++) {
            Thread t = new Thread(() -> {
                double x = 0;
                while (!Thread.currentThread().isInterrupted()) {
                    x = Math.sqrt(Math.random()) + Math.sin(x) * Math.cos(x);
                }
            });
            t.setDaemon(true);
            t.start();
        }

        try {
            Thread.currentThread().join();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
