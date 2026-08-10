package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
import com.mindcare.model.User;
import com.mindcare.model.Mood;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/mood")
public class MoodServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Unauthorized access.");
            return;
        }
        User user = (User) session.getAttribute("user");

        String format = request.getParameter("format");
        if ("json".equals(format)) {
            // Return mood list as JSON
            List<Mood> moods = getUserMoods(user.getId());
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            out.print(new Gson().toJson(moods));
            out.flush();
        } else {
            // Forward to mood-history view page
            List<Mood> moods = getUserMoods(user.getId());
            request.setAttribute("moods", moods);
            request.getRequestDispatcher("/moods.jsp").forward(request, response);
        }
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

        String moodScoreStr = request.getParameter("moodScore");
        String note = request.getParameter("note");
        
        if (moodScoreStr == null || moodScoreStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Mood score missing");
            return;
        }

        try {
            int moodScore = Integer.parseInt(moodScoreStr);
            Date today = new Date(System.currentTimeMillis());

            saveOrUpdateMood(user.getId(), moodScore, note, today);
            response.sendRedirect(request.getContextPath() + "/dashboard?success=1");
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Invalid score");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard?error=Database error: " + e.getMessage());
        }
    }

    private List<Mood> getUserMoods(int userId) {
        List<Mood> list = new ArrayList<>();
        String sql = "SELECT * FROM moods WHERE user_id = ? ORDER BY logged_date DESC LIMIT 30";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Mood(
                        rs.getInt("id"),
                        rs.getInt("user_id"),
                        rs.getInt("mood_score"),
                        rs.getString("note"),
                        rs.getDate("logged_date")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private void saveOrUpdateMood(int userId, int moodScore, String note, Date date) throws SQLException {
        String sql = "INSERT INTO moods (user_id, mood_score, note, logged_date) VALUES (?, ?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE mood_score = ?, note = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, moodScore);
            ps.setString(3, note);
            ps.setDate(4, date);
            ps.setInt(5, moodScore);
            ps.setString(6, note);
            ps.executeUpdate();
        }
    }
}
