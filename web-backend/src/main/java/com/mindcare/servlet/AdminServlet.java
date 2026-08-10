package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
import com.mindcare.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"admin".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Forbidden. Admin access required.");
            return;
        }

        // Gather metrics for the admin dashboard
        int totalUsers = 0;
        double avgMood = 0.0;
        List<User> userList = new ArrayList<>();
        Map<String, Integer> emotionCounts = new HashMap<>();

        try (Connection conn = DBConnection.getConnection()) {
            // 1. Total users
            String uSql = "SELECT COUNT(*) FROM users WHERE role = 'student'";
            try (PreparedStatement ps = conn.prepareStatement(uSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    totalUsers = rs.getInt(1);
                }
            }

            // 2. Average Mood Score
            String mSql = "SELECT AVG(mood_score) FROM moods";
            try (PreparedStatement ps = conn.prepareStatement(mSql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    avgMood = rs.getDouble(1);
                }
            }

            // 3. User list
            String listSql = "SELECT id, username, email, role, created_at FROM users ORDER BY created_at DESC";
            try (PreparedStatement ps = conn.prepareStatement(listSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    userList.add(new User(
                        rs.getInt("id"),
                        rs.getString("username"),
                        rs.getString("email"),
                        rs.getString("role"),
                        rs.getTimestamp("created_at")
                    ));
                }
            }

            // 4. Sentiment/Emotion Counts
            String eSql = "SELECT dominant_emotion, COUNT(*) FROM journals GROUP BY dominant_emotion";
            try (PreparedStatement ps = conn.prepareStatement(eSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    emotionCounts.put(rs.getString(1), rs.getInt(2));
                }
            }

            // 5. Psychological Assessment Severity Counts (Anonymous)
            Map<String, Integer> severityCounts = new HashMap<>();
            String sSql = "SELECT severity_level, COUNT(*) FROM assessments GROUP BY severity_level";
            try (PreparedStatement ps = conn.prepareStatement(sSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    severityCounts.put(rs.getString(1), rs.getInt(2));
                }
            }
            request.setAttribute("severityCounts", severityCounts);

        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("totalUsers", totalUsers);
        request.setAttribute("avgMood", avgMood);
        request.setAttribute("userList", userList);
        request.setAttribute("emotionCounts", emotionCounts);

        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }
}
