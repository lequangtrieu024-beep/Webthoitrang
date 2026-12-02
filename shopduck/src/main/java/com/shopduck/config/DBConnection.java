package com.shopduck.config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.sql.DataSource;
import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Quản lý kết nối CSDL tập trung bằng HikariCP Connection Pool.
 * Ưu tiên đọc cấu hình từ biến môi trường (SHOPDUCK_DB_*), sau đó tới file db.properties (không commit vào Git).
 * Mặc định sử dụng user phân quyền tối thiểu (shopduck_app) và mã hóa kết nối TLS (sslMode=REQUIRED).
 */
public class DBConnection {

    private static final Logger LOG = LoggerFactory.getLogger(DBConnection.class);
    private static final Properties DB_PROPS = loadProperties();
    private static volatile HikariDataSource dataSource;

    private static Properties loadProperties() {
        Properties props = new Properties();
        try (InputStream is = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                props.load(is);
            }
        } catch (IOException e) {
            LOG.warn("Không thể đọc db.properties: {}", e.getMessage());
        }
        return props;
    }

    private static String getConfig(String envKey, String propKey, String defaultValue) {
        String envVal = System.getenv(envKey);
        if (envVal != null && !envVal.isBlank()) {
            return envVal.trim();
        }
        String propVal = DB_PROPS.getProperty(propKey);
        if (propVal != null && !propVal.isBlank()) {
            return propVal.trim();
        }
        return defaultValue;
    }

    private static String getPasswordConfig() {
        String envPass = System.getenv("SHOPDUCK_DB_PASSWORD");
        if (envPass != null) {
            return envPass;
        }
        String propPass = DB_PROPS.getProperty("db.password");
        if (propPass != null) {
            return propPass;
        }
        return "";
    }

    private static int getIntConfig(String envKey, String propKey, int defaultValue) {
        String raw = getConfig(envKey, propKey, String.valueOf(defaultValue));
        try {
            return Integer.parseInt(raw);
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private static String buildJdbcUrl() {
        String explicitUrl = getConfig("SHOPDUCK_DB_URL", "db.url", "");
        if (!explicitUrl.isEmpty()) {
            return explicitUrl;
        }
        String host = getConfig("SHOPDUCK_DB_HOST", "db.host", "localhost");
        String port = getConfig("SHOPDUCK_DB_PORT", "db.port", "3306");
        String dbName = getConfig("SHOPDUCK_DB_NAME", "db.name", "shopduck");
        String sslMode = getConfig("SHOPDUCK_DB_SSL_MODE", "db.sslMode", "REQUIRED");
        return "jdbc:mysql://" + host + ":" + port + "/" + dbName
                + "?sslMode=" + sslMode
                + "&serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8";
    }

    public static DataSource getDataSource() {
        HikariDataSource ds = dataSource;
        if (ds == null) {
            synchronized (DBConnection.class) {
                ds = dataSource;
                if (ds == null) {
                    HikariConfig config = new HikariConfig();
                    config.setDriverClassName("com.mysql.cj.jdbc.Driver");
                    config.setJdbcUrl(buildJdbcUrl());
                    config.setUsername(getConfig("SHOPDUCK_DB_USER", "db.username", "shopduck_app"));
                    config.setPassword(getPasswordConfig());

                    config.setPoolName("ShopDuckHikariPool");
                    config.setMaximumPoolSize(getIntConfig("SHOPDUCK_DB_POOL_MAX", "db.pool.maxSize", 10));
                    config.setMinimumIdle(getIntConfig("SHOPDUCK_DB_POOL_MIN_IDLE", "db.pool.minIdle", 2));
                    config.setConnectionTimeout(10_000L);
                    config.setIdleTimeout(300_000L);
                    config.setMaxLifetime(1_800_000L);
                    // Không làm hỏng nạp lớp tĩnh nếu MySQL tạm thời chưa bật khi khởi động ứng dụng
                    config.setInitializationFailTimeout(-1L);

                    config.addDataSourceProperty("cachePrepStmts", "true");
                    config.addDataSourceProperty("prepStmtCacheSize", "250");
                    config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");

                    ds = new HikariDataSource(config);
                    dataSource = ds;
                }
            }
        }
        return ds;
    }

    public static Connection getConnection() throws SQLException {
        return getDataSource().getConnection();
    }

    public static synchronized void shutdown() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
            dataSource = null;
        }
    }

    public static void main(String[] args) {
        try (Connection conn = getConnection()) {
            if (conn != null && !conn.isClosed()) {
                System.out.println("KET NOI DATABASE THANH CONG! (HikariCP Pool)");
            }
        } catch (SQLException e) {
            LOG.error("KET NOI DATABASE THAT BAI!", e);
        } finally {
            shutdown();
        }
    }
}
