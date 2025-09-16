# ===========================================
# 🏥 FLASK VERSION - MEDICAL CHATBOT API 
# Compatible with Flutter App
# ===========================================

import os, warnings, pandas as pd
from flask import Flask, request, jsonify
from flask_cors import CORS
import time
import threading
from pyngrok import ngrok

warnings.filterwarnings("ignore")

# Flask app setup
app = Flask(__name__)
CORS(app)  # Enable CORS for Flutter app

# Global variables
medical_knowledge = {}
conversation_history = []

# ===========================================
# STEP 1: Initialize Medical Knowledge Base
# ===========================================
def load_medical_knowledge():
    """Load medical knowledge from CSV or create basic knowledge"""
    global medical_knowledge
    
    # Try to load from CSV first
    try:
        csv_file = "ai-medical-chatbot.csv"  # Your CSV file
        if os.path.exists(csv_file):
            df = pd.read_csv(csv_file, engine="python", on_bad_lines="skip")
            df = df[["Patient","Doctor"]].dropna().drop_duplicates()
            
            # Convert to dictionary for faster lookup
            for _, row in df.iterrows():
                question = row['Patient'].lower().strip()
                answer = row['Doctor'].strip()
                medical_knowledge[question] = answer
                
            print(f"✅ Loaded {len(medical_knowledge)} medical Q&As from CSV")
        else:
            print("⚠️ CSV file not found, using built-in knowledge")
            create_fallback_knowledge()
            
    except Exception as e:
        print(f"❌ Error loading CSV: {e}")
        create_fallback_knowledge()

def create_fallback_knowledge():
    """Fallback medical knowledge if CSV not available"""
    global medical_knowledge
    
    medical_knowledge = {
        "fever": "For fever: Rest, drink plenty of fluids (water, herbal tea), take paracetamol 500mg every 6-8 hours if needed. Use cool compresses on forehead. If fever persists above 102°F (38.9°C) for more than 3 days, consult a doctor immediately.",
        
        "headache": "For headache: Rest in a quiet, dark room. Apply cold or warm compress to head/neck. Stay hydrated. Gentle head and neck massage can help. Take over-the-counter pain relievers like paracetamol or ibuprofen as directed. If severe or persistent, see a doctor.",
        
        "cold": "For common cold: Get plenty of rest and sleep. Drink warm liquids like tea with honey. Do salt water gargles. Use a humidifier or inhale steam. Eat nutritious foods rich in vitamin C. Usually resolves in 7-10 days. See doctor if symptoms worsen.",
        
        "cough": "For cough: Drink warm water with honey and ginger. Avoid cold drinks and ice cream. Use a humidifier or steam inhalation. Throat lozenges can provide relief. If cough persists for more than 2-3 weeks or produces blood, consult a doctor.",
        
        "stomach pain": "For stomach pain: Eat light, bland foods (rice, bananas, toast). Avoid spicy, oily, or fatty foods. Drink plenty of water. Apply warm compress to abdomen. If pain is severe, persistent, or accompanied by fever/vomiting, seek immediate medical attention.",
        
        "diarrhea": "For diarrhea: Stay hydrated with oral rehydration solution (ORS). Eat BRAT diet (bananas, rice, applesauce, toast). Avoid dairy and fatty foods. If diarrhea persists for more than 2 days or has blood, see a doctor.",
        
        "nausea": "For nausea: Eat small, frequent meals. Try ginger tea or ginger candies. Avoid strong smells. Get fresh air. Stay hydrated with small sips of clear fluids. If persistent or severe, consult healthcare provider.",
        
        "sore throat": "For sore throat: Gargle with warm salt water several times daily. Drink warm liquids like tea with honey. Use throat lozenges. Stay hydrated. Avoid irritants like smoking. If accompanied by high fever or difficulty swallowing, see doctor.",
        
        "back pain": "For back pain: Rest but avoid complete bed rest. Apply ice for first 48 hours, then heat. Do gentle stretching. Maintain good posture. Take anti-inflammatory medications as directed. If pain radiates down legs or persists, consult doctor.",
        
        "insomnia": "For sleep problems: Maintain regular sleep schedule. Create comfortable sleep environment (cool, dark, quiet). Avoid caffeine and screens before bedtime. Try relaxation techniques. Regular exercise helps but not close to bedtime. If chronic, see healthcare provider.",
        
        "anxiety": "For anxiety: Practice deep breathing exercises. Try meditation or mindfulness. Regular physical activity helps. Talk to friends or family. Limit caffeine and alcohol. If anxiety interferes with daily life, consider professional counseling or medical help.",
        
        "high blood pressure": "For managing high blood pressure: Eat low-sodium diet rich in fruits and vegetables. Exercise regularly. Maintain healthy weight. Limit alcohol. Don't smoke. Take prescribed medications as directed. Monitor blood pressure regularly. Regular doctor visits essential.",
        
        "diabetes": "For diabetes management: Follow prescribed diet plan. Monitor blood sugar levels regularly. Take medications as prescribed. Exercise regularly. Maintain healthy weight. Stay hydrated. Regular medical check-ups are crucial. Learn to recognize signs of high/low blood sugar.",
        
        "emergency symptoms": "🚨 SEEK IMMEDIATE MEDICAL ATTENTION for: Chest pain, difficulty breathing, severe abdominal pain, high fever with stiff neck, sudden severe headache, signs of stroke (face drooping, arm weakness, speech difficulties), severe allergic reactions, uncontrolled bleeding."
    }
    
    print(f"✅ Created fallback knowledge base with {len(medical_knowledge)} entries")

# ===========================================
# STEP 2: Smart Response System
# ===========================================
class MedicalChatbot:
    def __init__(self):
        self.knowledge = medical_knowledge
        self.conversation_count = 0
    
    def find_best_response(self, user_question):
        """Find best matching response from knowledge base"""
        user_q = user_question.lower().strip()
        
        # Direct keyword matching
        for keyword, response in self.knowledge.items():
            if keyword in user_q:
                return response
        
        # Symptom-based matching
        symptom_mapping = {
            "temperature": "fever",
            "hot": "fever", 
            "pain head": "headache",
            "head hurt": "headache",
            "runny nose": "cold",
            "sneezing": "cold",
            "throat hurt": "sore throat",
            "throat pain": "sore throat",
            "belly pain": "stomach pain",
            "tummy ache": "stomach pain",
            "loose motion": "diarrhea",
            "vomit": "nausea",
            "throw up": "nausea",
            "can't sleep": "insomnia",
            "sleepless": "insomnia",
            "worried": "anxiety",
            "stress": "anxiety",
            "back hurt": "back pain",
            "spine pain": "back pain"
        }
        
        for phrase, symptom in symptom_mapping.items():
            if phrase in user_q and symptom in self.knowledge:
                return self.knowledge[symptom]
        
        # Default helpful response
        return self.get_default_response()
    
    def get_default_response(self):
        """Default response when no specific match found"""
        return """I'm your AI medical assistant! 🏥 I can help you with:

🤒 Common symptoms: fever, headache, cold, cough
🤢 Digestive issues: stomach pain, nausea, diarrhea  
😴 Sleep and mental health: insomnia, anxiety, stress
💊 General health advice and emergency signs

Please describe your symptoms, and I'll provide helpful guidance. Remember, for serious concerns, always consult a healthcare professional!

What can I help you with today?"""

    def respond(self, question):
        """Generate response to user question"""
        self.conversation_count += 1
        
        try:
            response = self.find_best_response(question)
            
            # Add medical disclaimer
            if any(symptom in question.lower() for symptom in ['severe', 'emergency', 'urgent', 'blood', 'chest pain']):
                response += "\n\n🚨 IMPORTANT: For severe symptoms, seek immediate medical attention!"
            else:
                response += "\n\n💡 Remember: This is general guidance. For persistent or concerning symptoms, please consult a healthcare professional."
            
            # Log conversation
            log_entry = {
                'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
                'question': question,
                'response': response[:100] + '...' if len(response) > 100 else response,
                'conversation_id': self.conversation_count
            }
            conversation_history.append(log_entry)
            
            return response
            
        except Exception as e:
            print(f"Error in response generation: {e}")
            return "I apologize, but I'm experiencing some technical difficulties. Please try rephrasing your question or consult a healthcare professional for medical advice."

# Initialize chatbot
chatbot = MedicalChatbot()

# ===========================================
# STEP 3: Flask API Endpoints 
# ===========================================

@app.route('/', methods=['GET'])
def home():
    """Home page showing API status"""
    return jsonify({
        'message': '🏥 Medical Chatbot API is running!',
        'status': 'active',
        'version': '2.0',
        'endpoints': {
            'chat': '/api/chat (POST)',
            'health': '/health (GET)',
            'history': '/api/history (GET)'
        },
        'knowledge_base': f"{len(medical_knowledge)} medical topics",
        'conversations': len(conversation_history),
        'usage': 'Send POST to /api/chat with {"message": "your question"}'
    })

@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'message': 'Medical Chatbot API is running perfectly! 🤖👨‍⚕️',
        'uptime': time.time(),
        'knowledge_entries': len(medical_knowledge),
        'total_conversations': len(conversation_history),
        'last_restart': time.strftime('%Y-%m-%d %H:%M:%S')
    })

@app.route('/api/chat', methods=['POST'])
def chat():
    """Main chat endpoint - Compatible with Flutter app"""
    try:
        # Get request data
        data = request.get_json()
        
        if not data or 'message' not in data:
            return jsonify({
                'response': 'Please send a message in the request body!',
                'status': 'error'
            }), 400
        
        user_message = data['message'].strip()
        
        if not user_message:
            return jsonify({
                'response': 'Please enter a valid medical question!',
                'status': 'error'
            }), 400
        
        # Generate response using chatbot
        bot_response = chatbot.respond(user_message)
        
        # Log to console
        print(f"\n{'='*50}")
        print(f"🕒 {time.strftime('%Y-%m-%d %H:%M:%S')}")
        print(f"👤 User: {user_message}")
        print(f"🤖 Bot: {bot_response[:100]}{'...' if len(bot_response) > 100 else ''}")
        
        # Return response in Flutter-compatible format
        return jsonify({
            'response': bot_response,
            'status': 'success',
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
            'conversation_id': chatbot.conversation_count
        })
        
    except Exception as e:
        error_msg = f'Server error: {str(e)}'
        print(f"❌ ERROR: {error_msg}")
        return jsonify({
            'response': 'Sorry, I encountered a technical issue. Please try again or consult a healthcare professional.',
            'status': 'error',
            'error': error_msg
        }), 500

@app.route('/api/history', methods=['GET'])
def get_history():
    """Get conversation history"""
    return jsonify({
        'history': conversation_history[-10:],  # Last 10 conversations
        'total': len(conversation_history),
        'status': 'success'
    })

# ===========================================
# STEP 4: Auto-start with ngrok
# ===========================================

def start_server():
    """Start Flask server with automatic ngrok tunnel"""
    try:
        # Load medical knowledge
        print("🏥 Loading medical knowledge base...")
        load_medical_knowledge()
        
        # Setup ngrok tunnel
        print("🌍 Setting up ngrok tunnel...")
        public_url = ngrok.connect(5000)
        
        print(f"\n{'='*60}")
        print(f"🎉 MEDICAL CHATBOT API STARTED SUCCESSFULLY!")
        print(f"{'='*60}")
        print(f"🔗 Public URL: {public_url}")
        print(f"🏥 Health Check: {public_url}/health")
        print(f"💬 Chat API: {public_url}/api/chat")
        print(f"📱 Flutter App: Update URL in settings!")
        print(f"🌐 Web Interface: {public_url}")
        print(f"{'='*60}")
        print(f"📋 COPY THIS URL FOR FLUTTER: {public_url}")
        print(f"✅ Medical knowledge: {len(medical_knowledge)} topics loaded")
        print(f"🚀 Server ready to handle medical consultations!")
        print(f"{'='*60}\n")
        
        # Start Flask server
        app.run(host='0.0.0.0', port=5000, debug=False)
        
    except Exception as e:
        print(f"❌ Failed to start server: {e}")
        print("💡 Make sure ngrok is installed and you have internet connection!")

if __name__ == '__main__':
    start_server()