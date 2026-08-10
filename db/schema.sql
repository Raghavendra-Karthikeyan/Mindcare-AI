-- MindCare AI: Database Schema

CREATE DATABASE IF NOT EXISTS mindcare_db;
USE mindcare_db;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(20) DEFAULT 'student', -- 'student' or 'admin'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Moods Table
CREATE TABLE IF NOT EXISTS moods (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    mood_score INT NOT NULL CHECK (mood_score BETWEEN 1 AND 5), -- 1: Awful, 2: Bad, 3: Okay, 4: Good, 5: Excellent
    note VARCHAR(255),
    logged_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_date (user_id, logged_date)
);

-- 3. Journals Table
CREATE TABLE IF NOT EXISTS journals (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    sentiment VARCHAR(20) DEFAULT 'Neutral', -- 'Positive', 'Neutral', 'Negative'
    dominant_emotion VARCHAR(50) DEFAULT 'Calm',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Chat Logs Table
CREATE TABLE IF NOT EXISTS chatbot_chats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    response TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 5. Assessments Table
CREATE TABLE IF NOT EXISTS assessments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    gad7_score INT NOT NULL,
    phq9_score INT NOT NULL,
    severity_level VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 6. Counselors Table
CREATE TABLE IF NOT EXISTS counselors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    specialization VARCHAR(150) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    availability VARCHAR(100) NOT NULL
);

-- Insert a default admin and default student user
INSERT INTO users (username, password, email, role) VALUES 
('student', 'student123', 'student@mindcare.edu', 'student'),
('admin', 'admin123', 'admin@mindcare.edu', 'admin')
ON DUPLICATE KEY UPDATE id=id;

-- Insert initial dummy counselors
INSERT INTO counselors (name, specialization, email, phone, availability) VALUES
('Dr. Anjali Sharma', 'Clinical Psychologist - Anxiety & Stress Management', 'anjali.sharma@mindcare.edu', '+91 98765 43210', 'Mon - Fri, 9:00 AM - 1:00 PM'),
('Dr. Rajesh Patel', 'Cognitive Behavioral Therapist - Depression & Grief', 'rajesh.patel@mindcare.edu', '+91 87654 32109', 'Tue - Sat, 2:00 PM - 6:00 PM'),
('Ms. Priya Nair', 'Student Counselor - Academic & Relationship Stress', 'priya.nair@mindcare.edu', '+91 76543 21098', 'Mon - Thu, 10:00 AM - 4:00 PM')
ON DUPLICATE KEY UPDATE id=id;

