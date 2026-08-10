package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
import com.mindcare.model.User;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Duration;

@WebServlet("/chat")
public class ChatbotServlet extends HttpServlet {
    private static final String FLASK_CHAT_URL = "http://localhost:5000/chat";
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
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

        // Load recent chat history for sidebar display
        List<String[]> chatHistory = loadChatHistory(user.getId());
        request.setAttribute("chatHistory", chatHistory);

        // ── SIH Flow: Read routing context from URL params ─────────────────────
        // mode=wellness   → journal was Positive/Neutral, show wellness greeting
        // mode=poststress → user completed assessment, show support + risk message
        // (no mode)       → user opened chatbot directly, normal greeting
        // ────────────────────────────────────────────────────────────────────────
        String mode     = request.getParameter("mode");
        String emotion  = request.getParameter("emotion");
        String severity = request.getParameter("severity");
        String gad      = request.getParameter("gad");
        String phq      = request.getParameter("phq");

        if (mode     != null) request.setAttribute("chatMode",     mode);
        if (emotion  != null) request.setAttribute("chatEmotion",  emotion);
        if (severity != null) request.setAttribute("chatSeverity", severity);
        if (gad      != null) request.setAttribute("chatGad",      gad);
        if (phq      != null) request.setAttribute("chatPhq",      phq);

        request.getRequestDispatcher("/chatbot.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        User user = (User) session.getAttribute("user");

        // Parse user message
        String message = request.getParameter("message");
        if (message == null || message.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // Get past chat history to maintain conversation state
        JsonArray history = fetchChatHistory(user.getId());

        String aiResponse = "I'm sorry, I'm having trouble connecting to my service right now. Please try again in a moment.";

        try {
            JsonObject requestJson = new JsonObject();
            requestJson.addProperty("message", message);
            requestJson.add("history", history);

            HttpRequest requestToFlask = HttpRequest.newBuilder()
                    .uri(URI.create(FLASK_CHAT_URL))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(requestJson)))
                    .build();

            HttpResponse<String> flaskResponse = httpClient.send(requestToFlask, HttpResponse.BodyHandlers.ofString());
            if (flaskResponse.statusCode() == 200) {
                JsonObject responseJson = gson.fromJson(flaskResponse.body(), JsonObject.class);
                if (responseJson.has("response")) {
                    aiResponse = responseJson.get("response").getAsString();
                }
            }
        } catch (Exception e) {
            System.err.println("Chat Flask connection failed: " + e.getMessage());
            aiResponse = "I'm here to support you. Let's take a slow breath. (Connection fallback: please ensure the Python AI server is running)";
        }

        // Save conversation log in database
        saveChatLog(user.getId(), message, aiResponse);

        // Return JSON response to the front-end
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        JsonObject reply = new JsonObject();
        reply.addProperty("reply", aiResponse);
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(reply));
        out.flush();
    }

    private JsonArray fetchChatHistory(int userId) {
        JsonArray history = new JsonArray();
        String sql = "SELECT message, response FROM chatbot_chats WHERE user_id = ? ORDER BY created_at ASC LIMIT 10";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    JsonObject userMsg = new JsonObject();
                    userMsg.addProperty("role", "user");
                    userMsg.addProperty("content", rs.getString("message"));
                    history.add(userMsg);

                    JsonObject aiMsg = new JsonObject();
                    aiMsg.addProperty("role", "model");
                    aiMsg.addProperty("content", rs.getString("response"));
                    history.add(aiMsg);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return history;
    }

    private void saveChatLog(int userId, String message, String response) {
        String sql = "INSERT INTO chatbot_chats (user_id, message, response) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, message);
            ps.setString(3, response);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private List<String[]> loadChatHistory(int userId) {
        List<String[]> list = new ArrayList<>();
        String sql = "SELECT message, response, created_at FROM chatbot_chats WHERE user_id = ? ORDER BY created_at DESC LIMIT 30";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new String[]{
                        rs.getString("message"),
                        rs.getString("response"),
                        rs.getString("created_at")
                    });
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
