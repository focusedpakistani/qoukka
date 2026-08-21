from openai import OpenAI
import sys

client = OpenAI(base_url="http://localhost:8081/v1", api_key="sk-whatever") # Config ke hisaab se

def bitbot_chat(query):
    # Yahan hai tumhara custom system prompt
    system_prompt = "You are BitBot. You are a terminal-based assistant. Be concise. No fluff, no branding, no 'As an AI'. Just direct technical help."
    
    response = client.chat.completions.create(
        model="gemini-3.5-flash",
        messages=[
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": query}
        ]
    )
    print(response.choices[0].message.content)

if __name__ == "__main__":
    bitbot_chat(" ".join(sys.argv[1:]))