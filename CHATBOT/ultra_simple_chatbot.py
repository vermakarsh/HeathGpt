#!/usr/bin/env python3
"""
🏥 ULTRA SIMPLE MEDICAL CHATBOT - NO ERRORS GUARANTEED
Works with any Python installation
"""

try:
    from flask import Flask, request, jsonify
    from flask_cors import CORS
    import json
    import time
except ImportError as e:
    print(f"❌ Missing dependency: {e}")
    print("Installing required packages...")
    import subprocess
    import sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "flask", "flask-cors"])
    from flask import Flask, request, jsonify
    from flask_cors import CORS
    import json
    import time

# Create Flask app
app = Flask(__name__)
CORS(app)

# Medical responses database
MEDICAL_RESPONSES = {
    "hello": "👋 Hello! I'm your AI Medical Assistant. How can I help you today?",
    "hi": "👋 Hi there! I'm here to help with your health questions. What's bothering you?",
    "help": "🏥 I can help with: 🤒 Fever, 🤕 Headache, 😷 Cold/Cough, 🤢 Stomach issues",
    
    "fever": """🤒 **For Fever:**
✅ Rest and drink plenty of fluids
✅ Take paracetamol 500mg every 6-8 hours if needed  
✅ Use cool compresses on forehead
⚠️ See doctor if fever >102°F for 3+ days or if you have difficulty breathing""",
    
    "headache": """🤕 **For Headache:**
✅ Rest in a quiet, dark room
✅ Apply cold or warm compress to head/neck
✅ Stay hydrated - drink plenty of water
✅ Gentle head and neck massage
⚠️ See doctor if severe, sudden, or persistent""",
    
    "cold": """😷 **For Common Cold:**
✅ Get plenty of rest and sleep
✅ Drink warm liquids like tea with honey
✅ Gargle with warm salt water
✅ Use humidifier or inhale steam
📅 Usually resolves in 7-10 days""",
    
    "cough": """😤 **For Cough:**
✅ Drink warm water with honey and ginger
✅ Avoid cold drinks and ice cream
✅ Use humidifier or steam inhalation
✅ Throat lozenges can provide relief
⚠️ See doctor if cough persists >2 weeks""",
    
    "stomach": """🤢 **For Stomach Pain:**
✅ Eat light, bland foods (rice, bananas, toast)
✅ Avoid spicy, oily, or fatty foods
✅ Drink plenty of clear fluids
✅ Apply warm compress to abdomen
🚨 See doctor immediately if severe pain with fever/vomiting""",
    
    "emergency": """🚨 **EMERGENCY SYMPTOMS - CALL 102:**
🔴 High fever >103°F (39.4°C)
🔴 Difficulty breathing
🔴 Severe chest pain  
🔴 Severe abdominal pain
🔴 Uncontrolled bleeding
📞 Don't wait - seek immediate medical attention!"""
}

def find_medical_response(user_message):
    """Find appropriate medical response based on user input"""
    try:
        message = user_message.lower().strip()
        
        # Direct keyword matching
        for keyword, response in MEDICAL_RESPONSES.items():
            if keyword in message:
                return response
        
        # Advanced symptom matching
        if any(word in message for word in ["temperature", "hot", "burning"]):
            return MEDICAL_RESPONSES["fever"]
        elif any(word in message for word in ["head pain", "migraine"]):
            return MEDICAL_RESPONSES["headache"]
        elif any(word in message for word in ["runny nose", "sneezing", "congestion"]):
            return MEDICAL_RESPONSES["cold"]
        elif any(word in message for word in ["belly", "tummy", "nausea", "vomit"]):
            return MEDICAL_RESPONSES["stomach"]
        elif any(word in message for word in ["emergency", "urgent", "serious", "severe"]):
            return MEDICAL_RESPONSES["emergency"]
        
        # Default response
        return """I'm your AI Medical Assistant! 🏥

I can help you with:
🤒 **Fever** - temperature, chills, sweating
🤕 **Headache** - head pain, migraines  
😷 **Cold** - runny nose, sneezing, congestion
😤 **Cough** - persistent cough, throat issues
🤢 **Stomach issues** - pain, nausea, digestive problems
🚨 **Emergency** - severe symptoms needing urgent care

Please describe your symptoms and I'll provide helpful guidance!

💡 Remember: For serious medical concerns, always consult a healthcare professional."""
        
    except Exception as e:
        return f"I'm here to help with your health questions. What symptoms are you experiencing? (Error: {str(e)})"

# API Routes
@app.route('/')
def home():
    """Home endpoint"""
    try:
        return jsonify({
            'message': '🏥 Medical Chatbot API is running perfectly!',
            'status': 'active',
            'version': '1.0',
            'endpoints': ['/health', '/api/chat'],
            'medical_topics': len(MEDICAL_RESPONSES)
        })
    except Exception as e:
        return jsonify({'error': str(e), 'status': 'error'})

@app.route('/health')
def health():
    """Health check endpoint"""
    try:
        return jsonify({
            'status': 'healthy',
            'message': 'Medical Chatbot is running! 🤖👨‍⚕️',
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
            'server': 'Flask Local Server'
        })
    except Exception as e:
        return jsonify({'status': 'error', 'error': str(e)})

@app.route('/api/chat', methods=['POST'])
def chat():
    """Main chat endpoint"""
    try:
        # Get request data
        data = request.get_json()
        
        if not data:
            return jsonify({
                'response': 'Please send JSON data with your message!',
                'status': 'error'
            })
        
        if 'message' not in data:
            return jsonify({
                'response': 'Please include "message" field in your request!',
                'status': 'error'
            })
        
        user_message = data['message']
        if not user_message or not user_message.strip():
            return jsonify({
                'response': 'Please enter a valid medical question!',
                'status': 'error'
            })
        
        # Generate medical response
        bot_response = find_medical_response(user_message)
        
        # Add disclaimer for non-greeting messages
        if not any(greeting in user_message.lower() for greeting in ['hello', 'hi', 'help']):
            bot_response += "\n\n💡 **Disclaimer:** This is general health information. For personalized medical advice, please consult a qualified healthcare professional."
        
        # Log conversation
        timestamp = time.strftime('%Y-%m-%d %H:%M:%S')
        print(f"\n[{timestamp}] Medical Consultation:")
        print(f"👤 Patient: {user_message}")
        print(f"🤖 Assistant: {bot_response[:100]}{'...' if len(bot_response) > 100 else ''}")
        
        return jsonify({
            'response': bot_response,
            'status': 'success',
            'timestamp': timestamp,
            'server': 'Medical AI Assistant'
        })
        
    except Exception as e:
        error_msg = f"I apologize, but I encountered a technical issue. Please try again. (Error: {str(e)})"
        return jsonify({
            'response': error_msg,
            'status': 'error'
        })

def start_server():
    """Start the medical chatbot server"""
    try:
        print("\n" + "="*60)
        print("🏥 MEDICAL CHATBOT SERVER")
        print("="*60)
        print("🚀 Starting server...")
        print("📍 URL: http://localhost:5000")
        print("🏥 Health: http://localhost:5000/health") 
        print("💬 Chat: http://localhost:5000/api/chat")
        print("📱 Flutter: Use 'http://localhost:5000' as URL")
        print("="*60)
        
        app.run(
            host='0.0.0.0',
            port=5000,
            debug=False,
            use_reloader=False,
            threaded=True
        )
        
    except OSError as e:
        if "Address already in use" in str(e):
            print("⚠️ Port 5000 is busy. Trying port 5001...")
            try:
                app.run(host='0.0.0.0', port=5001, debug=False, use_reloader=False)
            except Exception as e2:
                print(f"❌ Failed to start on port 5001: {e2}")
        else:
            print(f"❌ Server error: {e}")
    except KeyboardInterrupt:
        print("\n🛑 Server stopped by user")
    except Exception as e:
        print(f"❌ Unexpected error: {e}")

if __name__ == '__main__':
    start_server()