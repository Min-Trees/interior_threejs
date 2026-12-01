package com.phuquy.furniture;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

import java.io.File;
import java.nio.file.Files;
import java.util.List;
import java.util.TimeZone;

@SpringBootApplication
@EnableJpaAuditing
@EnableAsync
@EnableCaching
@EnableScheduling
public class FurnitureApplication {

    public static void main(String[] args) {
        // Fix for Windows "Asia/Saigon" timezone incompatibility with PostgreSQL on Linux
        TimeZone.setDefault(TimeZone.getTimeZone("Asia/Ho_Chi_Minh"));
        System.setProperty("user.timezone", "Asia/Ho_Chi_Minh");

        loadDotEnv();
        SpringApplication.run(FurnitureApplication.class, args);
    }

    private static void loadDotEnv() {
        File[] candidates = new File[]{
                new File(".env"),
                new File("../.env")
        };
        boolean loaded = false;
        for (File file : candidates) {
            if (file.exists() && file.isFile()) {
                try {
                    List<String> lines = Files.readAllLines(file.toPath());
                    for (String line : lines) {
                        line = line.trim();
                        if (line.isEmpty() || line.startsWith("#")) continue;
                        int idx = line.indexOf('=');
                        if (idx > 0) {
                            String key = line.substring(0, idx).trim();
                            String value = line.substring(idx + 1).trim();
                            if (value.startsWith("\"") && value.endsWith("\"") && value.length() >= 2) {
                                value = value.substring(1, value.length() - 1);
                            }
                            if (System.getProperty(key) == null && System.getenv(key) == null) {
                                System.setProperty(key, value);
                            }
                        }
                    }
                    loaded = true;
                    break;
                } catch (Exception e) {
                    System.err.println("Could not load .env file: " + e.getMessage());
                }
            }
        }

        // Fallback: Neu chua co file .env tren may moi, tu dong dung Railway Cloud Postgres
        if (!loaded) {
            setFallbackProperty("DATABASE_URL", "postgresql://postgres:WvuYhBooPMynozmoAWoGisDxVOviVUgs@iriguchi.proxy.rlwy.net:50783/railway");
            setFallbackProperty("DATABASE_PUBLIC_URL", "postgresql://postgres:WvuYhBooPMynozmoAWoGisDxVOviVUgs@iriguchi.proxy.rlwy.net:50783/railway");
            setFallbackProperty("RAILWAY_TCP_PROXY_DOMAIN", "iriguchi.proxy.rlwy.net");
            setFallbackProperty("RAILWAY_TCP_PROXY_PORT", "50783");
            setFallbackProperty("PGHOST", "iriguchi.proxy.rlwy.net");
            setFallbackProperty("PGPORT", "50783");
            setFallbackProperty("PGDATABASE", "railway");
            setFallbackProperty("PGUSER", "postgres");
            setFallbackProperty("PGPASSWORD", "WvuYhBooPMynozmoAWoGisDxVOviVUgs");
            setFallbackProperty("JWT_SECRET", "9a6747f3a778795c654d6a2f0e2d81f215f103f728f70cbe1fc44d5d5102bb8b497b790772d19c622a09b191492333260624d6b6706a461d1c371bc2e7f97c7b");
            setFallbackProperty("VNP_TMN_CODE", "2QXUI4J4");
            setFallbackProperty("VNP_HASH_SECRET", "RAOCTPBM2IHMD3ENFRAPGCSYHH3SBNUE");
            setFallbackProperty("VNP_PAY_URL", "https://sandbox.vnpayment.vn/paymentv2/vpcpay.html");
            setFallbackProperty("VNP_RETURN_URL", "http://localhost:5173/payment/vnpay/callback");
        }
    }

    private static void setFallbackProperty(String key, String value) {
        if (System.getProperty(key) == null && System.getenv(key) == null) {
            System.setProperty(key, value);
        }
    }
}
