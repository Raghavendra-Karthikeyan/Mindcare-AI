package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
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
import java.time.Duration;

@WebServlet("/recommendations")
public class RecommendationServlet extends HttpServlet {
    private static final String FLASK_RECOMMEND_URL = "http://localhost:5000/recommend";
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

        String emotion = request.getParameter("emotion");
        if (emotion == null || emotion.trim().isEmpty()) {
            emotion = "Calm"; // Default to Calm
        }

        JsonObject recommendationData = new JsonObject();
        try {
            JsonObject requestJson = new JsonObject();
            requestJson.addProperty("emotion", emotion);

            HttpRequest requestToFlask = HttpRequest.newBuilder()
                    .uri(URI.create(FLASK_RECOMMEND_URL))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(requestJson)))
                    .build();

            HttpResponse<String> flaskResponse = httpClient.send(requestToFlask, HttpResponse.BodyHandlers.ofString());
            if (flaskResponse.statusCode() == 200) {
                recommendationData = gson.fromJson(flaskResponse.body(), JsonObject.class);
            }
        } catch (Exception e) {
            System.err.println("Failed to fetch recommendations: " + e.getMessage());
            // local fallback response
            recommendationData.addProperty("title", "Relaxation & Reset");
            recommendationData.addProperty("resource", "Mindfulness Resource Pack");
        }

        request.setAttribute("emotion", emotion);
        request.setAttribute("recTitle", recommendationData.has("title") ? recommendationData.get("title").getAsString() : "General Support");
        request.setAttribute("recResource", recommendationData.has("resource") ? recommendationData.get("resource").getAsString() : "Calm Resources");
        
        // Convert JSON array of activities to Java array/list for rendering
        if (recommendationData.has("activities")) {
            request.setAttribute("activities", gson.fromJson(recommendationData.get("activities"), String[].class));
        } else {
            String[] defaultActivities = {
                "Take a deep, slow breath.",
                "Take a short walk in nature.",
                "Listen to soft, relaxing music."
            };
            request.setAttribute("activities", defaultActivities);
        }

        request.getRequestDispatcher("/recommendations.jsp").forward(request, response);
    }
}
