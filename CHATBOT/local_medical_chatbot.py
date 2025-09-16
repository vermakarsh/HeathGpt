# ===========================================
# 🏥 LOCAL MEDICAL CHATBOT (NO NGROK NEEDED)
# ===========================================

from flask import Flask, request, jsonify
from flask_cors import CORS
import time

app = Flask(__name__)
CORS(app)  

# Medical knowledge base
medical_knowledge = {
    "hello": "👋 Hello! I'm your AI Medical Assistant. How can I help you today?",
    "hi": "👋 Hi there! I'm here to help with your health questions. What's bothering you?",
    "help": "🏥 I can help with: 🤒 Fever, 🤕 Headache, 😷 Cold/Cough, 🤢 Stomach issues, 💊 Medicine info, 🏃‍♂️ Health tips",
    
    "fever": "🤒 For fever:\n✅ Rest and drink plenty of fluids\n✅ Take paracetamol 500mg every 6-8 hours\n✅ Use cool compresses\n⚠️ If fever >102°F for 3+ days, see doctor immediately!",
    
    "headache": "🤕 For headache:\n✅ Rest in quiet, dark room\n✅ Apply cold/warm compress\n✅ Stay hydrated\n✅ Gentle massage\n⚠️ If severe or persistent, consult doctor",
    
    "cold": "😷 For common cold:\n✅ Rest and sleep well\n✅ Warm water gargles\n✅ Steam inhalation\n✅ Honey + ginger tea\n📅 Usually resolves in 7-10 days",
    
    "cough": "😤 For cough:\n✅ Warm water with honey\n✅ Avoid cold drinks\n✅ Steam inhalation\n⚠️ If persistent >2 weeks, see doctor",
    
    "stomach": "🤢 For stomach pain:\n✅ Light, bland diet\n✅ Avoid spicy food\n✅ Drink warm water\n🚨 Severe pain? See doctor immediately!",
    
    "medicine": "💊 Medicine tips:\n✅ Take with water\n✅ Follow prescribed dosage\n✅ Complete full course\n⚠️ Always consult doctor first",
    
    "water": "💧 Daily water: 8-10 glasses (2-3 liters)\n✅ More if exercising\n✅ Check urine color (pale yellow = good)",
    
    "exercise": "🏃‍♂️ Daily exercise:\n✅ 30 minutes moderate activity\n✅ Walking, cycling, swimming\n✅ Start slow, increase gradually",
    
    "sleep": "😴 Good sleep:\n✅ 7-9 hours nightly\n✅ Same bedtime daily\n✅ Cool, dark room\n✅ No screens before bed",
    
    "emergency": "🚨 EMERGENCY SIGNS:\n🔴 High fever >103°F\n🔴 Difficulty breathing\n🔴 Chest pain\n📞 CALL 102 immediately!",
    
    "anxiety": "🧘‍♂️ For anxiety:\n✅ Deep breathing exercises\n✅ Regular exercise\n✅ Talk to friends/family\n✅ Consider professional help if severe",
    
    "diabetes": "🍎 Diabetes management:\n✅ Follow prescribed diet\n✅ Monitor blood sugar\n✅ Take medications as directed\n✅ Regular exercise\n✅ Regular doctor visits"
}

conversation_history = []

def find_best_response(user_question):
    """Find best matching response"""
    user_q = user_question.lower().strip()
    
    # Direct keyword matching
    for keyword, response in medical_knowledge.items():
        if keyword in user_q:
            return response
    
    # Symptom mapping
    symptom_map = {
        "temperature": "fever", "hot": "fever",
        "head pain": "headache", "head hurt": "headache",
        "runny nose": "cold", "sneezing": "cold",
        "throat pain": "cold", "sore throat": "cold",
        "belly pain": "stomach", "tummy ache": "stomach",
        "can't sleep": "sleep", "sleepless": "sleep",
        "worried": "anxiety", "stress": "anxiety",
        "sugar": "diabetes", "blood sugar": "diabetes"
    }
    
    for phrase, symptom in symptom_map.items():
        if phrase in user_q and symptom in medical_knowledge:
            return medical_knowledge[symptom]
    
    # Default response
    return """I'm your AI medical assistant! 🏥 I can help you with:

🤒 Common symptoms: fever, headache, cold, cough
🤢 Digestive issues: stomach pain, nausea
😴 Sleep and mental health: insomnia, anxiety
💊 Medicine guidance and emergency signs

Please describe your symptoms, and I'll provide helpful guidance!

What can I help you with today?"""

@app.route('/', methods=['GET'])
def home():
    return jsonify({
        'message': '🏥 Local Medical Chatbot is running!',
        'status': 'active',
        'version': '1.0',
        'url': 'http://localhost:5000',
        'endpoints': {
            'chat': '/api/chat',
            'health': '/health'
        },
        'knowledge_base': f"{len(medical_knowledge)} medical topics",
        'total_conversations': len(conversation_history)
    })

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({
        'status': 'healthy',
        'message': 'Local Medical Chatbot is running perfectly! 🤖👨‍⚕️',
        'uptime': time.time(),
        'knowledge_entries': len(medical_knowledge),
        'conversations': len(conversation_history),
        'server_type': 'Local Flask Server'
    })

@app.route('/api/chat', methods=['POST'])
def chat():
    try:
        data = request.get_json()
        
        if not data or 'message' not in data:
            return jsonify({
                'response': 'Please send a message!',
                'status': 'error'
            }), 400
        
        user_message = data['message'].strip()
        if not user_message:
            return jsonify({
                'response': 'Please enter a valid medical question!',
                'status': 'error'
            }), 400
        
        # Generate response
        bot_response = find_best_response(user_message)
        
        # Add medical disclaimer
        if not any(greet in user_message.lower() for greet in ['hello', 'hi', 'help']):
            bot_response += "\n\n💡 Remember: This is general guidance. For serious concerns, please consult a healthcare professional."
        
        # Log conversation
        log_entry = {
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
            'user_message': user_message,
            'bot_response': bot_response[:100] + '...' if len(bot_response) > 100 else bot_response
        }
        conversation_history.append(log_entry)
        
        # Console log
        print(f"\n{'='*50}")
        print(f"🕒 {log_entry['timestamp']}")
        print(f"👤 User: {user_message}")
        print(f"🤖 Bot: {bot_response[:100]}{'...' if len(bot_response) > 100 else ''}")
        
        return jsonify({
            'response': bot_response,
            'status': 'success',
            'timestamp': log_entry['timestamp'],
            'server': 'Local Flask'
        })
        
    except Exception as e:
        print(f"❌ ERROR: {e}")
        return jsonify({
            'response': 'Sorry, I encountered a technical issue. Please try again!',
            'status': 'error'
        }), 500

if __name__ == '__main__':
    print("\n" + "="*60)
    print("🏥 LOCAL MEDICAL CHATBOT STARTING...")
    print("="*60)
    print(f"🔗 Local URL: http://localhost:5000")
    print(f"🏥 Health Check: http://localhost:5000/health") 
    print(f"💬 Chat API: http://localhost:5000/api/chat")
    print(f"✅ Medical knowledge: {len(medical_knowledge)} topics loaded")
    print(f"🚀 Server ready for medical consultations!")
    print("="*60)
    print("📱 Flutter App: Use 'http://localhost:5000' as URL")
    print("="*60 + "\n")
    
    app.run(host='0.0.0.0', port=5000, debug=True)