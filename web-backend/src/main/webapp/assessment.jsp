<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%@ page import="com.mindcare.model.Assessment" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    List<Assessment> previousAssessments = (List<Assessment>) request.getAttribute("previousAssessments");
    String resultSeverity    = (String)  request.getAttribute("resultSeverity");
    Integer resultTotalScore = (Integer) request.getAttribute("resultTotalScore");
    Integer gadScore         = (Integer) request.getAttribute("gadScore");
    Integer phqScore         = (Integer) request.getAttribute("phqScore");
    // SIH strict routing: alert flag + emotion from journal analysis
    String alertFlag      = (String) request.getAttribute("alert");
    String detectedEmotion = (String) request.getAttribute("detectedEmotion");
    boolean showHighStressAlert = "highstress".equals(alertFlag);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Psychological Assessment - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .quiz-section {
            margin-bottom: 2rem;
        }
        .quiz-question {
            background-color: var(--bg-card);
            border-radius: 8px;
            padding: 1.5rem;
            margin-bottom: 1rem;
            border: 1px solid var(--border-color);
        }
        .options-group {
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
            margin-top: 1rem;
        }
        .option-label {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.5rem 1rem;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            cursor: pointer;
            font-size: 0.9rem;
            transition: all 0.2s;
        }
        .option-label:hover {
            background-color: var(--bg-primary);
        }
        input[type="radio"]:checked + .option-text {
            font-weight: 600;
            color: var(--primary-hover);
        }
        .result-banner {
            background: linear-gradient(135deg, #FCF3CF 0%, #F5CBA7 100%);
            border-radius: var(--border-radius);
            padding: 2.5rem;
            margin-bottom: 2rem;
            text-align: center;
            border: 2px dashed #E67E22;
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
                <li><a href="<%= request.getContextPath() %>/assessment" class="active">Psychological Assessment</a></li>
                <li><a href="<%= request.getContextPath() %>/counselors">Counselors</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container" style="max-width: 900px;">

        <!-- ── SIH High-Stress Alert Banner (shown when AI detected Negative sentiment) ── -->
        <% if (showHighStressAlert) { %>
        <div style="background: linear-gradient(135deg, #FDEDEC 0%, #FDEBD0 100%); border-radius: var(--border-radius); padding: 1.75rem 2rem; margin-bottom: 2rem; border-left: 6px solid #E74C3C; display: flex; align-items: flex-start; gap: 1.25rem; box-shadow: 0 4px 16px rgba(231,76,60,0.12);">
            <div style="font-size: 2.5rem; line-height: 1;">🚨</div>
            <div>
                <h3 style="margin: 0 0 0.5rem 0; color: #C0392B;">High Stress / Risk Detected in Your Journal</h3>
                <p style="margin: 0 0 0.75rem 0; color: #7B241C; font-size: 0.97rem;">
                    Our AI detected a <strong><%= detectedEmotion != null ? detectedEmotion : "Negative" %></strong> emotional state in your recent journal entry.
                    To better understand your current well-being, we recommend completing this short psychological screening below.
                    It only takes 3–4 minutes and is completely private.
                </p>
                <div style="display: flex; gap: 0.75rem; flex-wrap: wrap;">
                    <span style="background: white; color: #E74C3C; border: 1px solid #E74C3C; padding: 0.3rem 0.9rem; border-radius: 20px; font-size: 0.85rem; font-weight: 600;">Step 2 of 3: Psychological Assessment</span>
                    <span style="background: #E8F8F5; color: var(--success); padding: 0.3rem 0.9rem; border-radius: 20px; font-size: 0.85rem;">✅ Step 1 Done: Journal Analyzed</span>
                </div>
            </div>
        </div>
        <% } %>

        <div style="margin-bottom: 2rem;">
            <h1>Psychological Well-being Assessment 🧠</h1>
            <p style="color: var(--text-muted); margin-top: -0.5rem;">Take this standardized screen for anxiety and depression (combined GAD-7 and PHQ-9). Be honest. Your responses are strictly private.</p>
        </div>

        <% if (resultSeverity != null) { %>
            <div class="result-banner">
                <div style="font-size: 3rem; margin-bottom: 1rem;">📊</div>
                <h2>Your Assessment Score: <%= resultTotalScore %></h2>
                <p>Severity Level: 
                    <span class="badge" style="background-color: <%= "Severe".equals(resultSeverity) || "Moderate".equals(resultSeverity) ? "#FDEDEC" : "#E8F8F5" %>; color: <%= "Severe".equals(resultSeverity) || "Moderate".equals(resultSeverity) ? "var(--danger)" : "var(--success)" %>; font-size: 1.1rem; padding: 0.4rem 1rem;">
                        <%= resultSeverity %>
                    </span>
                </p>
                <p style="color: var(--text-muted); margin-top: 1rem;">GAD-7 (Anxiety) Score: <%= gadScore %> | PHQ-9 (Depression) Score: <%= phqScore %></p>

                <% if ("Severe".equals(resultSeverity) || "Moderate".equals(resultSeverity)) { %>
                    <div style="background-color: white; border-radius: 8px; padding: 1.5rem; border-left: 5px solid var(--danger); margin-top: 1.5rem; text-align: left;">
                        <h4 style="color: var(--danger); margin: 0 0 0.5rem 0;">⚠️ Action Suggested: Professional Consultation</h4>
                        <p style="font-size: 0.9rem; color: var(--text-color); margin: 0 0 1rem 0;">Your screening score suggests moderate-to-severe symptoms. While this is not a diagnostic tool, connecting with a professional counselor can offer vital guidance and support.</p>
                        <a href="<%= request.getContextPath() %>/counselors" class="btn btn-primary" style="max-width: 250px; background-color: var(--danger);">View Counselor Directory</a>
                    </div>
                <% } else { %>
                    <div style="background-color: white; border-radius: 8px; padding: 1.5rem; border-left: 5px solid var(--success); margin-top: 1.5rem; text-align: left;">
                        <h4 style="color: var(--success); margin: 0 0 0.5rem 0;">🌿 Reassuring Note</h4>
                        <p style="font-size: 0.9rem; color: var(--text-color); margin: 0 0 0.5rem 0;">Your screening score indicates minimal to mild levels. Keep practicing regular self-care activities, journaling, and breathing exercises.</p>
                    </div>
                <% } %>

                <!-- ── SIH Step 3: After assessment → Talk to Chatbot ── -->
                <div style="background: linear-gradient(135deg, #EBF5FB 0%, #D6EAF8 100%); border-radius: 10px; padding: 1.5rem; border-left: 5px solid var(--info); margin-top: 1.5rem; text-align: left;">
                    <h4 style="color: #1A5276; margin: 0 0 0.5rem 0;">💬 Step 3: Talk to MindCare AI Chatbot</h4>
                    <p style="font-size: 0.92rem; color: #1F618D; margin: 0 0 1rem 0;">
                        Now that you have completed your assessment, our AI chatbot can provide personalized emotional support, coping strategies, and help you process what you are feeling.
                    </p>
                    <a href="<%= request.getContextPath() %>/chat" class="btn btn-primary" style="max-width: 260px;">Start AI Support Chat →</a>
                </div>

            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/assessment" method="POST">
            <!-- Part 1: GAD-7 (Anxiety) -->
            <div class="quiz-section">
                <h3 style="color: var(--primary-color); border-bottom: 2px solid var(--border-color); padding-bottom: 0.5rem; margin-bottom: 1.5rem;">Section A: Generalized Anxiety (GAD-7)</h3>
                <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1.5rem;">Over the last 2 weeks, how often have you been bothered by the following problems?</p>

                <% 
                String[] gadQs = {
                    "Feeling nervous, anxious, or on edge",
                    "Not being able to stop or control worrying",
                    "Worrying too much about different things",
                    "Trouble relaxing",
                    "Being so restless that it is hard to sit still",
                    "Becoming easily annoyed or irritable",
                    "Feeling afraid, as if something awful might happen"
                };
                for (int i = 0; i < gadQs.length; i++) {
                %>
                    <div class="quiz-question">
                        <strong style="font-size: 1.05rem;"><%= (i + 1) %>. <%= gadQs[i] %></strong>
                        <div class="options-group">
                            <label class="option-label">
                                <input type="radio" name="gad_<%= i + 1 %>" value="0" required>
                                <span class="option-text">Not at all</span>
                            </label>
                            <label class="option-label">
                                <input type="radio" name="gad_<%= i + 1 %>" value="1">
                                <span class="option-text">Several days</span>
                            </label>
                            <label class="option-label">
                                <input type="radio" name="gad_<%= i + 1 %>" value="2">
                                <span class="option-text">More than half the days</span>
                            </label>
                            <label class="option-label">
                                <input type="radio" name="gad_<%= i + 1 %>" value="3">
                                <span class="option-text">Nearly every day</span>
                            </label>
                        </div>
                    </div>
                <% } %>
            </div>

            <!-- Part 2: PHQ-9 (Depression) -->
            <div class="quiz-section">
                <h3 style="color: var(--primary-color); border-bottom: 2px solid var(--border-color); padding-bottom: 0.5rem; margin-bottom: 1.5rem;">Section B: Depression Screen (PHQ-9)</h3>
                <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1.5rem;">Over the last 2 weeks, how often have you been bothered by the following problems?</p>

                <% 
                String[] phqQs = {
                    "Little interest or pleasure in doing things",
                    "Feeling down, depressed, or hopeless",
                    "Trouble falling or staying asleep, or sleeping too much",
                    "Feeling tired or having little energy",
                    "Poor appetite or overeating",
                    "Feeling bad about yourself or that you are a failure",
                    "Trouble concentrating on things, such as reading or watching TV",
                    "Moving or speaking so slowly that other people could have noticed",
                    "Thoughts that you would be better off dead, or of hurting yourself"
                };
                for (int i = 0; i < phqQs.length; i++) {
                %>
                    <div class="quiz-question">
                        <strong style="font-size: 1.05rem;"><%= (i + 1) %>. <%= phqQs[i] %></strong>
                        <div class="options-group">
                            <label class="option-label">
                                <input type="radio" name="phq_<%= i + 1 %>" value="0" required>
                                <span class="option-text">Not at all</span>
                            </label>
                            <label class="option-label">
                                <input type="radio" name="phq_<%= i + 1 %>" value="1">
                                <span class="option-text">Several days</span>
                            </label>
                            <label class="option-label">
                                <input type="radio" name="phq_<%= i + 1 %>" value="2">
                                <span class="option-text">More than half the days</span>
                            </label>
                            <label class="option-label">
                                <input type="radio" name="phq_<%= i + 1 %>" value="3">
                                <span class="option-text">Nearly every day</span>
                            </label>
                        </div>
                    </div>
                <% } %>
            </div>

            <button type="submit" class="btn btn-primary" style="margin-top: 1rem; margin-bottom: 3rem;">Submit My Answers</button>
        </form>

        <!-- Previous History Section -->
        <div class="card">
            <h3>📜 Previous Assessment Records</h3>
            <% if (previousAssessments == null || previousAssessments.isEmpty()) { %>
                <p style="color: var(--text-muted); text-align: center;">No assessment records logged yet.</p>
            <% } else { %>
                <table style="width: 100%; border-collapse: collapse; margin-top: 1rem; text-align: left;">
                    <thead>
                        <tr style="border-bottom: 2px solid var(--border-color); color: var(--text-muted);">
                            <th style="padding: 0.75rem;">Date</th>
                            <th style="padding: 0.75rem;">Anxiety (GAD-7)</th>
                            <th style="padding: 0.75rem;">Depression (PHQ-9)</th>
                            <th style="padding: 0.75rem;">Severity Level</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Assessment a : previousAssessments) { %>
                            <tr style="border-bottom: 1px solid var(--border-color);">
                                <td style="padding: 0.75rem; font-weight: 500;"><%= a.getCreatedAt().toString() %></td>
                                <td style="padding: 0.75rem;"><%= a.getGad7Score() %> / 21</td>
                                <td style="padding: 0.75rem;"><%= a.getPhq9Score() %> / 27</td>
                                <td style="padding: 0.75rem;">
                                    <span class="badge" style="background-color: <%= "Severe".equals(a.getSeverityLevel()) || "Moderate".equals(a.getSeverityLevel()) ? "#FDEDEC" : "#E8F8F5" %>; color: <%= "Severe".equals(a.getSeverityLevel()) || "Moderate".equals(a.getSeverityLevel()) ? "var(--danger)" : "var(--success)" %>;">
                                        <%= a.getSeverityLevel() %>
                                    </span>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>
    </div>
</body>
</html>
