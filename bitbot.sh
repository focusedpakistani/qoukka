#!/bin/bash
# Path set karo
APP_DIR="/Desktop2/Portfolio/gemini-web2api"
cd $APP_DIR

# Check karo server chal raha hai?
if ! pgrep -f "gemini_web2api.py" > /dev/null; then
    nohup python3 gemini_web2api.py > /dev/null 2>&1 &
    sleep 2 # Server ko start hone ka time do
fi

# Ab python script call karo jo tumhara chat handle karegi
# Tumhare paas pehle se koi script hogi ya main ek basic client likh deta hoon
python3 chat_client.py "$*"