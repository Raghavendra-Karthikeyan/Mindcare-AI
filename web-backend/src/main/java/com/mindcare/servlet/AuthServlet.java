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

@WebServlet("/auth")
public class AuthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("signup".equals(action)) {
            request.getRequestDispatcher("/signup.jsp").forward(request, response);
        } else {
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("signup".equals(action)) {
            handleSignup(request, response);
        } else {
            handleLogin(request, response);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String emailOrUsername = request.getParameter("usernameOrEmail");
        String password = request.getParameter("password");

        if (emailOrUsername == null || password == null || emailOrUsername.isEmpty() || password.isEmpty()) {
            request.setAttribute("error", "Username/Email and Password are required.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        String sql = "SELECT * FROM users WHERE username = ? OR email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
             
            ps.setString(1, emailOrUsername);
            ps.setString(2, emailOrUsername);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String storedPassword = rs.getString("password");
                    // Simple password check (plain text for simplicity/demo)
                    if (storedPassword.equals(password)) {
                        User user = new User(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("email"),
                            rs.getString("role"),
                            rs.getTimestamp("created_at")
                        );
                        
                        HttpSession session = request.getSession();
                        session.setAttribute("user", user);
                        
                        if ("admin".equals(user.getRole())) {
                            response.sendRedirect(request.getContextPath() + "/admin");
                        } else {
                            response.sendRedirect(request.getContextPath() + "/dashboard");
                        }
                        return;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        request.setAttribute("error", "Invalid username/email or password.");
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    private void handleSignup(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        if (username == null || email == null || password == null || confirmPassword == null ||
            username.isEmpty() || email.isEmpty() || password.isEmpty()) {
            request.setAttribute("error", "All fields are required.");
            request.getRequestDispatcher("/signup.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match.");
            request.getRequestDispatcher("/signup.jsp").forward(request, response);
            return;
        }

        String sql = "INSERT INTO users (username, email, password) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
             
            ps.setString(1, username);
            ps.setString(2, email);
            ps.setString(3, password);
            
            int rows = ps.executeUpdate();
            if (rows > 0) {
                response.sendRedirect(request.getContextPath() + "/auth?action=login&success=1");
                return;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error (or user already exists): " + e.getMessage());
            request.getRequestDispatcher("/signup.jsp").forward(request, response);
            return;
        }

        request.setAttribute("error", "Signup failed. Please try again.");
        request.getRequestDispatcher("/signup.jsp").forward(request, response);
    }
}
