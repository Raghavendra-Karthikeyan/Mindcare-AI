<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    String emotion = (String) request.getAttribute("emotion");
    String recTitle = (String) request.getAttribute("recTitle");
    String recResource = (String) request.getAttribute("recResource");
    String[] activities = (String[]) request.getAttribute("activities");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Wellness Recommendations - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
    <header>
        <div class="nav-container">
            <a href="<%= request.getContextPath() %>/dashboard" class="logo">🌿 MindCare AI</a>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/dashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/journal">AI Journal</a></li>
                <li><a href="<%= request.getContextPath() %>/chat">Empathetic Bot</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container" style="max-width: 900px;">
        <div class="card" style="border-top: 6px solid var(--primary-hover); text-align: center; padding: 3rem 2rem;">
            <div style="font-size: 3rem; margin-bottom: 1rem;">🌟</div>
            <h2 style="color: var(--primary-color); margin-top: 0;">Your Wellness Recommendations</h2>
            <p style="color: var(--text-muted);">Based on your journal analysis, we detected an emotional state of: 
                <span class="badge badge-emotion" style="font-size: 1rem; padding: 0.4rem 1rem;"><%= emotion %></span>
            </p>
        </div>

        <div class="dashboard-grid" style="grid-template-columns: 1.2fr 1fr;">
            <!-- Suggested activities list -->
            <div class="card">
                <h3>🛠️ <%= recTitle %></h3>
                <p style="color: var(--text-muted); font-size: 0.95rem;">Try these tailored activities to restore balance or celebrate your positive state:</p>
                <ul style="padding-left: 1.5rem; margin: 1.5rem 0; display: flex; flex-direction: column; gap: 1rem;">
                    <% if (activities != null) {
                        for (String act : activities) { %>
                            <li style="font-size: 1.05rem; color: #2C3E50;"><strong><%= act %></strong></li>
                        <% } 
                    } %>
                </ul>
                <div style="background-color: var(--bg-primary); padding: 1rem; border-radius: 8px; border-left: 4px solid var(--info); font-size: 0.9rem;">
                    📖 <strong>Recommended Resource:</strong> <%= recResource %>
                </div>
            </div>

            <!-- Breathing Exercise Companion -->
            <div class="card" style="display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center;">
                <h3>🧘 Breathing Guide</h3>
                <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1rem;">Follow the expanding circle to align and calm your breathing.</p>
                
                <div class="breathing-box" style="width: 100%; padding: 1.5rem; background: none;">
                    <div id="breathCircle" class="breathing-circle">Ready</div>
                    <div id="breathText" style="font-weight: 600; font-size: 1.1rem; color: var(--primary-color); margin-top: 1rem;">Click Start to begin</div>
                    <button onclick="startBreathing()" id="breathBtn" class="btn btn-primary" style="margin-top: 1.5rem; max-width: 150px;">Start</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        let breathInterval;
        function startBreathing() {
            const btn = document.getElementById('breathBtn');
            const circle = document.getElementById('breathCircle');
            const txt = document.getElementById('breathText');
            
            if (btn.innerText === "Stop") {
                clearInterval(breathInterval);
                btn.innerText = "Start";
                circle.className = "breathing-circle";
                circle.innerText = "Ready";
                txt.innerText = "Click Start to begin";
                return;
            }
            
            btn.innerText = "Stop";
            let state = 0; // 0: inhale, 1: hold, 2: exhale
            
            function step() {
                if (state === 0) {
                    circle.className = "breathing-circle inhale";
                    circle.innerText = "Inhale";
                    txt.innerText = "Deep breath in...";
                    state = 1;
                    breathInterval = setTimeout(step, 4000);
                } else if (state === 1) {
                    circle.className = "breathing-circle hold";
                    circle.innerText = "Hold";
                    txt.innerText = "Hold the breath...";
                    state = 2;
                    breathInterval = setTimeout(step, 4000);
                } else {
                    circle.className = "breathing-circle exhale";
                    circle.innerText = "Exhale";
                    txt.innerText = "Slowly breathe out...";
                    state = 0;
                    breathInterval = setTimeout(step, 4000);
                }
            }
            step();
        }
    </script>
</body>
</html>
