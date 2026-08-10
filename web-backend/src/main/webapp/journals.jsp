<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%@ page import="com.mindcare.model.Journal" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    List<Journal> journals = (List<Journal>) request.getAttribute("journals");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI Journal - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
    <header>
        <div class="nav-container">
            <a href="<%= request.getContextPath() %>/dashboard" class="logo">🌿 MindCare AI</a>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/dashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/journal" class="active">AI Journal</a></li>
                <li><a href="<%= request.getContextPath() %>/chat">Empathetic Bot</a></li>
                <li><a href="<%= request.getContextPath() %>/assessment">Psychological Assessment</a></li>
                <li><a href="<%= request.getContextPath() %>/counselors">Counselors</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container">
        <div style="margin-bottom: 2rem;">
            <h1>AI Emotional Journal ✍️</h1>
            <p style="color: var(--text-muted); margin-top: -0.5rem;">Write freely about your day. The AI will analyze the emotional tones of your writing to suggest relevant wellness activities.</p>
        </div>

        <div class="dashboard-grid">
            <!-- Journal entry form -->
            <div>
                <div class="card">
                    <h3>Write a New Entry</h3>
                    <form action="<%= request.getContextPath() %>/journal" method="POST">
                        <div class="form-group">
                            <label for="content">What's on your mind today?</label>
                            <textarea id="content" name="content" class="form-control" rows="8" placeholder="Start typing here... Write about your feelings, challenges, or happy highlights today." required></textarea>
                        </div>
                        <button type="submit" class="btn btn-primary" style="max-width: 250px;">Analyze & Save Entry</button>
                    </form>
                </div>
            </div>

            <!-- History of journals -->
            <div>
                <div class="card">
                    <h3>Journal History</h3>
                    <% if (journals == null || journals.isEmpty()) { %>
                        <p style="color: var(--text-muted); text-align: center;">No journal entries yet. Start writing your first entry!</p>
                    <% } else { %>
                        <div style="display: flex; flex-direction: column; gap: 1.5rem;">
                            <% for (Journal j : journals) { %>
                                <div class="card journal-card" style="margin: 0; padding: 1.25rem;">
                                    <div class="journal-meta">
                                        <span><%= j.getCreatedAt().toString().substring(0, 16) %></span>
                                        <div>
                                            <span class="badge badge-<%= j.getSentiment().toLowerCase() %>"><%= j.getSentiment() %></span>
                                            <span class="badge badge-emotion"><%= j.getDominantEmotion() %></span>
                                        </div>
                                    </div>
                                    <p style="margin: 0; white-space: pre-wrap; font-size: 0.95rem; color: #34495E;"><%= j.getContent() %></p>
                                </div>
                            <% } %>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
