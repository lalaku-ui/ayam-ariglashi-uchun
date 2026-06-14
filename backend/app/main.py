from fastapi import FastAPI, File, UploadFile, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import uuid
import shutil
import os
from datetime import datetime
import requests
from typing import Optional

app = FastAPI(title="AI Nutrition API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# OpenWeatherMap API key (o'zingizning API key-ni qo'ying)
OPENWEATHER_API_KEY = os.getenv("OPENWEATHER_API_KEY", "YOUR_API_KEY_HERE")
OPENWEATHER_BASE_URL = "https://api.openweathermap.org/data/2.5"

class ProfilBilim(BaseModel):
    yosh: int
    vazn: float
    boy: float
    jins: str
    maqsad: str  # "ozaytirish" yoki "oshirish"

class XabarIn(BaseModel):
    foydalanuvchi_id: str
    xabar: str

class HavoIstisnoasi(BaseModel):
    enlik: float
    uzunlik: float
    shahar: Optional[str] = None

@app.post("/signup")
async def signup(profil: ProfilBilim):
    """Foydalanuvchi ro'yxatdan o'tadi"""
    foydalanuvchi_id = str(uuid.uuid4())
    return {
        "foydalanuvchi_id": foydalanuvchi_id,
        "xabar": "Ro'yxatdan o'tish muvaffaqiyatli",
        "profil": {
            "yosh": profil.yosh,
            "vazn": profil.vazn,
            "boy": profil.boy,
            "jins": profil.jins,
            "maqsad": profil.maqsad
        }
    }

@app.post("/meals/upload")
async def taomni_yuklash(image: UploadFile = File(...)):
    """Ovqat rasmini tahlil qiladi va kaloriyalar hisoblaydi"""
    
    # Vaqtinchalik faylni saqlash
    tmp_dir = "tmp_uploads"
    os.makedirs(tmp_dir, exist_ok=True)
    path = os.path.join(tmp_dir, f"{uuid.uuid4()}_{image.filename}")
    
    try:
        with open(path, "wb") as buffer:
            shutil.copyfileobj(image.file, buffer)
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Fayl saqlanmadi: {str(e)}")
    
    # STUB JAVOB: Egg + Sausage
    javob = {
        "taomlar": [
            {
                "nom": "Tuxum",
                "ishonch": 0.98,
                "porsiya": "1 ta (50g)",
                "kaloriya": 78
            },
            {
                "nom": "Kolbasa",
                "ishonch": 0.95,
                "porsiya": "1 dona (75g)",
                "kaloriya": 250
            }
        ],
        "jami_kaloriya": 328,
        "taom_id": str(uuid.uuid4()),
        "vaqt": datetime.now().isoformat()
    }
    
    return javob

@app.post("/chat")
async def coach_chat(xabar_obj: XabarIn):
    """Nutritsion coach bilan gaplashish"""
    xabar = xabar_obj.xabar
    
    # STUB LLM JAVOB
    if "ozaytir" in xabar.lower():
        javob = "Vazn kamaytirish uchun: Har kuni 500-750 kcal defitsiti bo'lgan taomlar tanlang. Ko'proq oqsil va sabzavot ishtisol qiling. Sho'rva, tog'on go'sht va tuzilgan taomlardan saqlaning."
    elif "oshir" in xabar.lower():
        javob = "Vazn oshirish uchun: Har kuni 300-500 kcal ortiga xumolasini qo'shing. Kaloriyasi ko'p va sog'lom taomlar: yog'li baliq, quydiroq, qatorchilar, yogurt. Proteinni oshiring."
    else:
        javob = "Nutritsion tavsiyasi: Sog'lom ovqat tanlang, suv iching, sport qiling. Savolingiz bormi?"
    
    return {
        "javob": javob,
        "timestamp": datetime.now().isoformat()
    }

@app.get("/weather/current")
async def joriy_hava(lat: float = Query(...), lon: float = Query(...)):
    """Joriy hava ma'lumotlarini olish (koordinatalar bilan)"""
    try:
        url = f"{OPENWEATHER_BASE_URL}/weather"
        params = {
            "lat": lat,
            "lon": lon,
            "appid": OPENWEATHER_API_KEY,
            "units": "metric",  # Celsius
            "lang": "uz"  # Uzbek
        }
        response = requests.get(url, params=params, timeout=5)
        response.raise_for_status()
        data = response.json()
        
        return {
            "shahar": data.get("name", "Noma'lum"),
            "temperatura": data["main"]["temp"],
            "hissi": data["main"]["feels_like"],
            "min_temp": data["main"]["temp_min"],
            "max_temp": data["main"]["temp_max"],
            "namlik": data["main"]["humidity"],
            "bosim": data["main"]["pressure"],
            "shamol_tez": data["wind"]["speed"],
            "holat": data["weather"][0]["main"],
            "tavsif": data["weather"][0]["description"],
            "icon": data["weather"][0]["icon"],
            "bulutli": data["clouds"]["all"],
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Hava ma'lumotlari olinmadi: {str(e)}")

@app.get("/weather/forecast")
async def hava_prognozi(lat: float = Query(...), lon: float = Query(...)):
    """5-kunlik hava prognozini olish"""
    try:
        url = f"{OPENWEATHER_BASE_URL}/forecast"
        params = {
            "lat": lat,
            "lon": lon,
            "appid": OPENWEATHER_API_KEY,
            "units": "metric",
            "lang": "uz"
        }
        response = requests.get(url, params=params, timeout=5)
        response.raise_for_status()
        data = response.json()
        
        prognozlar = []
        for item in data["list"][:8]:  # Har 3 soat uchun ma'lumot (5 kun)
            prognozlar.append({
                "vaqt": item["dt_txt"],
                "temperatura": item["main"]["temp"],
                "holat": item["weather"][0]["main"],
                "icon": item["weather"][0]["icon"],
                "shamol_tez": item["wind"]["speed"],
            })
        
        return {
            "prognozlar": prognozlar,
            "shahar": data["city"]["name"]
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Prognoz olinmadi: {str(e)}")

@app.get("/health")
async def sog_lik_tekshirish():
    """Server ishlayotganligini tekshirish"""
    return {"status": "OK", "xabar": "Server ishlayapti"}
