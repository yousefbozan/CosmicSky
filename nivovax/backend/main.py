from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import httpx
import os
from typing import List, Optional

app = FastAPI()

# Groq Configuration
GROQ_API_KEY = os.getenv("GROQ_API_KEY", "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")
GROQ_URL = "https://api.groq.com/openai/v1/chat/completions"

class Message(BaseModel):
    role: str
    content: str

class ChatRequest(BaseModel):
    model: str = "llama-3.3-70b-versatile"
    messages: List[Message]
    temperature: float = 0.7
    max_tokens: int = 2048

@app.get("/")
async def root():
    return {"message": "Nivovax AI Backend is Running"}

@app.post("/v1/chat/completions")
async def chat_proxy(request: ChatRequest):
    async with httpx.AsyncClient() as client:
        try:
            response = await client.post(
                GROQ_URL,
                headers={
                    "Authorization": f"Bearer {GROQ_API_KEY}",
                    "Content-Type": "application/json"
                },
                json=request.dict()
            )
            response.raise_for_status()
            return response.json()
        except httpx.HTTPStatusError as e:
            raise HTTPException(status_code=e.response.status_code, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
