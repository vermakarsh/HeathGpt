#!/usr/bin/env python3
"""
🏥 HealthGPT Medical Chatbot - UNIFIED & SORTED
================================================
Single file with ALL medical chatbot functionality
No confusion, everything organized in one place!

Author: HealthGPT Team
Last Updated: September 2025
"""

import json
import time
import socket
import os
from datetime import datetime

# Auto-install dependencies if missing
try:
    from flask import Flask, request, jsonify
    from flask_cors import CORS
except ImportError as e:
    print(f"📦 Installing required packages: {e}")
    import subprocess
    import sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "flask", "flask-cors"])
    from flask import Flask, request, jsonify
    from flask_cors import CORS

# ===============================
# 🏥 FLASK APP CONFIGURATION
# ===============================

app = Flask(__name__)
CORS(app, resources={
    r"/*": {
        "origins": ["*"],
        "methods": ["GET", "POST", "OPTIONS"],
        "allow_headers": ["Content-Type", "Authorization"]
    }
})

# ===============================
# 🧠 MEDICAL KNOWLEDGE DATABASE
# ===============================

MEDICAL_KNOWLEDGE = {
    # Greetings
    "hello": "👋 Hello! I'm your HealthGPT Medical Assistant. How can I help you today?",
    "hi": "👋 Hi there! I'm here to help with your health questions. What's bothering you?",
    "help": "🏥 I can help with: 🤒 Fever, 🤕 Headache, 😷 Cold/Cough, 🤢 Stomach issues, 💊 Medicine guidance",
    
    # Common Symptoms
    "fever": """🤒 **Fever Management:**
✅ **Immediate Care:**
- Rest and drink plenty of fluids (water, herbal tea)
- Take paracetamol 500mg every 6-8 hours if needed
- Use cool compresses on forehead
- Wear light, breathable clothing
- Keep room temperature cool

📊 **Temperature Guide:**
- Normal: 98.6°F (37°C)
- Low fever: 99-100.4°F (37.2-38°C)
- Moderate fever: 100.4-102°F (38-38.9°C)
- High fever: >102°F (>38.9°C)

🚨 **Seek immediate medical help if:**
- Fever >103°F (39.4°C)
- Difficulty breathing
- Severe headache with stiff neck
- Persistent vomiting
- Signs of dehydration""",
    
    "headache": """🤕 **Headache Relief:**
✅ **Immediate Relief:**
- Rest in quiet, dark room
- Apply cold/warm compress to head or neck
- Stay well hydrated (drink water regularly)
- Gentle head, neck, and shoulder massage
- Take paracetamol/ibuprofen as directed

🎯 **Types & Triggers:**
- Tension headaches: Stress, poor posture
- Migraines: Certain foods, hormonal changes
- Cluster headaches: Alcohol, strong smells

🚨 **See doctor immediately if:**
- Sudden, severe "thunderclap" headache
- Headache with fever and stiff neck
- Headache after head injury
- Progressive worsening over days/weeks""",
    
    "cold": """😷 **Common Cold Treatment:**
✅ **Home Care:**
- Get plenty of rest (7-9 hours sleep)
- Drink warm liquids (tea with honey, warm water)
- Gargle with warm salt water (1/2 tsp salt in cup)
- Use humidifier or inhale steam from hot shower
- Eat nutritious foods (fruits, vegetables, soup)

💊 **Natural Remedies:**
- Honey and ginger tea
- Warm lemon water
- Chicken soup
- Vitamin C rich foods

⏰ **Recovery Time:** Usually resolves in 7-10 days
🚨 **See doctor if symptoms worsen or persist >10 days**""",
    
    "cough": """😤 **Cough Treatment:**
✅ **Soothing Remedies:**
- Drink warm water with honey and ginger
- Avoid cold drinks and ice cream
- Use humidifier or steam inhalation
- Throat lozenges for throat irritation
- Sleep with head elevated

🍯 **Natural Solutions:**
- Honey (1-2 tsp before bed)
- Warm salt water gargling
- Herbal teas (chamomile, ginger)
- Stay hydrated throughout day

⚠️ **See doctor if:**
- Cough persists >2 weeks
- Blood in cough
- Severe chest pain
- High fever with cough""",
    
    "stomach": """🤢 **Stomach Issues Management:**
✅ **Dietary Care:**
- Eat light, bland foods (rice, bananas, toast, crackers)
- Avoid spicy, oily, fatty, or dairy foods
- Drink clear fluids (water, herbal tea, clear broth)
- Small, frequent meals instead of large ones

🫖 **Natural Remedies:**
- Ginger tea for nausea
- Peppermint tea for digestion
- Warm compress on abdomen
- BRAT diet (Bananas, Rice, Applesauce, Toast)

🚨 **Emergency - Call doctor immediately:**
- Severe abdominal pain
- High fever with stomach pain
- Persistent vomiting
- Signs of dehydration
- Blood in stool or vomit""",
    
    # Medications
    "medicine": """💊 **Medication Guidance:**
⚠️ **General Safety:**
- Always read labels and follow dosage instructions
- Don't exceed recommended doses
- Check expiration dates
- Store medications properly

🏥 **Common Medications:**
- **Paracetamol:** Pain & fever (500mg every 6-8 hours, max 4g/day)
- **Ibuprofen:** Pain & inflammation (200-400mg every 6-8 hours)
- **Aspirin:** Pain & fever (not for children <16 years)

❌ **Never:**
- Share prescription medications
- Take expired medicines
- Mix with alcohol without consulting doctor
- Stop prescribed medications abruptly

💡 **Always consult pharmacist or doctor for specific advice**""",
    
    # Emergency
    "emergency": """🚨 **MEDICAL EMERGENCY GUIDE:**

📞 **Call Emergency Services Immediately (102/108):**
- Difficulty breathing or shortness of breath
- Chest pain or pressure
- Severe allergic reactions
- Uncontrolled bleeding
- Loss of consciousness
- Severe burns
- Signs of stroke (face drooping, arm weakness, speech difficulty)
- Signs of heart attack (chest pain, arm pain, sweating)

🏥 **Emergency Numbers:**
- Ambulance: 108
- National Emergency: 112
- Police: 100
- Fire: 101

⏱️ **Don't wait - seek immediate medical attention!**
🚫 **Don't drive yourself - call for help**""",
    
    # Prevention
    "prevention": """🛡️ **Health Prevention Tips:**
✅ **Daily Habits:**
- Wash hands frequently with soap (20+ seconds)
- Maintain good personal hygiene
- Eat balanced diet (fruits, vegetables, proteins)
- Exercise regularly (30 minutes, 5 days/week)
- Get adequate sleep (7-9 hours)
- Stay hydrated (8-10 glasses water/day)

💉 **Preventive Care:**
- Keep vaccinations up to date
- Regular health checkups
- Dental checkups every 6 months
- Eye examinations annually

🧘 **Mental Health:**
- Manage stress through relaxation techniques
- Maintain social connections
- Practice mindfulness or meditation
- Seek help when feeling overwhelmed

💡 **Prevention is better than cure!**"""
}

# Emergency keywords for immediate detection
EMERGENCY_KEYWORDS = [
    'chest pain', 'heart attack', 'stroke', 'bleeding', 'unconscious',
    'difficulty breathing', 'severe pain', 'emergency', 'urgent',
    'can\'t breathe', 'severe bleeding', 'poisoning', 'overdose',
    'suicide', 'self harm', 'accident', 'injury'
]

# ===============================
# 🤖 AI RESPONSE GENERATOR
# ===============================

def generate_medical_response(user_message):
    """
    Generate appropriate medical response based on user input
    """
    try:
        message = user_message.lower().strip()
        
        # Check for emergency situations first
        if any(keyword in message for keyword in EMERGENCY_KEYWORDS):
            return {
                'response': MEDICAL_KNOWLEDGE['emergency'],
                'category': 'emergency',
                'urgency': 'high',
                'disclaimer': '🚨 This is a medical emergency! Seek immediate professional help!'
            }
        
        # Direct keyword matching
        for keyword, response in MEDICAL_KNOWLEDGE.items():
            if keyword in message:
                return {
                    'response': response,
                    'category': keyword,
                    'urgency': 'normal',
                    'disclaimer': get_medical_disclaimer(keyword)
                }
        
        # Advanced symptom matching
        symptom_patterns = {
            'fever': ['temperature', 'hot', 'burning', 'chills', 'sweating'],
            'headache': ['head pain', 'migraine', 'head ache', 'head hurts'],
            'cold': ['runny nose', 'sneezing', 'congestion', 'blocked nose'],
            'cough': ['coughing', 'throat pain', 'sore throat'],
            'stomach': ['belly', 'tummy', 'nausea', 'vomit', 'diarrhea', 'stomach ache']
        }
        
        for symptom, patterns in symptom_patterns.items():
            if any(pattern in message for pattern in patterns):
                return {
                    'response': MEDICAL_KNOWLEDGE[symptom],
                    'category': symptom,
                    'urgency': 'normal',
                    'disclaimer': get_medical_disclaimer(symptom)
                }
        
        # Default helpful response
        return {
            'response': """I'm HealthGPT, your AI Medical Assistant! 🏥

I can help you with:
🤒 **Fever** - temperature, chills, sweating
🤕 **Headache** - head pain, migraines
😷 **Cold** - runny nose, sneezing, congestion
😤 **Cough** - persistent cough, throat issues
🤢 **Stomach issues** - pain, nausea, digestive problems
💊 **Medicine guidance** - safe medication use
🛡️ **Prevention** - staying healthy
🚨 **Emergency** - urgent medical situations

Please describe your symptoms and I'll provide helpful guidance!

💡 Example: "I have a fever and headache" or "What medicine for stomach pain?"
""",
            'category': 'general',
            'urgency': 'normal',
            'disclaimer': get_medical_disclaimer('general')
        }
        
    except Exception as e:
        return {
            'response': f"I'm here to help with your health questions. Please describe your symptoms clearly. (System note: {str(e)})",
            'category': 'error',
            'urgency': 'normal',
            'disclaimer': 'Please consult a healthcare professional for medical advice.'
        }

def get_medical_disclaimer(category):
    """Get appropriate medical disclaimer based on category"""
    disclaimers = {
        'emergency': '🚨 This is emergency guidance only. Call emergency services immediately!',
        'general': '💡 This is general health information. Always consult healthcare professionals for personalized medical advice.',
        'fever': '⚠️ For high fever or persistent symptoms, consult a doctor immediately.',
        'headache': '⚠️ For severe or sudden headaches, seek immediate medical attention.',
        'stomach': '⚠️ For severe abdominal pain or persistent symptoms, consult a doctor.',
        'medicine': '💊 Always follow medication labels and consult pharmacist/doctor for specific advice.',
        'prevention': '🛡️ These are general prevention tips. Consult healthcare provider for personalized advice.'
    }
    return disclaimers.get(category, disclaimers['general'])

# ===============================
# 🌐 API ENDPOINTS
# ===============================

@app.route('/')
def home():
    """API home endpoint with server information"""
    try:
        return jsonify({
            'service': '🏥 HealthGPT Medical Chatbot API',
            'status': 'active',
            'version': '2.0.0',
            'description': 'Unified medical chatbot with comprehensive health guidance',
            'endpoints': {
                'health_check': '/health',
                'chat': '/api/chat'
            },
            'features': [
                'Medical symptom guidance',
                'Emergency detection',
                'Medicine information',
                'Prevention tips',
                'Multi-language ready'
            ],
            'medical_topics': len(MEDICAL_KNOWLEDGE),
            'server_time': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'server_ip': get_server_ip()
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'Server error: {str(e)}'
        }), 500

@app.route('/health')
def health_check():
    """Health check endpoint for monitoring"""
    try:
        return jsonify({
            'status': 'healthy',
            'service': 'HealthGPT Medical Chatbot',
            'message': 'Medical AI is ready to help! 🤖👨‍⚕️',
            'timestamp': datetime.now().isoformat(),
            'uptime': 'active',
            'server_info': {
                'python_version': f"{os.sys.version_info.major}.{os.sys.version_info.minor}",
                'flask_status': 'running',
                'cors_enabled': True,
                'medical_database': 'loaded'
            }
        })
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': f'Health check failed: {str(e)}'
        }), 500

@app.route('/api/chat', methods=['POST', 'OPTIONS'])
def chat_endpoint():
    """Main chat endpoint for medical consultations"""
    
    # Handle preflight OPTIONS request
    if request.method == 'OPTIONS':
        return '', 200
    
    try:
        # Get and validate request data
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'response': 'Please send valid JSON data with your medical question!',
                'error': 'No JSON data received'
            }), 400
        
        if 'message' not in data:
            return jsonify({
                'success': False,
                'response': 'Please include "message" field with your medical question!',
                'error': 'Missing message field'
            }), 400
        
        user_message = data.get('message', '').strip()
        if not user_message:
            return jsonify({
                'success': False,
                'response': 'Please enter a valid medical question or describe your symptoms!',
                'error': 'Empty message'
            }), 400
        
        # Generate AI medical response
        ai_result = generate_medical_response(user_message)
        
        # Log consultation
        timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        consultation_log = {
            'timestamp': timestamp,
            'patient_message': user_message,
            'ai_category': ai_result['category'],
            'urgency': ai_result['urgency']
        }
        
        print(f"\n📋 [{timestamp}] Medical Consultation:")
        print(f"👤 Patient: {user_message}")
        print(f"🤖 Category: {ai_result['category'].upper()}")
        print(f"⚠️  Urgency: {ai_result['urgency'].upper()}")
        print(f"📝 Response length: {len(ai_result['response'])} chars")
        
        # Prepare response
        response_data = {
            'success': True,
            'message': user_message,
            'response': ai_result['response'],
            'category': ai_result['category'],
            'urgency': ai_result['urgency'],
            'disclaimer': ai_result['disclaimer'],
            'timestamp': timestamp,
            'consultation_id': f"hgpt_{int(time.time())}",
            'server': 'HealthGPT Medical AI v2.0'
        }
        
        return jsonify(response_data)
        
    except Exception as e:
        error_response = {
            'success': False,
            'response': f"I apologize, but I encountered a technical issue. Please try asking your medical question again. (Error: {str(e)})",
            'error': str(e),
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        }
        
        print(f"❌ Chat endpoint error: {str(e)}")
        return jsonify(error_response), 500

# ===============================
# 🛠️ UTILITY FUNCTIONS
# ===============================

def get_server_ip():
    """Get server IP address for network access"""
    try:
        # Create a socket to get the local IP
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("8.8.8.8", 80))
            return s.getsockname()[0]
    except Exception:
        return "127.0.0.1"

def find_available_port(start_port=5000, max_attempts=10):
    """Find available port starting from start_port"""
    for port in range(start_port, start_port + max_attempts):
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
                s.bind(('', port))
                return port
        except OSError:
            continue
    return None

# ===============================
# 🚀 SERVER STARTUP
# ===============================

def start_medical_server():
    """Start the HealthGPT medical chatbot server"""
    try:
        # Find available port
        port = find_available_port(5000)
        if not port:
            print("❌ No available ports found!")
            return
        
        server_ip = get_server_ip()
        
        # Display startup banner
        print("\n" + "="*70)
        print("🏥 HEALTHGPT MEDICAL CHATBOT SERVER - UNIFIED VERSION")
        print("="*70)
        print("🚀 Starting medical AI server...")
        print(f"📍 Local URL: http://localhost:{port}")
        print(f"🌐 Network URL: http://{server_ip}:{port}")
        print(f"📱 Android Emulator: http://10.0.2.2:{port}")
        print("="*70)
        print("🔗 Available Endpoints:")
        print(f"   🏠 Home: http://localhost:{port}/")
        print(f"   ❤️  Health: http://localhost:{port}/health")
        print(f"   💬 Chat: http://localhost:{port}/api/chat")
        print("="*70)
        print("📋 Medical Topics Available:")
        for topic in MEDICAL_KNOWLEDGE.keys():
            if topic not in ['hello', 'hi', 'help']:
                print(f"   🏥 {topic.title()}")
        print("="*70)
        print("🎯 Ready to serve medical consultations!")
        print("💡 Use Ctrl+C to stop the server")
        print("="*70)
        
        # Start Flask server
        app.run(
            host='0.0.0.0',
            port=port,
            debug=False,
            use_reloader=False,
            threaded=True
        )
        
    except KeyboardInterrupt:
        print("\n🛑 HealthGPT server stopped by user")
        print("👋 Thank you for using HealthGPT Medical Chatbot!")
        
    except Exception as e:
        print(f"❌ Server startup error: {e}")
        print("💡 Try running as administrator or check if port is already in use")

if __name__ == '__main__':
    start_medical_server()