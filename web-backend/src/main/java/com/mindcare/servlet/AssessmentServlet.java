package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
import com.mindcare.model.User;
import com.mindcare.model.Assessment;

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
import java.util.List;

@WebServlet("/assessment")
public class AssessmentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth");
            return;
        }
        User user = (User) session.getAttribute("user");

        // Load previous assessments
        List<Assessment> list = getPreviousAssessments(user.getId());
        request.setAttribute("previousAssessments", list);

        // Pass alert flag from journal routing (SIH strict flow)
        String alert   = request.getParameter("alert");
        String emotion = request.getParameter("emotion");
        if (alert != null) request.setAttribute("alert", alert);
        if (emotion != null) request.setAttribute("detectedEmotion", emotion);

        request.getRequestDispatcher("/assessment.jsp").forward(request, response);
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

        int gadScore = 0;
        int phqScore = 0;

        try {
            // Process GAD-7 questions (q1_1 to q1_7)
            for (int i = 1; i <= 7; i++) {
                String val = request.getParameter("gad_" + i);
                if (val != null) {
                    gadScore += Integer.parseInt(val);
                }
            }

            // Process PHQ-9 questions (q2_1 to q2_9)
            for (int i = 1; i <= 9; i++) {
                String val = request.getParameter("phq_" + i);
                if (val != null) {
                    phqScore += Integer.parseInt(val);
                }
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/assessment?error=Invalid input values");
            return;
        }

        int totalScore = gadScore + phqScore;
        String severityLevel;
        if (totalScore < 10) {
            severityLevel = "Minimal";
        } else if (totalScore < 16) {
            severityLevel = "Mild";
        } else if (totalScore < 22) {
            severityLevel = "Moderate";
        } else {
            severityLevel = "Severe";
        }

        // Save in DB
        String sql = "INSERT INTO assessments (user_id, gad7_score, phq9_score, severity_level) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, user.getId());
            ps.setInt(2, gadScore);
            ps.setInt(3, phqScore);
            ps.setString(4, severityLevel);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // ── SIH Flow Step 3: After assessment → Empathetic Bot ──────────────────
        // Redirect to chatbot with severity context so it opens with a personalized
        // support / recommendation message based on the assessment result.
        // ────────────────────────────────────────────────────────────────────────
        String emotion = request.getParameter("emotion");
        if (emotion == null) emotion = "";
        response.sendRedirect(request.getContextPath()
                + "/chat?mode=poststress&severity=" + severityLevel
                + "&gad=" + gadScore + "&phq=" + phqScore
                + "&emotion=" + emotion);
    }

    private List<Assessment> getPreviousAssessments(int userId) {
        List<Assessment> list = new ArrayList<>();
        String sql = "SELECT * FROM assessments WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Assessment(
                        rs.getInt("id"),
                        rs.getInt("user_id"),
                        rs.getInt("gad7_score"),
                        rs.getInt("phq9_score"),
                        rs.getString("severity_level"),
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
