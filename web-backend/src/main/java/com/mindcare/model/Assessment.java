package com.mindcare.model;

import java.sql.Timestamp;

public class Assessment {
    private int id;
    private int userId;
    private int gad7Score;
    private int phq9Score;
    private String severityLevel;
    private Timestamp createdAt;

    public Assessment() {}

    public Assessment(int id, int userId, int gad7Score, int phq9Score, String severityLevel, Timestamp createdAt) {
        this.id = id;
        this.userId = userId;
        this.gad7Score = gad7Score;
        this.phq9Score = phq9Score;
        this.severityLevel = severityLevel;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getGad7Score() { return gad7Score; }
    public void setGad7Score(int gad7Score) { this.gad7Score = gad7Score; }

    public int getPhq9Score() { return phq9Score; }
    public void setPhq9Score(int phq9Score) { this.phq9Score = phq9Score; }

    public String getSeverityLevel() { return severityLevel; }
    public void setSeverityLevel(String severityLevel) { this.severityLevel = severityLevel; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
