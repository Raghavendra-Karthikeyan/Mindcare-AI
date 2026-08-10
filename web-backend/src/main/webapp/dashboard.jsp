<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%@ page import="com.mindcare.model.Mood" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    Mood todayMood = (Mood) request.getAttribute("todayMood");
    List<Mood> recentMoods = (List<Mood>) request.getAttribute("recentMoods");
    List<Mood> chartMoods = (List<Mood>) request.getAttribute("chartMoods");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <!-- Chart.js for premium visualization -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <header>
        <div class="nav-container">
            <a href="<%= request.getContextPath() %>/dashboard" class="logo">🌿 MindCare AI</a>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/dashboard" class="active">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/journal">AI Journal</a></li>
                <li><a href="<%= request.getContextPath() %>/chat">Empathetic Bot</a></li>
                <li><a href="<%= request.getContextPath() %>/assessment">Psychological Assessment</a></li>
                <li><a href="<%= request.getContextPath() %>/counselors">Counselors</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container">
        <div style="margin-bottom: 2rem; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 1rem;">
            <div>
                <h1>Welcome back, <%= currentUser.getUsername() %> ✨</h1>
                <p style="color: var(--text-muted); margin-top: -0.5rem;">"Your mental health is a priority. Your self-care is a necessity."</p>
            </div>
            <div style="display: flex; gap: 1rem;">
                <a href="<%= request.getContextPath() %>/assessment" class="btn btn-primary" style="padding: 0.6rem 1.2rem; font-size: 0.9rem;">Take Wellness Assessment</a>
            </div>
        </div>

        <div class="dashboard-grid">
            <div>
                <!-- Mood Logging Card -->
                <div class="card">
                    <h3>Log Your Mood Today</h3>
                    
                    <% if (todayMood != null) { %>
                        <div class="alert alert-success" style="margin-bottom: 1.5rem;">
                            You have already logged your mood today: 
                            <strong>
                                <%= todayMood.getMoodScore() == 5 ? "Excellent 🌟" :
                                    todayMood.getMoodScore() == 4 ? "Good 😊" :
                                    todayMood.getMoodScore() == 3 ? "Okay 😐" :
                                    todayMood.getMoodScore() == 2 ? "Bad 😔" : "Awful 😭" %>
                            </strong>
                            <%= todayMood.getNote() != null && !todayMood.getNote().isEmpty() ? " - \"" + todayMood.getNote() + "\"" : "" %>
                        </div>
                    <% } %>

                    <form action="<%= request.getContextPath() %>/mood" method="POST">
                        <div class="mood-buttons">
                            <button type="button" class="mood-btn <%= todayMood != null && todayMood.getMoodScore() == 1 ? "active" : "" %>" onclick="selectMood(1)">
                                <span class="mood-emoji">😭</span>
                                <span class="mood-label">Awful</span>
                            </button>
                            <button type="button" class="mood-btn <%= todayMood != null && todayMood.getMoodScore() == 2 ? "active" : "" %>" onclick="selectMood(2)">
                                <span class="mood-emoji">😔</span>
                                <span class="mood-label">Bad</span>
                            </button>
                            <button type="button" class="mood-btn <%= todayMood != null && todayMood.getMoodScore() == 3 ? "active" : "" %>" onclick="selectMood(3)">
                                <span class="mood-emoji">😐</span>
                                <span class="mood-label">Okay</span>
                            </button>
                            <button type="button" class="mood-btn <%= todayMood != null && todayMood.getMoodScore() == 4 ? "active" : "" %>" onclick="selectMood(4)">
                                <span class="mood-emoji">😊</span>
                                <span class="mood-label">Good</span>
                            </button>
                            <button type="button" class="mood-btn <%= todayMood != null && todayMood.getMoodScore() == 5 ? "active" : "" %>" onclick="selectMood(5)">
                                <span class="mood-emoji">🌟</span>
                                <span class="mood-label">Excellent</span>
                            </button>
                        </div>
                        
                        <input type="hidden" id="moodScore" name="moodScore" value="<%= todayMood != null ? todayMood.getMoodScore() : "" %>" required>

                        <div class="form-group">
                            <label for="note">Any notes about how you are feeling?</label>
                            <input type="text" id="note" name="note" class="form-control" placeholder="e.g. Had a productive class, feeling tired but happy..." value="<%= todayMood != null && todayMood.getNote() != null ? todayMood.getNote() : "" %>">
                        </div>

                        <button type="submit" class="btn btn-primary" style="max-width: 200px;">Save Mood Log</button>
                    </form>
                </div>

                <!-- Mood Analytics Graph Card -->
                <div class="card">
                    <h3>📈 Mood Tracker Trend</h3>
                    <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1.5rem;">Visualizing your emotional wellness over the past week.</p>
                    <div style="position: relative; height:250px; width:100%">
                        <canvas id="moodChart"></canvas>
                    </div>
                </div>
            </div>

            <div>
                <!-- AI Journal Navigation Prompt -->
                <div class="card" style="background: linear-gradient(135deg, #EAF2F8 0%, #D5F5E3 100%); margin-bottom: 1.5rem;">
                    <h3>📝 AI Journal & Sentiment</h3>
                    <p style="font-size: 0.9rem;">Pour your thoughts out in a private journal. Our AI backend analyzes your text for emotional patterns and provides instant recommendations.</p>
                    <a href="<%= request.getContextPath() %>/journal" class="btn btn-primary" style="max-width: 160px; font-size: 0.9rem; padding: 0.5rem 1rem;">Open AI Journal</a>
                </div>

                <!-- Interactive Assessment Card -->
                <div class="card" style="background: linear-gradient(135deg, #FCF3CF 0%, #F5CBA7 100%); margin-bottom: 1.5rem;">
                    <h3>🧠 Psychological Screening</h3>
                    <p style="font-size: 0.9rem;">Assess anxiety and depression levels using standard clinical questionnaires (GAD-7 & PHQ-9) for early risk detection.</p>
                    <a href="<%= request.getContextPath() %>/assessment" class="btn btn-primary" style="background-color: #D35400; max-width: 160px; font-size: 0.9rem; padding: 0.5rem 1rem;">Start Quiz</a>
                </div>

                <!-- Recent Mood History List -->
                <div class="card">
                    <h3>Recent History</h3>
                    <% if (recentMoods == null || recentMoods.isEmpty()) { %>
                        <p style="color: var(--text-muted); text-align: center;">No mood logs recorded yet.</p>
                    <% } else { %>
                        <ul style="list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 1rem;">
                            <% for (Mood m : recentMoods) { %>
                                <li style="display: flex; align-items: center; justify-content: space-between; padding-bottom: 0.75rem; border-bottom: 1px solid var(--border-color);">
                                    <div>
                                        <div style="font-weight: 600;">
                                            <%= m.getMoodScore() == 5 ? "🌟 Excellent" :
                                                m.getMoodScore() == 4 ? "😊 Good" :
                                                m.getMoodScore() == 3 ? "😐 Okay" :
                                                m.getMoodScore() == 2 ? "😔 Bad" : "😭 Awful" %>
                                        </div>
                                        <div style="font-size: 0.8rem; color: var(--text-muted);"><%= m.getNote() != null ? m.getNote() : "" %></div>
                                    </div>
                                    <div style="font-size: 0.85rem; font-weight: 600; color: var(--primary-color);">
                                        <%= m.getLoggedDate().toString() %>
                                    </div>
                                </li>
                            <% } %>
                        </ul>
                    <% } %>
                </div>
            </div>
        </div>
    </div>

    <script>
        function selectMood(score) {
            document.getElementById('moodScore').value = score;
            const buttons = document.querySelectorAll('.mood-btn');
            buttons.forEach((btn, idx) => {
                if (idx === score - 1) {
                    btn.classList.add('active');
                } else {
                    btn.classList.remove('active');
                }
            });
        }

        // Render Chart.js
        document.addEventListener("DOMContentLoaded", function() {
            const ctx = document.getElementById('moodChart').getContext('2d');
            
            // Extract chart data from request
            const labels = [];
            const data = [];
            
            <% if (chartMoods != null) {
                for (Mood m : chartMoods) { %>
                    labels.push('<%= m.getLoggedDate().toString() %>');
                    data.push(<%= m.getMoodScore() %>);
                <% }
            } %>

            if (data.length === 0) {
                // Dummy values if empty
                labels.push('No Data');
                data.push(3);
            }
            
            new Chart(ctx, {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Mood Score (1-5)',
                        data: data,
                        borderColor: '#0E8388',
                        backgroundColor: 'rgba(14, 131, 136, 0.1)',
                        borderWidth: 3,
                        tension: 0.3,
                        fill: true,
                        pointBackgroundColor: '#2E4F4F',
                        pointBorderColor: '#fff',
                        pointRadius: 5
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            min: 1,
                            max: 5,
                            ticks: {
                                stepSize: 1,
                                callback: function(value) {
                                    const emojiMap = {
                                        1: '😭 Awful',
                                        2: '😔 Bad',
                                        3: '😐 Okay',
                                        4: '😊 Good',
                                        5: '🌟 Excellent'
                                    };
                                    return emojiMap[value] || value;
                                }
                            }
                        }
                    },
                    plugins: {
                        legend: {
                            display: false
                        }
                    }
                }
            });
        });
    </script>
</body>
</html>
