package com.support.demo;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/settlements")
public class SettlementController {

    private final Counter requestCounter;
    private final Counter errorCounter;

    @Autowired
    public SettlementController(MeterRegistry registry) {
        this.requestCounter = Counter.builder("settlements_requests_total")
                .description("Total settlement requests")
                .tag("service", "settlements")
                .register(registry);
        this.errorCounter = Counter.builder("settlements_errors_total")
                .description("Total settlement errors")
                .tag("service", "settlements")
                .register(registry);
    }

    @GetMapping("/status")
    public ResponseEntity<Map<String, Object>> getStatus() {
        requestCounter.increment();
        Map<String, Object> response = new HashMap<>();
        response.put("service", "settlements-demo");
        response.put("status", "OPERATIONAL");
        response.put("timestamp", Instant.now().toString());
        response.put("environment", System.getenv().getOrDefault("APP_ENV", "dev"));
        return ResponseEntity.ok(response);
    }

    @GetMapping("/diagnostics")
    public ResponseEntity<Map<String, Object>> getDiagnostics() {
        requestCounter.increment();
        Runtime rt = Runtime.getRuntime();
        long usedMb = (rt.totalMemory() - rt.freeMemory()) / (1024 * 1024);
        long maxMb  = rt.maxMemory() / (1024 * 1024);

        Map<String, Object> jvm = new HashMap<>();
        jvm.put("heapUsedMb", usedMb);
        jvm.put("heapMaxMb", maxMb);
        jvm.put("heapUsedPercent", Math.round((double) usedMb / maxMb * 100));
        jvm.put("threadCount", Thread.activeCount());

        Map<String, Object> response = new HashMap<>();
        response.put("service", "settlements-demo");
        response.put("timestamp", Instant.now().toString());
        response.put("jvm", jvm);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/simulate-error")
    public ResponseEntity<Map<String, Object>> simulateError() {
        errorCounter.increment();
        Map<String, Object> response = new HashMap<>();
        response.put("error", "SIMULATED_PROCESSING_FAILURE");
        response.put("timestamp", Instant.now().toString());
        return ResponseEntity.status(500).body(response);
    }
}