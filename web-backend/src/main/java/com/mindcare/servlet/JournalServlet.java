package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
import com.mindcare.model.User;
import com.mindcare.model.Journal;
import com.google.gson.Gson;
import com.google.gson.JsonObject;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/journal")
public class JournalServlet extends HttpServlet {
    private static final String FLASK_API_URL = "http://localhost:5000/analyze_journal";
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth");
            return;
        }
        User user = (User) session.getAttribute("user");

        List<Journal> journals = getUserJournals(user.getId());
        request.setAttribute("journals", journals);
        request.getRequestDispatcher("/journals.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth");
            return;
        }
        User user = (User) session.getAttribute("user");

        String content = request.getParameter("content");
        if (content == null || content.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/journal?error=Empty journal content");
            return;
        }

        // 1. Analyze with Python AI Backend
        String sentiment = "Neutral";
        String dominantEmotion = "Calm";

        try {
            JsonObject requestJson = new JsonObject();
            requestJson.addProperty("content", content);

            HttpRequest requestToFlask = HttpRequest.newBuilder()
                    .uri(URI.create(FLASK_API_URL))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(requestJson)))
                    .build();

            HttpResponse<String> flaskResponse = httpClient.send(requestToFlask, HttpResponse.BodyHandlers.ofString());
            if (flaskResponse.statusCode() == 200) {
                JsonObject responseJson = gson.fromJson(flaskResponse.body(), JsonObject.class);
                if (responseJson.has("sentiment")) {
                    sentiment = responseJson.get("sentiment").getAsString();
                }
                if (responseJson.has("dominant_emotion")) {
                    dominantEmotion = responseJson.get("dominant_emotion").getAsString();
                }
            }
        } catch (Exception e) {
            System.err.println("Failed to reach Python AI backend: " + e.getMessage() + ". Using local fallback.");
            String contentLower = content.toLowerCase();
            if (contentLower.contains("sad") || contentLower.contains("lonely") || contentLower.contains("depressed") || contentLower.contains("cry") || contentLower.contains("pain")) {
                sentiment = "Negative";
                dominantEmotion = "Sad";
            } else if (contentLower.contains("stress") || contentLower.contains("exam") || contentLower.contains("overwhelmed") || contentLower.contains("tired") || contentLower.contains("pressure")) {
                sentiment = "Negative";
                dominantEmotion = "Stressed";
            } else if (contentLower.contains("anxious") || contentLower.contains("worry") || contentLower.contains("scared") || contentLower.contains("panic") || contentLower.contains("fear")) {
                sentiment = "Negative";
                dominantEmotion = "Anxious";
            } else if (contentLower.contains("angry") || contentLower.contains("mad") || contentLower.contains("hate") || contentLower.contains("annoyed") || contentLower.contains("frustrated")) {
                sentiment = "Negative";
                dominantEmotion = "Angry";
            } else if (contentLower.contains("happy") || contentLower.contains("glad") || contentLower.contains("joy") || contentLower.contains("excited") || contentLower.contains("good") || contentLower.contains("great") || contentLower.contains("wonderful")) {
                sentiment = "Positive";
                dominantEmotion = "Happy";
            }
        }

        // 2. Save in MySQL
        String sql = "INSERT INTO journals (user_id, content, sentiment, dominant_emotion) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, user.getId());
            ps.setString(2, content);
            ps.setString(3, sentiment);
            ps.setString(4, dominantEmotion);
            ps.executeUpdate();

            // ── SIH Prototype Strict Routing ──────────────────────────────────────
            // POSITIVE / NEUTRAL → Empathetic Bot (wellness mode - bot greets with recommendations)
            // NEGATIVE           → Psychological Assessment (then bot gives support after)
            // ──────────────────────────────────────────────────────────────────────
            if ("Negative".equalsIgnoreCase(sentiment)) {
                // HIGH STRESS → assessment page first
                response.sendRedirect(request.getContextPath()
                        + "/assessment?alert=highstress&emotion=" + dominantEmotion);
            } else {
                // NORMAL STATE → Empathetic Bot opens with personalized wellness message
                response.sendRedirect(request.getContextPath()
                        + "/chat?mode=wellness&emotion=" + dominantEmotion + "&sentiment=" + sentiment);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/journal?error=Database error: " + e.getMessage());
        }
    }

    private List<Journal> getUserJournals(int userId) {
        List<Journal> list = new ArrayList<>();
        String sql = "SELECT * FROM journals WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Journal(
                        rs.getInt("id"),
                        rs.getInt("user_id"),
                        rs.getString("content"),
                        rs.getString("sentiment"),
                        rs.getString("dominant_emotion"),
                        rs.getTimestamp("created_at")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
