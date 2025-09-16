# Simple Medical Chatbot - No Dependencies Issues
import json
import time
import socket

# Check if Flask is available
try:
    from flask import Flask, request, jsonify
    from flask_cors import CORS
    flask_available = True
except ImportError:
    print("❌ Flask not installed. Installing...")
    import subprocess
    import sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "flask", "flask-cors"])
    from flask import Flask, request, jsonify
    from flask_cors import CORS
    flask_available = True

# Create Flask app
app = Flask(__name__)
CORS(app)

# Medical Knowledge Database
medical_responses = {
    "hello": "👋 Hello! I'm your AI Medical Assistant. How can I help you today?",
    "hi": "👋 Hi there! I'm here to help with your health questions. What's bothering you?",
    "help": "🏥 I can help with: 🤒 Fever, 🤕 Headache, 😷 Cold/Cough, 🤢 Stomach issues, 💊 Medicine info",
    
    "fever": """🤒 **For Fever Treatment:**
✅ Rest and drink plenty of fluids (water, herbal tea)
✅ Take paracetamol 500mg every 6-8 hours if needed
✅ Use cool compresses on forehead
✅ Wear light clothing
✅ Room temperature should be cool

⚠️ **See doctor if:**
- Fever >102°F (38.9°C) for more than 3 days
- Difficulty breathing
- Severe headache
- Stiff neck""",
    
    "headache": """🤕 **For Headache Relief:**
✅ Rest in a quiet, dark room
✅ Apply cold or warm compress to head/neck
✅ Stay well hydrated
✅ Gentle head and neck massage
✅ Take paracetamol/ibuprofen as directed

⚠️ **See doctor if:**
- Severe or sudden onset
- With fever and stiff neck
- Vision problems
- Persistent for days""",
    
    "cold": """😷 **For Common Cold:**
✅ Get plenty of rest and sleep
✅ Drink warm liquids (tea with honey)
✅ Gargle with warm salt water
✅ Use humidifier or inhale steam
✅ Eat nutritious foods with vitamin C

📅 Usually resolves in 7-10 days
⚠️ See doctor if symptoms worsen after a week""",
    
    "cough": """😤 **For Cough Treatment:**
✅ Drink warm water with honey and ginger
✅ Avoid cold drinks and ice cream
✅ Use humidifier or steam inhalation
✅ Throat lozenges can provide relief
✅ Stay hydrated

⚠️ **See doctor if:**
- Cough persists >2-3 weeks
- Blood in cough
- High fever
- Difficulty breathing""",
    
    "stomach": """🤢 **For Stomach Pain:**
✅ Eat light, bland foods (rice, bananas, toast)
✅ Avoid spicy, oily, or fatty foods
✅ Drink plenty of clear fluids
✅ Apply warm compress to abdomen
✅ Try ginger tea for nausea

🚨 **URGENT - See doctor immediately if:**
- Severe persistent pain
- Pain with fever/vomiting
- Blood in stool/vomit
- Signs of dehydration""",
    
    "medicine": """💊 **Medicine Safety Guidelines:**
✅ Always take with water
✅ Follow prescribed dosage exactly
✅ Complete full course as directed
✅ Take at recommended times
✅ Store properly

⚠️ **Important:**
- Never self-medicate
- Always consult doctor first
- Check expiry dates
- Report side effects""",
    
    "emergency": """🚨 **EMERGENCY SYMPTOMS - CALL 102:**
🔴 High fever >103°F (39.4°C)
🔴 Difficulty breathing/shortness of breath
🔴 Severe chest pain
🔴 Severe abdominal pain
🔴 Sudden severe headache
🔴 Signs of stroke (face drooping, arm weakness)
🔴 Uncontrolled bleeding
🔴 Loss of consciousness
🔴 Severe allergic reactions

📞 **Don't wait - seek immediate medical attention!**""",
    
    "water": """💧 **Daily Water Intake:**
✅ 8-10 glasses (2-3 liters) per day
✅ More if exercising or hot weather
✅ Check urine color (pale yellow = good hydration)
✅ Spread intake throughout the day

💡 **Signs of dehydration:**
- Dark yellow urine
- Dry mouth/skin
- Fatigue
- Dizziness""",
    
    "exercise": """🏃‍♂️ **Healthy Exercise Routine:**
✅ 30 minutes moderate activity daily
✅ Walking, cycling, swimming
✅ Start slow and increase gradually
✅ Include strength training 2x/week
✅ Stretch before and after

💡 **Benefits:**
- Better heart health
- Improved mood
- Better sleep
- Weight management""",
    
    "sleep": """😴 **Good Sleep Habits:**
✅ 7-9 hours nightly for adults
✅ Same bedtime and wake time daily
✅ Cool, dark, quiet room
✅ No screens 1 hour before bed
✅ Avoid caffeine late in day
✅ Regular exercise (but not before bed)

💡 **For better sleep:**
- Comfortable mattress
- Relaxation techniques
- Light evening snack if hungry""",
    
    "stress": """🧘‍♂️ **Stress Management:**
✅ Deep breathing exercises
✅ Regular physical activity
✅ Talk to friends/family
✅ Meditation or mindfulness
✅ Adequate sleep
✅ Healthy diet

💡 **When to seek help:**
- Anxiety interfering with daily life
- Persistent worry
- Sleep problems
- Physical symptoms""",
    
    "diabetes": """🍎 **Diabetes Management:**
✅ Follow prescribed diet plan
✅ Monitor blood sugar regularly
✅ Take medications as prescribed
✅ Regular exercise routine
✅ Maintain healthy weight
✅ Stay hydrated
✅ Regular medical check-ups

⚠️ **Watch for:**
- High/low blood sugar symptoms
- Slow healing wounds
- Vision changes"""
}

# Global variables
conversation_history = []
server_stats = {
    'start_time': time.time(),
    'total_requests': 0,
    'successful_responses': 0
}

def find_medical_response(user_input):
    """Find the best medical response based on user input"""
    user_text = user_input.lower().strip()
    
    # Direct keyword matching
    for keyword, response in medical_responses.items():
        if keyword in user_text:
            return response
    
    # Advanced symptom matching
    symptom_keywords = {
        "temperature": "fever",
        "hot": "fever",
        "burning": "fever",
        "head pain": "headache",
        "head hurt": "headache",
        "migraine": "headache",
        "runny nose": "cold",
        "sneezing": "cold",
        "congestion": "cold",
        "throat hurt": "cold",
        "sore throat": "cold",
        "belly pain": "stomach",
        "tummy ache": "stomach",
        "abdominal": "stomach",
        "nausea": "stomach",
        "vomit": "stomach",
        "can't sleep": "sleep",
        "insomnia": "sleep",
        "sleepless": "sleep",
        "worried": "stress",
        "anxiety": "stress",
        "panic": "stress",
        "blood sugar": "diabetes",
        "diabetic": "diabetes"
    }
    
    for phrase, symptom in symptom_keywords.items():
        if phrase in user_text and symptom in medical_responses:
            return medical_responses[symptom]
    
    # Default helpful response
    return """I'm your AI Medical Assistant! 🏥

I can help you with:
🤒 **Symptoms:** fever, headache, cold, cough, stomach pain
💊 **Medicine:** safety guidelines and information  
🏃‍♂️ **Health:** exercise, diet, sleep, stress management
🚨 **Emergency:** recognizing serious symptoms

**Please describe your symptoms or health concern, and I'll provide helpful guidance!**

💡 *Remember: For serious medical issues, always consult a healthcare professional.*

What can I help you with today?"""

# API Routes
@app.route('/', methods=['GET'])
def home():
    uptime = int(time.time() - server_stats['start_time'])
    return jsonify({
        'message': '🏥 Medical Chatbot API - Working Perfectly!',
        'status': 'healthy',
        'version': '1.0',
        'uptime_seconds': uptime,
        'total_requests': server_stats['total_requests'],
        'success_rate': f"{(server_stats['successful_responses']/max(server_stats['total_requests'],1)*100):.1f}%",
        'endpoints': {
            'chat': 'POST /api/chat',
            'health': 'GET /health'
        },
        'medical_topics': len(medical_responses),
        'usage': 'Send POST to /api/chat with {"message": "your health question"}'
    })

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({
        'status': 'healthy',
        'message': 'Medical Chatbot is running perfectly! 🤖👨‍⚕️',
        'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
        'uptime': int(time.time() - server_stats['start_time']),
        'medical_knowledge': f"{len(medical_responses)} topics available",
        'server_info': 'Flask Local Server',
        'ready': True
    })

@app.route('/api/chat', methods=['POST'])
def chat_api():
    try:
        # Update request counter
        server_stats['total_requests'] += 1
        
        # Get request data
        data = request.get_json()
        
        if not data:
            return jsonify({
                'response': 'Please send JSON data with your message!',
                'status': 'error',
                'example': '{"message": "I have fever"}'
            }), 400
        
        if 'message' not in data:
            return jsonify({
                'response': 'Please include "message" field in your request!',
                'status': 'error',
                'example': '{"message": "I have fever"}'
            }), 400
        
        user_message = data['message'].strip()
        
        if not user_message:
            return jsonify({
                'response': 'Please enter a valid medical question!',
                'status': 'error'
            }), 400
        
        # Generate medical response
        medical_advice = find_medical_response(user_message)
        
        # Add disclaimer for medical advice
        if not any(greeting in user_message.lower() for greeting in ['hello', 'hi', 'help']):
            medical_advice += "\n\n💡 **Disclaimer:** This is general health information. For personalized medical advice, please consult a qualified healthcare professional."
        
        # Log conversation
        conversation_log = {
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
            'user_input': user_message,
            'response_preview': medical_advice[:100] + '...' if len(medical_advice) > 100 else medical_advice,
            'request_id': server_stats['total_requests']
        }
        conversation_history.append(conversation_log)
        
        # Keep only last 50 conversations
        if len(conversation_history) > 50:
            conversation_history.pop(0)
        
        # Update success counter
        server_stats['successful_responses'] += 1
        
        # Console logging
        print(f"\n{'='*60}")
        print(f"🕒 {conversation_log['timestamp']} | Request #{conversation_log['request_id']}")
        print(f"👤 User: {user_message}")
        print(f"🤖 Bot: {medical_advice[:150]}{'...' if len(medical_advice) > 150 else ''}")
        print(f"✅ Response sent successfully")
        
        # Return response
        return jsonify({
            'response': medical_advice,
            'status': 'success',
            'timestamp': conversation_log['timestamp'],
            'request_id': conversation_log['request_id'],
            'server': 'Local Medical AI'
        })
        
    except Exception as e:
        error_msg = f"Server error: {str(e)}"
        print(f"❌ ERROR: {error_msg}")
        
        return jsonify({
            'response': 'I apologize, but I encountered a technical issue. Please try again, or consult a healthcare professional for immediate medical needs.',
            'status': 'error',
            'error_type': 'server_error',
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S')
        }), 500

def check_port_availability(port):
    """Check if port is available"""
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    result = sock.connect_ex(('localhost', port))
    sock.close()
    return result != 0

def start_medical_server():
    """Start the medical chatbot server"""
    try:
        port = 5000
        
        # Check if port is available
        if not check_port_availability(port):
            print(f"⚠️ Port {port} is busy. Trying port {port+1}...")
            port = 5001
        
        print("\n" + "="*70)
        print("🏥 MEDICAL CHATBOT SERVER STARTING...")
        print("="*70)
        print(f"🔗 Server URL: http://localhost:{port}")
        print(f"🏥 Health Check: http://localhost:{port}/health") 
        print(f"💬 Chat API: http://localhost:{port}/api/chat")
        print(f"📊 Medical Knowledge: {len(medical_responses)} topics loaded")
        print(f"🚀 Server ready for medical consultations!")
        print("="*70)
        print(f"📱 **FLUTTER APP: Use 'http://localhost:{port}' as chatbot URL**")
        print("="*70)
        print("🔥 Server logs will appear below...")
        print("="*70 + "\n")
        
        # Start Flask server
        app.run(
            host='0.0.0.0', 
            port=port, 
            debug=False,  # Disable debug to avoid restart loops
            use_reloader=False  # Disable auto-reload
        )
        
    except KeyboardInterrupt:
        print("\n🛑 Server stopped by user")
    except Exception as e:
        print(f"❌ Failed to start server: {e}")
        print("\n🔧 Troubleshooting:")
        print("1. Make sure Flask is installed: pip install flask flask-cors")
        print("2. Check if port 5000 is free")
        print("3. Try running as administrator")

if __name__ == '__main__':
    start_medical_server()