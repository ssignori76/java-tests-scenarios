package com.demo;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;

public class MockApiHandler implements HttpHandler {
    private final FeatureFlags flags;

    public MockApiHandler(FeatureFlags flags) {
        this.flags = flags;
    }

    @Override
    public void handle(HttpExchange exchange) throws IOException {
        String method = exchange.getRequestMethod().toUpperCase();
        String path = exchange.getRequestURI().getPath();

        if (!flags.isValid(method)) {
            send(exchange, 405, "{\"status\":\"error\",\"message\":\"Method not allowed\"}");
            return;
        }

        boolean fail = flags.isEnabled(method);
        int status = fail ? 500 : 200;
        String escapedPath = jsonEscape(path);
        String body = fail
            ? String.format("{\"status\":\"error\",\"method\":\"%s\",\"path\":\"%s\",\"message\":\"Simulated failure (feature flag enabled)\"}", method, escapedPath)
            : String.format("{\"status\":\"ok\",\"method\":\"%s\",\"path\":\"%s\"}", method, escapedPath);

        send(exchange, status, body);
    }

    private void send(HttpExchange exchange, int status, String body) throws IOException {
        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().add("Content-Type", "application/json");
        try {
            exchange.sendResponseHeaders(status, bytes.length);
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(bytes);
            }
        } finally {
            exchange.close();
        }
    }

    private static String jsonEscape(String s) {
        return s.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t");
    }
}
