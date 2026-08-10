<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
    <div class="auth-wrapper">
        <div class="auth-card">
            <h2>Welcome Back</h2>
            <p>Enter your details to access your mental wellness dashboard.</p>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-danger">
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>
            
            <% if (request.getParameter("success") != null) { %>
                <div class="alert alert-success">
                    Signup successful! Please login below.
                </div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth?action=login" method="POST">
                <div class="form-group">
                    <label for="usernameOrEmail">Username or Email</label>
                    <input type="text" id="usernameOrEmail" name="usernameOrEmail" class="form-control" placeholder="e.g. student or student@mindcare.edu" required>
                </div>
                
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="••••••••" required>
                </div>
                
                <button type="submit" class="btn btn-primary">Login</button>
            </form>
            
            <div style="margin-top: 1.5rem; text-align: center;">
                <span style="color: var(--text-muted);">New here?</span> 
                <a href="<%= request.getContextPath() %>/auth?action=signup" style="color: var(--primary-hover); text-decoration: none; font-weight: 600;">Create an Account</a>
            </div>
        </div>
    </div>
</body>
</html>
