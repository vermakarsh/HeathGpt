# ===========================================
# 🏥 ENHANCED MEDICAL INFORMATION CHATBOT API v3.0
# ===========================================

import os, warnings, pandas as pd
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from langchain_community.vectorstores import FAISS
from langchain_community.embeddings import HuggingFaceEmbeddings
from langchain.schema import Document
from langchain.text_splitter import RecursiveCharacterTextSplitter
from langchain_openai import ChatOpenAI
import nest_asyncio, uvicorn
from pyngrok import ngrok

warnings.filterwarnings("ignore")

# ===========================================
# STEP 1: Load Dataset
# ===========================================
csv_file = "/content/ai-medical-chatbot.csv"   # must exist in Colab working dir
df = pd.read_csv(csv_file, engine="python", on_bad_lines="skip")
df = df[["Patient","Doctor"]].dropna().drop_duplicates()
df = df[(df["Patient"].str.len() > 10) & (df["Doctor"].str.len() > 10)]
medical_df = df.reset_index(drop=True)

# ===========================================
# STEP 2: Vector Store
# ===========================================
class MedicalRAG:
    def _init_(self, df):
        self.df, self.retriever = df, None

    def create_vectorstore(self):
        docs = []
        for i, row in self.df.iterrows():
            docs.append(Document(
                page_content=f"Q:{row['Patient']}\nA:{row['Doctor']}",
                metadata={"question": row['Patient'], "answer": row['Doctor']}
            ))
            if i > 50000: 
                break

        splitter = RecursiveCharacterTextSplitter(chunk_size=1000, chunk_overlap=100)
        docs = splitter.split_documents(docs)

        emb = HuggingFaceEmbeddings(model_name="sentence-transformers/all-MiniLM-L6-v2")
        store = FAISS.from_documents(docs, emb)
        self.retriever = store.as_retriever(search_kwargs={"k": 3})

rag = MedicalRAG(medical_df)
rag.create_vectorstore()

# ===========================================
# STEP 3: OpenAI Setup
# ===========================================
def get_openai_client():
    key = os.environ.get("OPENAI_API_KEY")
    if not key:
        raise Exception("❌ OPENAI_API_KEY not set. Use os.environ['OPENAI_API_KEY']='your_key'")
    llm = ChatOpenAI(model="gpt-4o-mini", temperature=0.3, max_tokens=1200)
    return llm

llm = get_openai_client()

# ===========================================
# STEP 4: Chatbot
# ===========================================
class EnhancedMedicalChatbot:
    def _init_(self, llm, rag):
        self.llm, self.rag = llm, rag
        self.history = []

    def respond(self, question):
        docs = self.rag.retriever.get_relevant_documents(question)
        knowledge = "\n".join([d.metadata.get("answer", "") for d in docs])
        prompt = f"""
        You are a medical assistant. 
        Patient asks: {question}
        
        Knowledge base (for reference only, don't copy directly):
        {knowledge}
        
        Answer clearly and empathetically.
        """
        resp = self.llm.invoke(prompt).content
        self.history.append({"q": question, "a": resp})
        return resp

def initialize_bot():
    rag = MedicalRAG(medical_df)
    rag.create_vectorstore()
    llm = get_openai_client()
    return EnhancedMedicalChatbot(llm, rag)

bot = initialize_bot()

# ===========================================
# STEP 5: FastAPI
# ===========================================
app = FastAPI(title="Medical Chatbot API", version="1.0")

class Query(BaseModel):
    question: str

@app.post("/chat")
def chat_endpoint(query: Query):
    if not query.question.strip():
        raise HTTPException(status_code=400, detail="Empty question not allowed")
    answer = bot.respond(query.question)
    return {"answer": answer}

# ===========================================
# STEP 6: Run API with uvicorn + ngrok
# ===========================================
if _name_ == "_main_":
    nest_asyncio.apply()
    port = 8000

    # Start ngrok tunnel
    public_url = ngrok.connect(port)
    print("🌍 Public URL:", public_url)

    # Start server
    uvicorn.run("APi:app", host="0.0.0.0", port=port)