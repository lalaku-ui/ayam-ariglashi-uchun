# AI Nutrition App - Starter

## Tavsif
Bu starter loyihada:
- **Mobil ilova** (Flutter): Foydalanuvchi profili, rasm yuklash, tahlil natijasi
- **Backend** (FastAPI): API endpoints, stubbed ML inference
- **Ma'lumot bazasi**: PostgreSQL (keyinchalik)
- **LLM Coach**: Shaxsiy maslahatlar (keyinchalik)

## Qanday ishga tushirish

### Backend (Python 3.10+):
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Backend: http://localhost:8000

### Mobil ilova (Flutter):
```bash
cd mobile
flutter pub get
flutter run
```

## Loyiha tuzilishi
```
.
├── README.md
├── backend/
│   ├── requirements.txt
│   ├── docker-compose.yml
│   └── app/
│       └── main.py
└── mobile/
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        └── screens/
            ├── onboarding.dart
            ├── home.dart
            ├── upload.dart
            └── result.dart
```

## Keyingi bosqichlar
1. Haqiqiy ML integratsiyasi (CLIP + Food classifier)
2. PostgreSQL + JWT authentication
3. LLM-based nutrition coach (OpenAI/HuggingFace)
4. Porsiya bahosi va kaloriya hisoblash
5. Tilni o'zgartirish (Uzbekcha/Inglizcha)

## Test
1. Backend ishga tushring
2. Mobile app-ni ishga tushring
3. Profil to'ldiring (yosh, vazn, bo'y, maqsad)
4. Kameradan rasm oling
5. Natija: Egg + Sausage = 328 kcal (stub)
