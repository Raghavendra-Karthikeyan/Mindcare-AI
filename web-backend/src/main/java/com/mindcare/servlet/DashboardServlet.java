package com.mindcare.servlet;

import com.mindcare.util.DBConnection;
import com.mindcare.model.User;
import com.mindcare.model.Mood;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth");
            return;
        }
        User user = (User) session.getAttribute("user");

        // Fetch user's mood for today
        Date today = new Date(System.currentTimeMillis());
        Mood todayMood = getMoodForDate(user.getId(), today);
        request.setAttribute("todayMood", todayMood);

        // Fetch recent mood history (last 5 for list)
        List<Mood> recentMoods = getUserMoods(user.getId(), 5);
        request.setAttribute("recentMoods", recentMoods);

        // Fetch mood history for chart (last 7, sorted chronologically)
        List<Mood> chartMoods = getChartMoods(user.getId(), 7);
        request.setAttribute("chartMoods", chartMoods);

        request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
    }

    private List<Mood> getChartMoods(int userId, int limit) {
        List<Mood> list = new ArrayList<>();
        String sql = "SELECT * FROM (SELECT * FROM moods WHERE user_id = ? ORDER BY logged_date DESC LIMIT ?) sub ORDER BY logged_date ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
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


    private Mood getMoodForDate(int userId, Date date) {
        String sql = "SELECT * FROM moods WHERE user_id = ? AND logged_date = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setDate(2, date);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Mood(
                        rs.getInt("id"),
                        rs.getInt("user_id"),
                        rs.getInt("mood_score"),
                        rs.getString("note"),
                        rs.getDate("logged_date")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private List<Mood> getUserMoods(int userId, int limit) {
        List<Mood> list = new ArrayList<>();
        String sql = "SELECT * FROM moods WHERE user_id = ? ORDER BY logged_date DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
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
}
