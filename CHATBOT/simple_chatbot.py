# SUPER SIMPLE MEDICAL CHATBOT - GUARANTEED TO WORK
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

# Simple medical responses
responses = {
    "hello": "Hello! I'm your medical assistant. How can I help?",
    "fever": "For fever: Rest, drink fluids, take paracetamol. See doctor if >102°F for 3+ days.",
    "headache": "For headache: Rest in dark room, drink water, gentle massage. See doctor if severe.",
    "cold": "For cold: Rest, warm liquids, gargle salt water. Usually resolves in 7-10 days.",
    "cough": "For cough: Honey and warm water, avoid cold drinks. See doctor if persistent >2 weeks.",
    "stomach": "For stomach pain: Light diet, avoid spicy food. See doctor if severe pain."
}

def get_response(message):
    msg = message.lower()
    for key, response in responses.items():
        if key in msg:
            return response
    return "I'm here to help with fever, headache, cold, cough, and stomach issues. What's your concern?"

@app.route('/health')
def health():
    return jsonify({'status': 'healthy', 'message': 'Chatbot working!'})

@app.route('/api/chat', methods=['POST'])
def chat():
    data = request.json
    if not data or 'message' not in data:
        return jsonify({'response': 'Please send a message!'})
    
    response = get_response(data['message'])
    print(f"User: {data['message']}")
    print(f"Bot: {response}")
    
    return jsonify({'response': response, 'status': 'success'})

@app.route('/')
def home():
    return jsonify({'message': 'Medical Chatbot API Running!', 'status': 'active'})

if __name__ == '__main__':
    print("🏥 SIMPLE MEDICAL CHATBOT STARTING...")
    print("🔗 URL: http://localhost:5000")
    print("📱 Use this URL in Flutter app!")
    app.run(host='0.0.0.0', port=5000, debug=False)