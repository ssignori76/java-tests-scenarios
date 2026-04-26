package com.demo;

import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.util.concurrent.Executors;

public class App {
    private static final int THREAD_POOL_SIZE = 10;

    public static void main(String[] args) throws IOException {
        int port = 8888;
        if (args.length > 0) {
            try {
                port = Integer.parseInt(args[0]);
            } catch (NumberFormatException e) {
                System.err.println("Invalid port: " + args[0] + " — using 8888");
            }
        }

        FeatureFlags flags = new FeatureFlags();
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.createContext("/api/", new MockApiHandler(flags));
        server.createContext("/admin/", new AdminHandler(flags));
        server.setExecutor(Executors.newFixedThreadPool(THREAD_POOL_SIZE));
        server.start();

        Runtime.getRuntime().addShutdownHook(new Thread(() -> {
            System.out.println("Shutting down...");
            server.stop(1);
        }));

        System.out.println("Mock API Server started on port " + port);
        System.out.println("  GET    http://localhost:" + port + "/api/resource");
        System.out.println("  POST   http://localhost:" + port + "/api/resource");
        System.out.println("  PUT    http://localhost:" + port + "/api/resource/1");
        System.out.println("  DELETE http://localhost:" + port + "/api/resource/1");
        System.out.println("Admin:");
        System.out.println("  GET  http://localhost:" + port + "/admin/flags");
        System.out.println("  POST http://localhost:" + port + "/admin/flags/enable?method=GET");
        System.out.println("  POST http://localhost:" + port + "/admin/flags/disable?method=GET");
    }
}
