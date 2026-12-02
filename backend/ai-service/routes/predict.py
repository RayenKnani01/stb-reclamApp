from fastapi import APIRouter
from pydantic import BaseModel

from models.classifier import ComplaintClassifier

router = APIRouter()
_classifier = ComplaintClassifier()

# Static FAQ suggestions per category (replace with a real FAQ store).
FAQS = {
    "Virement": [
        "Quel est le délai d'un virement SEPA ?",
        "Comment annuler un virement ?",
        "Pourquoi mon virement a-t-il été rejeté ?",
    ],
    "Carte": [
        "Comment débloquer ma carte ?",
        "Que faire en cas de perte de carte ?",
        "Comment augmenter mon plafond ?",
    ],
    "Fraude": [
        "Comment signaler une fraude ?",
        "Mes fonds sont-ils remboursés ?",
        "Comment sécuriser mon compte ?",
    ],
}
DEFAULT_FAQS = [
    "Comment suivre ma réclamation ?",
    "Quels sont les délais de traitement ?",
    "Comment contacter un agent ?",
]


class PredictRequest(BaseModel):
    title: str = ""
    description: str = ""


@router.post("/predict")
def predict(req: PredictRequest) -> dict:
    text = f"{req.title} {req.description}".strip()
    result = _classifier.predict(text)
    result["faqs"] = FAQS.get(result["category"], DEFAULT_FAQS)
    result["isDuplicate"] = False  # TODO: similarity check against recent claims
    return result
