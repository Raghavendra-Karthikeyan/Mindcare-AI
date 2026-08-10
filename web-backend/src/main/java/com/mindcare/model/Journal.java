package com.mindcare.model;

import java.sql.Timestamp;

public class Journal {
    private int id;
    private int userId;
    private String content;
    private String sentiment;
    private String dominantEmotion;
    private Timestamp createdAt;

    public Journal() {}

    public Journal(int id, int userId, String content, String sentiment, String dominantEmotion, Timestamp createdAt) {
        this.id = id;
        this.userId = userId;
        this.content = content;
        this.sentiment = sentiment;
        this.dominantEmotion = dominantEmotion;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getSentiment() { return sentiment; }
    public void setSentiment(String sentiment) { this.sentiment = sentiment; }

    public String getDominantEmotion() { return dominantEmotion; }
    public void setDominantEmotion(String dominantEmotion) { this.dominantEmotion = dominantEmotion; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
