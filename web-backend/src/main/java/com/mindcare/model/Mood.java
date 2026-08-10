package com.mindcare.model;

import java.sql.Date;

public class Mood {
    private int id;
    private int userId;
    private int moodScore;
    private String note;
    private Date loggedDate;

    public Mood() {}

    public Mood(int id, int userId, int moodScore, String note, Date loggedDate) {
        this.id = id;
        this.userId = userId;
        this.moodScore = moodScore;
        this.note = note;
        this.loggedDate = loggedDate;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getMoodScore() { return moodScore; }
    public void setMoodScore(int moodScore) { this.moodScore = moodScore; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }

    public Date getLoggedDate() { return loggedDate; }
    public void setLoggedDate(Date loggedDate) { this.loggedDate = loggedDate; }
}
