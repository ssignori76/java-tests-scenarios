package com.demo;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import java.io.IOException;
import java.io.OutputStream;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.Map;

public class AdminHandler implements HttpHandler {
    private final FeatureFlags flags;

    public AdminHandler(FeatureFlags flags) {
        this.flags = flags;
    }

    @Override
    public void handle(HttpExchange exchange) throws IOException {
        String method = exchange.getRequestMethod().toUpperCase();
        String path = exchange.getRequestURI().getPath();
        String query = exchange.getRequestURI().getQuery();

        if (method.equals("GET") && path.equals("/admin/flags")) {
            handleGetFlags(exchange);
        } else if (method.equals("POST") && path.equals("/admin/flags/enable")) {
            handleToggle(exchange, query, true);
        } else if (method.equals("POST") && path.equals("/admin/flags/disable")) {
            handleToggle(exchange, query, false);
        } else {
            send(exchange, 404, "{\"status\":\"error\",\"message\":\"Not found\"}");
        }
    }

    private void handleGetFlags(HttpExchange exchange) throws IOException {
        Map<String, Boolean> all = flags.getAll();
        StringBuilder sb = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<String, Boolean> e : all.entrySet()) {
            if (!first) sb.append(",");
            sb.append("\"").append(e.getKey()).append("\":").append(e.getValue());
            first = false;
        }
        sb.append("}");
        send(exchange, 200, sb.toString());
    }

    private void handleToggle(HttpExchange exchange, String query, boolean enable) throws IOException {
        String methodParam = parseParam(query, "method");
        if (methodParam == null || !flags.isValid(methodParam.toUpperCase())) {
            send(exchange, 400,
                "{\"status\":\"error\",\"message\":\"Invalid or missing 'method'. Use GET, POST, PUT or DELETE\"}");
            return;
        }
        String m = methodParam.toUpperCase();
        if (enable) flags.enable(m); else flags.disable(m);
        send(exchange, 200,
            String.format("{\"status\":\"ok\",\"method\":\"%s\",\"fail500\":%b}", m, enable));
    }

    private String parseParam(String query, String key) {
        if (query == null) return null;
        for (String part : query.split("&")) {
            String[] kv = part.split("=", 2);
            if (kv.length == 2 && kv[0].equals(key)) {
                return URLDecoder.decode(kv[1], StandardCharsets.UTF_8);
            }
        }
        return null;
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
}
