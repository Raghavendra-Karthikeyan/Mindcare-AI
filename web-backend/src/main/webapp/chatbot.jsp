<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mindcare.model.User" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/auth");
        return;
    }
    List<String[]> chatHistory = (List<String[]>) request.getAttribute("chatHistory");

    // SIH Flow: routing context
    String chatMode     = (String) request.getAttribute("chatMode");     // wellness / poststress
    String chatEmotion  = (String) request.getAttribute("chatEmotion");  // Happy, Sad, Stressed...
    String chatSeverity = (String) request.getAttribute("chatSeverity"); // Minimal, Mild, Moderate, Severe
    String chatGad      = (String) request.getAttribute("chatGad");
    String chatPhq      = (String) request.getAttribute("chatPhq");

    boolean isWellnessMode    = "wellness".equals(chatMode);
    boolean isPostStressMode  = "poststress".equals(chatMode);

    // Build contextual opening message for the AI bubble
    String openingMsg;
    if (isWellnessMode) {
        openingMsg = "Hi " + currentUser.getUsername() + "! 🌟 Great news \u2014 your journal analysis shows a "
                   + (chatEmotion != null ? chatEmotion : "Positive") + " emotional state. "
                   + "Here are some personalized wellness tips for you today: "
                   + getWellnessTip(chatEmotion)
                   + " Feel free to chat with me about anything on your mind!";
    } else if (isPostStressMode) {
        openingMsg = "Hi " + currentUser.getUsername() + "! I can see you just completed the Psychological Well-being Assessment. "
                   + "Your result shows a <strong>" + (chatSeverity != null ? chatSeverity : "Moderate") + " severity level</strong> "
                   + "(GAD-7: " + (chatGad != null ? chatGad : "?") + ", PHQ-9: " + (chatPhq != null ? chatPhq : "?") + "). "
                   + "I want you to know that you are not alone \u2014 reaching out is a sign of strength. "
                   + ("Severe".equals(chatSeverity) || "Moderate".equals(chatSeverity)
                      ? "📌 I highly recommend connecting with one of our <a href='" + request.getContextPath() + "/counselors' style='color:var(--primary-color);'>Counselors</a> too. "
                      : "")
                   + "What\'s on your mind right now? I\'m here to listen and support you.";
    } else {
        openingMsg = "Hello, " + currentUser.getUsername() + "! I am MindCare AI. "
                   + "I\u2019m here to listen and support you. How has your day been going?";
    }
%>
<%!
    // Helper: return a quick wellness tip based on detected emotion
    private String getWellnessTip(String emotion) {
        if (emotion == null) return "Take a moment to breathe and appreciate today.";
        switch (emotion) {
            case "Happy":  return "Keep celebrating your wins! Write down 3 things that made you smile today.";
            case "Calm":   return "Use this peaceful state to set a positive intention for your week.";
            default:       return "Take a moment to breathe deeply and appreciate this positive moment.";
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Empathetic AI Chatbot - MindCare AI</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        /* Responsive nav overflow fix */
        .nav-links {
            flex-wrap: wrap;
        }
        .nav-links li a {
            font-size: 0.85rem;
            padding: 0.4rem 0.6rem;
        }

        /* Chat History Panel */
        .chat-history-panel {
            background-color: var(--bg-card);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-md);
            overflow-y: auto;
            max-height: 600px;
        }
        .chat-history-item {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid var(--border-color);
            cursor: pointer;
            transition: background-color 0.2s;
        }
        .chat-history-item:hover {
            background-color: var(--bg-primary);
        }
        .chat-history-item .chat-user-msg {
            font-weight: 600;
            color: var(--text-color);
            font-size: 0.92rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            margin-bottom: 0.25rem;
        }
        .chat-history-item .chat-ai-reply {
            font-size: 0.82rem;
            color: var(--text-muted);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .chat-history-item .chat-time {
            font-size: 0.75rem;
            color: var(--text-muted);
            margin-top: 0.3rem;
        }
        /* Modal overlay for expanded chat log */
        .modal-overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
            align-items: center;
            justify-content: center;
        }
        .modal-overlay.active {
            display: flex;
        }
        .modal-box {
            background: white;
            border-radius: var(--border-radius);
            padding: 2rem;
            max-width: 600px;
            width: 90%;
            max-height: 80vh;
            overflow-y: auto;
            box-shadow: var(--shadow-lg);
        }
        .modal-bubble-user {
            background-color: var(--primary-color);
            color: white;
            border-radius: 12px 12px 2px 12px;
            padding: 0.75rem 1rem;
            margin-bottom: 0.75rem;
            font-size: 0.95rem;
            align-self: flex-end;
            max-width: 85%;
            margin-left: auto;
        }
        .modal-bubble-ai {
            background-color: var(--bg-primary);
            color: var(--text-color);
            border-radius: 12px 12px 12px 2px;
            padding: 0.75rem 1rem;
            margin-bottom: 0.75rem;
            font-size: 0.95rem;
            max-width: 85%;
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
                <li><a href="<%= request.getContextPath() %>/chat" class="active">Empathetic Bot</a></li>
                <li><a href="<%= request.getContextPath() %>/assessment">Psychological Assessment</a></li>
                <li><a href="<%= request.getContextPath() %>/counselors">Counselors</a></li>
                <li><a href="<%= request.getContextPath() %>/logout" class="nav-btn">Logout</a></li>
            </ul>
        </div>
    </header>

    <div class="container">

        <!-- ── SIH Context Banner ── -->
        <% if (isWellnessMode) { %>
        <div style="background: linear-gradient(135deg, #E8F8F5 0%, #D5F5E3 100%); border-radius: var(--border-radius); padding: 1.25rem 1.75rem; margin-bottom: 1.5rem; border-left: 6px solid var(--success); display: flex; align-items: center; gap: 1rem;">
            <div style="font-size: 2rem;">🌟</div>
            <div>
                <strong style="color: #1E8449;">Positive Emotional State Detected!</strong>
                <p style="margin: 0.2rem 0 0 0; color: #196F3D; font-size: 0.92rem;">Your journal shows a <strong><%= chatEmotion != null ? chatEmotion : "Positive" %></strong> mood. MindCare AI has prepared personalized wellness recommendations for you below.</p>
            </div>
        </div>
        <% } else if (isPostStressMode) { %>
        <div style="background: linear-gradient(135deg, #EBF5FB 0%, #D6EAF8 100%); border-radius: var(--border-radius); padding: 1.25rem 1.75rem; margin-bottom: 1.5rem; border-left: 6px solid #2980B9; display: flex; align-items: center; gap: 1rem;">
            <div style="font-size: 2rem;">🧠</div>
            <div>
                <strong style="color: #1A5276;">Assessment Complete — AI Support Ready</strong>
                <p style="margin: 0.2rem 0 0 0; color: #1F618D; font-size: 0.92rem;">Severity: <strong><%= chatSeverity %></strong> | GAD-7: <%= chatGad %> | PHQ-9: <%= chatPhq %>. MindCare AI will now provide personalized emotional support based on your results.</p>
            </div>
        </div>
        <% } %>

        <div style="margin-bottom: 1.5rem;">
            <h1>Empathetic Chatbot Support 💬</h1>
            <p style="color: var(--text-muted); margin-top: -0.5rem;">A safe, judgment-free space to speak your mind. Type anything you are going through.</p>
        </div>

        <div class="dashboard-grid">
            <!-- LEFT: Live Chat Window -->
            <div>
                <div class="chat-container" style="height: 520px;">
                    <div id="chatMessages" class="chat-messages">
                        <div class="chat-bubble chat-bubble-ai" id="openingBubble">
                            <%= openingMsg %>
                        </div>
                    </div>
                    
                    <div class="chat-input-area">
                        <input type="text" id="userInput" class="form-control" placeholder="Type your message here..." onkeydown="checkEnter(event)">
                        <button onclick="sendMessage()" class="btn btn-primary" style="max-width: 100px;">Send</button>
                    </div>
                </div>
            </div>

            <!-- RIGHT: Chat History Panel -->
            <div>
                <div class="card" style="padding: 1.5rem; margin-bottom: 0;">
                    <h3 style="margin-bottom: 1rem;">💬 Recent Chat History</h3>
                    <p style="color: var(--text-muted); font-size: 0.85rem; margin-bottom: 1rem;">Click any entry to view the full conversation exchange.</p>

                    <div id="historyContainer">
                    <% if (chatHistory == null || chatHistory.isEmpty()) { %>
                        <p id="noHistoryPlaceholder" style="color: var(--text-muted); text-align: center; padding: 1rem 0;">No chat history yet.<br>Start a conversation!</p>
                    <% } else { %>
                        <div id="chatHistoryPanel" class="chat-history-panel">
                            <% for (String[] chat : chatHistory) { 
                                String userMsg  = chat[0];
                                String aiReply  = chat[1];
                                String chatTime = chat[2] != null ? chat[2].substring(0, 16) : "";
                                // Safely escape for HTML attributes using HTML encoding
                                String dataUser = userMsg.replace("&","&amp;").replace("\"","&quot;").replace("<","&lt;").replace(">","&gt;");
                                String dataAi   = aiReply.replace("&","&amp;").replace("\"","&quot;").replace("<","&lt;").replace(">","&gt;");
                            %>
                                <div class="chat-history-item history-clickable"
                                     data-user="<%= dataUser %>"
                                     data-ai="<%= dataAi %>">
                                    <div class="chat-user-msg">🙋 <%= userMsg.length() > 60 ? userMsg.substring(0, 60) + "..." : userMsg %></div>
                                    <div class="chat-ai-reply">🤖 <%= aiReply.length() > 70 ? aiReply.substring(0, 70) + "..." : aiReply %></div>
                                    <div class="chat-time">🕐 <%= chatTime %></div>
                                </div>
                            <% } %>
                        </div>
                    <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal: Full Chat Exchange View -->
    <div class="modal-overlay" id="chatModal" onclick="closeModalOnOverlay(event)">
        <div class="modal-box">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem;">
                <h3 style="margin: 0; color: var(--primary-color);">Chat Exchange</h3>
                <button onclick="closeModal()" style="background: none; border: none; font-size: 1.5rem; cursor: pointer; color: var(--text-muted);">✕</button>
            </div>
            <div style="display: flex; flex-direction: column;">
                <div class="modal-bubble-user" id="modalUserMsg"></div>
                <div class="modal-bubble-ai" id="modalAiMsg"></div>
            </div>
        </div>
    </div>

    <script>
        function checkEnter(event) {
            if (event.key === "Enter") sendMessage();
        }

        function sendMessage() {
            const input = document.getElementById('userInput');
            const message = input.value.trim();
            if (!message) return;

            appendBubble(message, 'user');
            input.value = '';

            const loadingId = appendBubble('Thinking...', 'ai', true);

            const params = new URLSearchParams();
            params.append('message', message);

            fetch('<%= request.getContextPath() %>/chat', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: params
            })
            .then(res => res.json())
            .then(data => {
                removeLoadingBubble(loadingId);
                appendBubble(data.reply, 'ai');
                // Instantly add this exchange to the history sidebar
                addToHistorySidebar(message, data.reply);
            })
            .catch(err => {
                removeLoadingBubble(loadingId);
                appendBubble("I'm sorry, I'm having trouble connecting right now. Make sure the backend servers are running.", 'ai');
                console.error(err);
            });
        }

        let bubbleCount = 0;
        function appendBubble(text, sender, isLoading = false) {
            const chatMessages = document.getElementById('chatMessages');
            const bubble = document.createElement('div');
            bubbleCount++;
            const id = 'bubble-' + bubbleCount;
            bubble.id = id;
            bubble.className = 'chat-bubble ' + (sender === 'user' ? 'chat-bubble-user' : 'chat-bubble-ai');
            bubble.innerText = text;
            chatMessages.appendChild(bubble);
            chatMessages.scrollTop = chatMessages.scrollHeight;
            return id;
        }

        function removeLoadingBubble(id) {
            const bubble = document.getElementById(id);
            if (bubble) bubble.remove();
        }

        // Chat History Modal
        function openModal(userMsg, aiMsg) {
            document.getElementById('modalUserMsg').innerText = userMsg;
            document.getElementById('modalAiMsg').innerText = aiMsg;
            document.getElementById('chatModal').classList.add('active');
        }

        function closeModal() {
            document.getElementById('chatModal').classList.remove('active');
        }

        function closeModalOnOverlay(event) {
            if (event.target === document.getElementById('chatModal')) {
                closeModal();
            }
        }

        // Delegated click handler for server-rendered history items (uses data-* attributes)
        document.addEventListener('click', function(e) {
            var item = e.target.closest('.history-clickable');
            if (item) {
                var userMsg = item.getAttribute('data-user');
                var aiMsg   = item.getAttribute('data-ai');
                openModal(userMsg, aiMsg);
            }
        });


        // Dynamically add a new chat exchange to the history sidebar in real-time
        function addToHistorySidebar(userMsg, aiReply) {
            // Remove "no history" placeholder if present
            const noHistoryMsg = document.getElementById('noHistoryPlaceholder');
            if (noHistoryMsg) noHistoryMsg.remove();

            // Create or get the chat history panel container
            let panel = document.getElementById('chatHistoryPanel');
            if (!panel) {
                // First time: create the panel
                panel = document.createElement('div');
                panel.id = 'chatHistoryPanel';
                panel.className = 'chat-history-panel';
                const container = document.getElementById('historyContainer');
                container.appendChild(panel);
            }

            const now = new Date();
            const timeStr = now.getFullYear() + '-' +
                String(now.getMonth()+1).padStart(2,'0') + '-' +
                String(now.getDate()).padStart(2,'0') + ' ' +
                String(now.getHours()).padStart(2,'0') + ':' +
                String(now.getMinutes()).padStart(2,'0');

            const truncate = function(str, n) { return str.length > n ? str.substring(0, n) + '...' : str; };

            const item = document.createElement('div');
            item.className = 'chat-history-item history-clickable';
            item.setAttribute('data-user', userMsg);
            item.setAttribute('data-ai',   aiReply);

            const uDiv = document.createElement('div');
            uDiv.className = 'chat-user-msg';
            uDiv.textContent = '\ud83d\ude4b ' + truncate(userMsg, 60);

            const aDiv = document.createElement('div');
            aDiv.className = 'chat-ai-reply';
            aDiv.textContent = '\ud83e\udd16 ' + truncate(aiReply, 70);

            const tDiv = document.createElement('div');
            tDiv.className = 'chat-time';
            tDiv.textContent = '\ud83d\udd50 ' + timeStr;

            item.appendChild(uDiv);
            item.appendChild(aDiv);
            item.appendChild(tDiv);

            // Prepend so newest is on top
            panel.insertBefore(item, panel.firstChild);
        }
    </script>
</body>
</html>
