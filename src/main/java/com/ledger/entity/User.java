package com.ledger.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "users") // "user" is a reserved keyword in PostgreSQL, so always name the table "users"
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String name;

    @Column(nullable = false, unique = true, length = 150)
    private String email;

    @Column(nullable = true)
    private String password;
    
    @Column(name = "auth_provider", nullable = false)
    private String authProvider = "LOCAL";

    @Column(name = "google_id", unique = true)
    private String googleId;

    // 1. Mandatory No-Arg Constructor (Hibernate uses reflection to instantiate objects)
    public User() {
    }

    // 2. Parameterized Constructor for creating new users easily
    public User(String name, String email, String password) {
        this.name = name;
        this.email = email;
        this.password = password;
    }
    public User(String name, String email, String googleId, String authProvider) {
        this.name = name;
        this.email = email;
        this.googleId = googleId;
        this.authProvider = authProvider;
    }

    public String getGoogleId() {
		return googleId;
	}

	public void setGoogleId(String googleId) {
		this.googleId = googleId;
	}

	public String getAuthProvider() {
		return authProvider;
	}

	public void setAuthProvider(String authProvider) {
		this.authProvider = authProvider;
	}

	// 3. Getters and Setters (Generate in Eclipse: Right-click > Source > Generate Getters and Setters)
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}