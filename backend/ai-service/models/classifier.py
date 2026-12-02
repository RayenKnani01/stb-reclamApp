"""TF-IDF + LogisticRegression complaint classifier.

Ships with a tiny seed dataset so the service is runnable out of the box.
Replace `SEED_DATA` / load a persisted model for production accuracy.
"""
from __future__ import annotations

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline

CATEGORIES = [
    "Virement",
    "Carte",
    "Compte",
    "Crédit",
    "Fraude",
    "Réclamation_Générale",
]

HIGH_KEYWORDS = {"fraude", "vol", "bloqué", "bloque", "urgent", "arnaque", "piraté"}
MEDIUM_KEYWORDS = {"retard", "erreur", "frais", "rejet", "incorrect"}

# (text, category)
SEED_DATA: list[tuple[str, str]] = [
    ("virement non reçu transfert argent compte bénéficiaire", "Virement"),
    ("mon virement a été rejeté délai transfert", "Virement"),
    ("carte bancaire bloquée retrait distributeur dab", "Carte"),
    ("ma carte ne fonctionne pas paiement refusé", "Carte"),
    ("solde compte incorrect relevé bancaire", "Compte"),
    ("frais de tenue de compte prélevés erreur", "Compte"),
    ("demande de crédit refusée dossier prêt", "Crédit"),
    ("échéance crédit taux intérêt remboursement", "Crédit"),
    ("transaction frauduleuse vol arnaque débit inconnu", "Fraude"),
    ("paiement non autorisé fraude carte piratée", "Fraude"),
    ("question générale information service agence", "Réclamation_Générale"),
    ("réclamation diverse demande renseignement", "Réclamation_Générale"),
]


class ComplaintClassifier:
    def __init__(self) -> None:
        self.pipeline = Pipeline(
            [
                ("tfidf", TfidfVectorizer(ngram_range=(1, 2), min_df=1)),
                ("clf", LogisticRegression(max_iter=1000)),
            ]
        )
        self._fit_seed()

    def _fit_seed(self) -> None:
        texts = [t for t, _ in SEED_DATA]
        labels = [c for _, c in SEED_DATA]
        self.pipeline.fit(texts, labels)

    def predict(self, text: str) -> dict:
        proba = self.pipeline.predict_proba([text])[0]
        classes = self.pipeline.named_steps["clf"].classes_
        ranked = sorted(zip(classes, proba), key=lambda x: x[1], reverse=True)
        top_category, confidence = ranked[0]
        priority, score = self._priority(text)
        return {
            "category": top_category,
            "confidence": round(float(confidence), 4),
            "suggestedPriority": priority,
            "priorityScore": score,
            "topCategories": [
                {"category": c, "confidence": round(float(p), 4)} for c, p in ranked[:3]
            ],
        }

    @staticmethod
    def _priority(text: str) -> tuple[str, float]:
        lowered = text.lower()
        if any(k in lowered for k in HIGH_KEYWORDS):
            return "HIGH", 0.9
        if any(k in lowered for k in MEDIUM_KEYWORDS):
            return "MEDIUM", 0.6
        return "LOW", 0.3
