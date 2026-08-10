package com.mindcare.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // Database configuration
    private static final String URL = "jdbc:mysql://localhost:3306/mindcare_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "Praveenm2007"; // Update with user's MySQL password

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found: " + e.getMessage());
        }
    }

    private static boolean initialized = false;

    public static Connection getConnection() throws SQLException {
        Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
        if (!initialized) {
            initializeDatabase(conn);
            initialized = true;
        }
        return conn;
    }

    private static synchronized void initializeDatabase(Connection conn) {
        try (java.sql.Statement stmt = conn.createStatement()) {
            System.out.println("Checking and initializing MindCare AI Database tables...");
            
            stmt.execute("CREATE TABLE IF NOT EXISTS users (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY," +
                    "username VARCHAR(50) NOT NULL UNIQUE," +
                    "password VARCHAR(255) NOT NULL," +
                    "email VARCHAR(100) NOT NULL UNIQUE," +
                    "role VARCHAR(20) DEFAULT 'student'," +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                    ")");

            stmt.execute("CREATE TABLE IF NOT EXISTS moods (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY," +
                    "user_id INT NOT NULL," +
                    "mood_score INT NOT NULL CHECK (mood_score BETWEEN 1 AND 5)," +
                    "note VARCHAR(255)," +
                    "logged_date DATE NOT NULL," +
                    "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE," +
                    "UNIQUE KEY unique_user_date (user_id, logged_date)" +
                    ")");

            stmt.execute("CREATE TABLE IF NOT EXISTS journals (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY," +
                    "user_id INT NOT NULL," +
                    "content TEXT NOT NULL," +
                    "sentiment VARCHAR(20) DEFAULT 'Neutral'," +
                    "dominant_emotion VARCHAR(50) DEFAULT 'Calm'," +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
                    "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE" +
                    ")");

            stmt.execute("CREATE TABLE IF NOT EXISTS chatbot_chats (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY," +
                    "user_id INT NOT NULL," +
                    "message TEXT NOT NULL," +
                    "response TEXT NOT NULL," +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
                    "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE" +
                    ")");

            stmt.execute("CREATE TABLE IF NOT EXISTS assessments (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY," +
                    "user_id INT NOT NULL," +
                    "gad7_score INT NOT NULL," +
                    "phq9_score INT NOT NULL," +
                    "severity_level VARCHAR(50) NOT NULL," +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
                    "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE" +
                    ")");

            stmt.execute("CREATE TABLE IF NOT EXISTS counselors (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY," +
                    "name VARCHAR(100) NOT NULL," +
                    "specialization VARCHAR(150) NOT NULL," +
                    "email VARCHAR(100) NOT NULL," +
                    "phone VARCHAR(20) NOT NULL," +
                    "availability VARCHAR(100) NOT NULL" +
                    ")");

            stmt.execute("INSERT INTO users (username, password, email, role) VALUES " +
                    "('student', 'student123', 'student@mindcare.edu', 'student')," +
                    "('admin', 'admin123', 'admin@mindcare.edu', 'admin') " +
                    "ON DUPLICATE KEY UPDATE id=id");
            
            // Check if counselors table is empty before inserting
            boolean counselorsEmpty = true;
            try (java.sql.ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM counselors")) {
                if (rs.next() && rs.getInt(1) > 0) {
                    counselorsEmpty = false;
                }
            }
            if (counselorsEmpty) {
                stmt.execute("INSERT INTO counselors (name, specialization, email, phone, availability) VALUES " +
                        "('Dr. Anjali Sharma', 'Clinical Psychologist - Anxiety & Stress Management', 'anjali.sharma@mindcare.edu', '+91 98765 43210', 'Mon - Fri, 9:00 AM - 1:00 PM')," +
                        "('Dr. Rajesh Patel', 'Cognitive Behavioral Therapist - Depression & Grief', 'rajesh.patel@mindcare.edu', '+91 87654 32109', 'Tue - Sat, 2:00 PM - 6:00 PM')," +
                        "('Ms. Priya Nair', 'Student Counselor - Academic & Relationship Stress', 'priya.nair@mindcare.edu', '+91 76543 21098', 'Mon - Thu, 10:00 AM - 4:00 PM')");
            }
            
            System.out.println("Database tables checked and initialized successfully!");
        } catch (SQLException e) {
            System.err.println("Failed to auto-initialize database tables: " + e.getMessage());
        }
    }
}
