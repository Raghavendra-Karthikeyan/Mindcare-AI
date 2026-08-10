<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"admin".equals(currentUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    int totalUsers = (Integer) request.getAttribute("totalUsers");
    double avgMood = (Double) request.getAttribute("avgMood");
    List<User> userList = (List<User>) request.getAttribute("userList");
    Map<String, Integer> emotionCounts = (Map<String, Integer>) request.getAttribute("emotionCounts");
    Map<String, Integer> severityCounts = (Map<String, Integer>) request.getAttribute("severityCounts");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <!-- Chart.js for analytics -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .analytics-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 2rem;
            margin-bottom: 2rem;
        }
        @media (max-width: 768px) {
            .analytics-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <header>
        <div class="nav-container">
            <a href="<%= request.getContextPath() %>/admin" class="logo">🌿 MindCare AI Admin Panel</a>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/admin" class="active">Overview</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container">
        <div style="margin-bottom: 2rem;">
            <h1>Administration Overview 🛠️</h1>
            <p style="color: var(--text-muted); margin-top: -0.5rem;">Monitor anonymous student engagement trends and accounts.</p>
        </div>

        <!-- Metric Grid -->
        <div class="dashboard-grid" style="grid-template-columns: 1fr 1fr; margin-bottom: 2rem;">
            <div class="card" style="margin: 0; text-align: center; padding: 2rem;">
                <div style="font-size: 2.5rem; margin-bottom: 0.5rem;">👥</div>
                <h3 style="margin-bottom: 0.5rem; display: block; justify-content: center;">Total Registered Students</h3>
                <span style="font-size: 2.5rem; font-weight: 700; color: var(--primary-color);"><%= totalUsers %></span>
            </div>

            <div class="card" style="margin: 0; text-align: center; padding: 2rem;">
                <div style="font-size: 2.5rem; margin-bottom: 0.5rem;">📈</div>
                <h3 style="margin-bottom: 0.5rem; display: block; justify-content: center;">Average Mood Score</h3>
                <span style="font-size: 2.5rem; font-weight: 700; color: var(--primary-color);">
                    <%= avgMood > 0 ? String.format("%.2f", avgMood) + " / 5.0" : "N/A" %>
                </span>
            </div>
        </div>

        <!-- Analytics Visualizations -->
        <div class="analytics-grid">
            <div class="card">
                <h3>🧠 Psychological Risk Severity (Anonymous)</h3>
                <div style="position: relative; height: 250px; width: 100%;">
                    <canvas id="severityChart"></canvas>
                </div>
            </div>
            <div class="card">
                <h3>📊 System Emotion Distribution</h3>
                <div style="position: relative; height: 250px; width: 100%;">
                    <canvas id="emotionChart"></canvas>
                </div>
            </div>
        </div>

        <div class="dashboard-grid">
            <!-- Account listing -->
            <div class="card">
                <h3>Registered User Accounts</h3>
                <div style="overflow-x: auto;">
                    <table style="width: 100%; border-collapse: collapse; margin-top: 1rem; text-align: left;">
                        <thead>
                            <tr style="border-bottom: 2px solid var(--border-color); color: var(--text-muted);">
                                <th style="padding: 0.75rem;">ID</th>
                                <th style="padding: 0.75rem;">Username</th>
                                <th style="padding: 0.75rem;">Email</th>
                                <th style="padding: 0.75rem;">Role</th>
                                <th style="padding: 0.75rem;">Created At</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (userList != null) {
                                for (User u : userList) { %>
                                    <tr style="border-bottom: 1px solid var(--border-color);">
                                        <td style="padding: 0.75rem;"><%= u.getId() %></td>
                                        <td style="padding: 0.75rem; font-weight: 600;"><%= u.getUsername() %></td>
                                        <td style="padding: 0.75rem;"><%= u.getEmail() %></td>
                                        <td style="padding: 0.75rem;">
                                            <span class="badge" style="background-color: <%= "admin".equals(u.getRole()) ? "#FDEDEC" : "#E8F8F5" %>; color: <%= "admin".equals(u.getRole()) ? "var(--danger)" : "var(--success)" %>;">
                                                <%= u.getRole() %>
                                            </span>
                                        </td>
                                        <td style="padding: 0.75rem; font-size: 0.9rem; color: var(--text-muted);"><%= u.getCreatedAt() %></td>
                                    </tr>
                                <% }
                            } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener("DOMContentLoaded", function() {
            // 1. Severity Chart (Pie/Doughnut)
            const sevCtx = document.getElementById('severityChart').getContext('2d');
            const sevLabels = [];
            const sevData = [];
            
            <% if (severityCounts != null) {
                for (Map.Entry<String, Integer> entry : severityCounts.entrySet()) { %>
                    sevLabels.push('<%= entry.getKey() %>');
                    sevData.push(<%= entry.getValue() %>);
                <% }
            } %>

            if (sevData.length === 0) {
                sevLabels.push('No Screenings Conducted');
                sevData.push(1);
            }

            new Chart(sevCtx, {
                type: 'doughnut',
                data: {
                    labels: sevLabels,
                    datasets: [{
                        data: sevData,
                        backgroundColor: ['#2ECC71', '#F1C40F', '#E67E22', '#E74C3C'],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            });

            // 2. Emotion Chart (Bar)
            const emoCtx = document.getElementById('emotionChart').getContext('2d');
            const emoLabels = [];
            const emoData = [];

            <% if (emotionCounts != null) {
                for (Map.Entry<String, Integer> entry : emotionCounts.entrySet()) { %>
                    emoLabels.push('<%= entry.getKey() %>');
                    emoData.push(<%= entry.getValue() %>);
                <% }
            } %>

            if (emoData.length === 0) {
                emoLabels.push('No Journal Submissions');
                emoData.push(1);
            }

            new Chart(emoCtx, {
                type: 'bar',
                data: {
                    labels: emoLabels,
                    datasets: [{
                        label: 'Entries count',
                        data: emoData,
                        backgroundColor: '#3498DB',
                        borderColor: '#2980B9',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                stepSize: 1
                            }
                        }
                    }
                }
            });
        });
    </script>
</body>
</html>
