from fastapi import FastAPI

from routes.predict import router as predict_router

app = FastAPI(title="STB ReclamApp AI Service", version="0.1.0")
app.include_router(predict_router)


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}
