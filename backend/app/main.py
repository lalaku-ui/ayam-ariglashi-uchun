from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import uuid
import shutil
import os
from datetime import datetime

app = FastAPI(title="AI Nutrition API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

class ProfilBilim(BaseModel):
    yosh: int
    vazn: float
    boy: float
    jins: str
    maqsad: str  # "ozaytirish" yoki "oshirish"

class XabarIn(BaseModel):
    foydalanuvchi_id: str
    xabar: str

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

@app.get("/health")
async def sog_lik_tekshirish():
    """Server ishlayotganligini tekshirish"""
    return {"status": "OK", "xabar": "Server ishlayapti"}
