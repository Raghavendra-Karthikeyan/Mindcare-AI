<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%@ page import="com.mindcare.model.Counselor" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    List<Counselor> counselors = (List<Counselor>) request.getAttribute("counselors");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Counselors Directory - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .counselor-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 2rem;
            margin-top: 2rem;
        }
        .counselor-card {
            background-color: var(--bg-card);
            border-radius: var(--border-radius);
            padding: 2rem;
            box-shadow: var(--shadow-md);
            border-top: 4px solid var(--primary-hover);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .counselor-meta {
            margin-top: 1rem;
            font-size: 0.9rem;
            color: var(--text-muted);
        }
    </style>
</head>
<body>
    <header>
        <div class="nav-container">
            <a href="<%= request.getContextPath() %>/dashboard" class="logo">🌿 MindCare AI</a>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/dashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/journal">AI Journal</a></li>
                <li><a href="<%= request.getContextPath() %>/chat">Empathetic Bot</a></li>
                <li><a href="<%= request.getContextPath() %>/assessment">Psychological Assessment</a></li>
                <li><a href="<%= request.getContextPath() %>/counselors" class="active">Counselors</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container">
        <div style="margin-bottom: 2rem;">
            <h1>Institutional Counselors Directory 👥</h1>
            <p style="color: var(--text-muted); margin-top: -0.5rem;">Connect with professional, empathetic counselors for confidential mental health support.</p>
        </div>

        <div class="counselor-grid">
            <% if (counselors == null || counselors.isEmpty()) { %>
                <div class="card" style="grid-column: 1 / -1; text-align: center; padding: 3rem;">
                    <p style="color: var(--text-muted);">No counselors registered in the institution database at the moment.</p>
                </div>
            <% } else {
                for (Counselor c : counselors) { %>
                    <div class="counselor-card">
                        <div>
                            <div style="font-size: 2.5rem; margin-bottom: 0.5rem;">👩‍⚕️</div>
                            <h3 style="margin: 0 0 0.5rem 0; color: var(--primary-color);"><%= c.getName() %></h3>
                            <span class="badge badge-emotion" style="font-size: 0.8rem; margin-bottom: 1rem;"><%= c.getSpecialization() %></span>
                            
                            <div class="counselor-meta">
                                <p style="margin: 0.4rem 0;">📧 <strong>Email:</strong> <%= c.getEmail() %></p>
                                <p style="margin: 0.4rem 0;">📞 <strong>Phone:</strong> <%= c.getPhone() %></p>
                                <p style="margin: 0.4rem 0;">📅 <strong>Availability:</strong> <%= c.getAvailability() %></p>
                            </div>
                        </div>
                        <div style="margin-top: 1.5rem;">
                            <a href="mailto:<%= c.getEmail() %>?subject=MindCare AI Support Request" class="btn btn-primary" style="padding: 0.6rem 1rem; font-size: 0.9rem; text-align: center;">Request Session</a>
                        </div>
                    </div>
                <% }
            } %>
        </div>
    </div>
</body>
</html>
