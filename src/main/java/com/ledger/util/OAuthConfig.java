package com.ledger.util;

import java.io.InputStream;
import java.util.Properties;

public class OAuthConfig {
    private static final String CLIENT_ID;

    static {
        Properties props = new Properties();
        try (InputStream in = OAuthConfig.class.getClassLoader().getResourceAsStream("oauth.properties")) {
            if (in == null) {
                throw new RuntimeException("oauth.properties not found in src/main/resources");
            }
            props.load(in);
            CLIENT_ID = props.getProperty("google.client.id", "").trim();
        } catch (Exception e) {
            throw new RuntimeException("Failed to load Google OAuth configuration", e);
        }
    }

    public static String getGoogleClientId() {
        return CLIENT_ID;
    }
}