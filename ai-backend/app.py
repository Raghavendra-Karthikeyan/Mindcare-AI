import os
import json
import re
from flask import Flask, request, jsonify
from flask_cors import CORS
from dotenv import load_dotenv
import google.generativeai as genai

load_dotenv()

app = Flask(__name__)
CORS(app)

# Initialize Gemini API
api_key = os.getenv("GEMINI_API_KEY")
has_gemini = False

if api_key and api_key.strip():
    try:
        genai.configure(api_key=api_key)
        has_gemini = True
        print("Gemini API successfully configured.")
    except Exception as e:
        print(f"Error configuring Gemini API: {e}. Falling back to Mock mode.")

# Safety Keywords check for extreme distress
CRISIS_KEYWORDS = [
    r"\bsuicid", r"\bself[- ]harm\b", r"\bkill myself\b", r"\bend my life\b",
    r"\bwant to die\b", r"\bcutting\b", r"\bhurt myself\b"
]

def check_crisis(text):
    for pattern in CRISIS_KEYWORDS:
        if re.search(pattern, text.lower()):
            return True
    return False

CRISIS_RESPONSE = (
    "It sounds like you are going through an incredibly difficult time, and I want to support you, "
    "but I am an AI, and I cannot replace professional support. Please know that you are not alone. "
    "If you are feeling overwhelmed, please reach out to someone who can help:\n\n"
    "• Suicide & Crisis Lifeline: Call or text 988 (Available 24/7, free, and confidential)\n"
    "• Crisis Text Line: Text HOME to 741741\n"
    "• Campus Counseling Center or a trusted professional/family member.\n\n"
    "Please reach out to one of these resources right away."
)

@app.route("/analyze_journal", methods=["POST"])
def analyze_journal():
    data = request.get_json() or {}
    content = data.get("content", "").strip()
    
    if not content:
        return jsonify({"sentiment": "Neutral", "dominant_emotion": "Calm"}), 200

    if has_gemini:
        try:
            model = genai.GenerativeModel("gemini-3.5-flash")
            prompt = (
                f"Analyze the sentiment and dominant emotion of the following journal entry written by a college student.\n"
                f"Journal Entry: \"{content}\"\n\n"
                f"Respond ONLY with a valid JSON object in this format:\n"
                f"{{\n"
                f"  \"sentiment\": \"Positive\" or \"Neutral\" or \"Negative\",\n"
                f"  \"dominant_emotion\": \"Happy\" or \"Sad\" or \"Anxious\" or \"Stressed\" or \"Angry\" or \"Calm\"\n"
                f"}}\n"
                f"Do not include any markdown backticks, explanations, or extra text."
            )
            response = model.generate_content(prompt)
            clean_text = response.text.replace("```json", "").replace("```", "").strip()
            result = json.loads(clean_text)
            return jsonify(result), 200
        except Exception as e:
            print(f"Gemini Journal analysis failed: {e}. Using local heuristic analyzer.")

    # Local Heuristic Analyzer (Fallback)
    content_lower = content.lower()
    sentiment = "Neutral"
    dominant_emotion = "Calm"
    
    sad_words = ["sad", "depressed", "lonely", "cry", "crying", "hurt", "grief", "broken", "pain"]
    anxious_words = ["anxious", "worry", "worried", "scared", "fear", "panic", "nervous", "exam", "test"]
    stressed_words = ["stress", "stressed", "overwhelmed", "tired", "exhausted", "pressure", "busy", "cannot cope"]
    angry_words = ["angry", "mad", "hate", "furious", "annoyed", "frustrated", "pissed"]
    happy_words = ["happy", "glad", "joy", "excited", "good", "great", "wonderful", "love", "smile"]
    
    if any(w in content_lower for w in sad_words):
        sentiment = "Negative"
        dominant_emotion = "Sad"
    elif any(w in content_lower for w in stressed_words):
        sentiment = "Negative"
        dominant_emotion = "Stressed"
    elif any(w in content_lower for w in anxious_words):
        sentiment = "Negative"
        dominant_emotion = "Anxious"
    elif any(w in content_lower for w in angry_words):
        sentiment = "Negative"
        dominant_emotion = "Angry"
    elif any(w in content_lower for w in happy_words):
        sentiment = "Positive"
        dominant_emotion = "Happy"
        
    return jsonify({"sentiment": sentiment, "dominant_emotion": dominant_emotion}), 200

@app.route("/chat", methods=["POST"])
def chat():
    data = request.get_json() or {}
    message = data.get("message", "").strip()
    history = data.get("history", []) # List of dicts: [{"role": "user", "parts": ["..."]}, {"role": "model", "parts": ["..."]}]
    
    if not message:
        return jsonify({"response": "I'm listening. Tell me what's on your mind."}), 200

    # Crisis check
    if check_crisis(message):
        return jsonify({"response": CRISIS_RESPONSE}), 200

    if has_gemini:
        try:
            # Format history for Gemini SDK
            # Gemini expects chat history in the format: [{"role": "user", "parts": ["..."]}]
            formatted_history = []
            for h in history:
                role = "user" if h.get("role") == "user" else "model"
                formatted_history.append({
                    "role": role,
                    "parts": [h.get("content", "")]
                })
            
            system_instruction = (
                "You are MindCare AI, a gentle, empathetic, and supportive emotional well-being assistant for college students. "
                "Speak in a warm, caring, and active-listening tone. Do not give medical or psychiatric diagnoses. "
                "If the student shows signs of self-harm, suicide, or extreme psychological crisis, you MUST gently urge them to seek human professional help. "
                "Keep your responses concise, comforting, and conversational (1-3 short paragraphs max)."
            )
            
            model = genai.GenerativeModel(
                model_name="gemini-3.5-flash",
                system_instruction=system_instruction
            )
            
            # Start chat session
            chat_session = model.start_chat(history=formatted_history)
            response = chat_session.send_message(message)
            return jsonify({"response": response.text}), 200
        except Exception as e:
            print(f"Gemini Chat failed: {e}. Using local heuristic responder.")

    # Local Heuristic Chat (Fallback)
    message_lower = message.lower()
    import random
    
    # Helper to check exact word boundary matches
    def has_word(words, text):
        for w in words:
            if re.search(r'\b' + re.escape(w) + r'\b', text):
                return True
        return False

    # Extract the last assistant message to maintain conversational continuity
    last_assistant_msg = ""
    if history:
        for h in reversed(history):
            if h.get("role") == "model":
                last_assistant_msg = h.get("content", "")
                break

    # Contextual check based on the previous conversation history
    if has_word(["thank u", "thank you", "thanks"], message_lower):
        response_text = "You are very welcome! I'm always here whenever you need a safe space to talk or just vent. Take care of yourself."
    
    elif has_word(["cherish", "encourage", "support", "positive", "cheer", "comfort", "motivation"], message_lower):
        response_text = "You are doing the best you can, and that is more than enough. Remember to be gentle with yourself. You have overcome hard days before, and you will get through this too. I believe in you! 🌿"
        
    elif "impacting your week" in last_assistant_msg.lower():
        response_text = f"I'm really sorry to hear that it has been feeling {message}. Nobody should have to carry that weight alone. What's been the hardest part for you this week?"

    elif "how are you feeling today" in last_assistant_msg.lower() and len(message.split()) <= 4:
        response_text = f"I hear you. Saying you feel '{message}' is a good first step. Would you like to tell me a bit more about what's making you feel that way?"

    # Expanded Heuristics with Word Boundaries
    elif has_word(["hello", "hi", "hey", "greetings"], message_lower):
        response_text = "Hello! I'm MindCare AI. I'm here to offer a safe, judgment-free space for you. How are you feeling today?"
        
    elif has_word(["sad", "lonely", "cry", "depressed", "pain", "grief", "breakup", "broken", "gf", "bf"], message_lower):
        response_text = "I'm really sorry you're feeling down. It's completely okay to feel sad or lonely. Remember to be gentle with yourself. Would you like to share what's causing this feeling, or would you prefer a breathing exercise suggestion?"
        
    elif has_word(["stress", "exam", "tired", "exhausted", "overwhelmed", "grade", "marks", "scold", "teacher", "parent"], message_lower):
        response_text = "Academic or life pressure can feel incredibly heavy. Please remember that your wellness matters much more than your grades or performance. Try taking a slow, 5-minute break. Would you like some tips on managing study stress?"
        
    elif has_word(["anxious", "worry", "panic", "scared", "fear", "nervous"], message_lower):
        response_text = "Take a slow, deep breath. Inhale for 4 seconds, hold for 4, and release for 4. Anxiety can make us feel out of control, but you are safe here. Can we try a simple grounding exercise together?"
        
    elif has_word(["happy", "glad", "joy", "excited", "good", "great", "wonderful", "awesome"], message_lower):
        happy_responses = [
            "That is wonderful to hear! I'm so glad things are going well. What made your day so positive?",
            "It's fantastic that you are feeling good. Celebrating our wins, big or small, is a great self-care practice! Tell me more about it.",
            "I'm thrilled to hear that! Keep spreading that positive energy. What has brought you this joy today?"
        ]
        response_text = random.choice(happy_responses)
        
    elif has_word(["angry", "mad", "hate", "frustrated", "annoyed", "fool", "punda"], message_lower):
        response_text = "I hear your frustration. It is completely valid to feel angry or annoyed. Sometimes letting it out helps. What's causing this intense feeling?"
        
    else:
        general_responses = [
            "Thank you for sharing that with me. I'm here to listen. Can you tell me a bit more about how that is affecting you?",
            "I appreciate you opening up. How has this been impacting your week?",
            "I'm listening. It takes courage to put feelings into words. What's been on your mind most today?",
            "Thank you for venting. I'm here to support you in whatever way you need. Tell me more, if you'd like.",
            "I hear you. If you need to talk, I'm here. How can I help you navigate this feeling right now?"
        ]
        response_text = random.choice(general_responses)

    return jsonify({"response": response_text}), 200

@app.route("/recommend", methods=["POST"])
def recommend():
    data = request.get_json() or {}
    emotion = data.get("emotion", "Calm")
    
    recommendations = {
        "Sad": {
            "title": "Heartwarming Self-Care",
            "activities": [
                "Write down 3 things you are grateful for today.",
                "Take a warm 10-minute shower or drink a soothing cup of tea.",
                "Step outside and find a quiet spot to feel the sunshine."
            ],
            "resource": "Gratitude Journaling Guideline"
        },
        "Stressed": {
            "title": "Tension Release & Reset",
            "activities": [
                "Practice the 4-7-8 breathing exercise (inhale for 4s, hold for 7s, exhale for 8s).",
                "Do a gentle 5-minute neck and shoulder stretch.",
                "Listen to a calming nature soundtrack (rain or forest sounds)."
            ],
            "resource": "4-7-8 Breathing Guide"
        },
        "Anxious": {
            "title": "Grounding and Centering",
            "activities": [
                "Use the 5-4-3-2-1 method: identify 5 things you see, 4 you feel, 3 you hear, 2 you smell, 1 you taste.",
                "Splash cold water on your face to stimulate the vagus nerve.",
                "Hold a cold or warm object and focus entirely on its texture and temperature."
            ],
            "resource": "5-4-3-2-1 Sensory Grounding Tutorial"
        },
        "Angry": {
            "title": "Energy Redirection",
            "activities": [
                "Do 20 jumping jacks or a brisk walk to release physical tension.",
                "Scribble your anger out on a piece of paper, then shred or tear it up.",
                "Exhale slowly and repeat a soothing phrase: 'This feeling will pass.'"
            ],
            "resource": "Constructive Anger Outlets"
        },
        "Happy": {
            "title": "Savor the Moment",
            "activities": [
                "Write down what made you happy so you can remember it on low days.",
                "Share your positive news or joy with a friend or family member.",
                "Do something kind for someone else to spread the positive energy."
            ],
            "resource": "Savoring Positive Emotions Guide"
        },
        "Calm": {
            "title": "Mindful Maintenance",
            "activities": [
                "Spend 5 minutes in silent meditation focusing on your breath.",
                "Reflect on a goal or intention for the rest of your week.",
                "Read a chapter of a book or listen to an interesting podcast."
            ],
            "resource": "Mindful Reflection Practices"
        }
    }
    
    rec = recommendations.get(emotion, recommendations["Calm"])
    return jsonify(rec), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
