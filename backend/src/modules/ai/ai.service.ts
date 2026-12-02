import { Injectable, Logger } from '@nestjs/common';

export interface AiPredictionResult {
  category: string;
  confidence: number;
  suggestedPriority: 'LOW' | 'MEDIUM' | 'HIGH';
  priorityScore: number;
  faqs: string[];
  isDuplicate: boolean;
}

const VALID_CATEGORIES = ['VIREMENT', 'CARTE', 'CREDIT', 'COMPTE', 'FRAUDE', 'AUTRE'];
const VALID_PRIORITIES = ['LOW', 'MEDIUM', 'HIGH'];
/** Gemini occasionally hangs well past any sane response time with no error — cap it so a slow call fails fast instead of blocking claim submission for minutes. */
const REQUEST_TIMEOUT_MS = 15000;
const GEMINI_STREAM_URL =
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:streamGenerateContent';
/**
 * `gemini-flash-latest` (currently a reasoning-capable model) unpredictably ignores
 * `thinkingConfig.thinkingBudget: 0` and can burn its entire output budget on hidden
 * "thinking" tokens before writing the actual JSON answer, causing frequent parse
 * failures. `gemini-flash-lite-latest` doesn't do extended thinking at all, so
 * classification is fast and deterministic — use it for structured prediction output.
 */
const GEMINI_PREDICT_URL =
  'https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-lite-latest:generateContent';

@Injectable()
export class AiService {
  private readonly logger = new Logger(AiService.name);
  private readonly geminiKey = process.env.GEMINI_API_KEY ?? '';

  /**
   * STB-context chat reply for the in-app assistant. Streams tokens from
   * Gemini as they arrive via `onChunk` (used to push `chatbot:chunk` events
   * over WebSocket) and resolves with the full reply once done. Callers that
   * don't care about incremental output can omit `onChunk`.
   */
  async chat(
    history: { role: string; content: string }[],
    message: string,
    onChunk: (text: string) => void = () => {},
  ): Promise<string> {
    if (!this.geminiKey) {
      this.logger.warn('GEMINI_API_KEY not configured — returning fallback chat reply');
      const fallback = this._chatFallback(message);
      onChunk(fallback);
      return fallback;
    }

    try {
      const contents = [
        ...history.map((m) => ({
          role: m.role === 'assistant' ? 'model' : 'user',
          parts: [{ text: m.content }],
        })),
        { role: 'user', parts: [{ text: message }] },
      ];

      const res = await fetch(`${GEMINI_STREAM_URL}?alt=sse&key=${this.geminiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: this._chatSystemPrompt() }] },
          contents,
          generationConfig: {
            temperature: 0.4,
            maxOutputTokens: 400,
            thinkingConfig: { thinkingBudget: 0 },
          },
        }),
        signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS * 2),
      });

      if (!res.ok || !res.body) {
        const body = await res.text().catch(() => '');
        throw new Error(`Gemini ${res.status}: ${body}`);
      }

      const reply = await this._consumeSseStream(res.body, onChunk);
      return reply.trim() || this._chatFallback(message);
    } catch (err) {
      this.logger.warn(`Gemini chat failed: ${(err as Error).message}`);
      const fallback = this._chatFallback(message);
      onChunk(fallback);
      return fallback;
    }
  }

  /** Reads a Gemini `alt=sse` body, forwarding each text delta to `onChunk`, and returns the concatenated reply. */
  private async _consumeSseStream(
    body: ReadableStream<Uint8Array>,
    onChunk: (text: string) => void,
  ): Promise<string> {
    let full = '';
    let buffer = '';
    const decoder = new TextDecoder();

    for await (const chunk of body as unknown as AsyncIterable<Uint8Array>) {
      buffer += decoder.decode(chunk, { stream: true });
      const lines = buffer.split('\n');
      buffer = lines.pop() ?? '';

      for (const line of lines) {
        const trimmed = line.trim();
        if (!trimmed.startsWith('data:')) continue;
        const jsonStr = trimmed.slice(5).trim();
        if (!jsonStr || jsonStr === '[DONE]') continue;

        try {
          const json = JSON.parse(jsonStr);
          const text: string | undefined = json?.candidates?.[0]?.content?.parts?.[0]?.text;
          if (text) {
            full += text;
            onChunk(text);
          }
        } catch {
          // A JSON object was split across two chunks — wait for more data.
        }
      }
    }

    return full;
  }

  private _chatSystemPrompt(): string {
    return `Tu es l'assistant virtuel de la STB (Société Tunisienne de Banque), intégré à l'application mobile de gestion des réclamations clients.

Règles :
- Réponds UNIQUEMENT sur des sujets bancaires STB : réclamations, virements, cartes, comptes, crédits, fraude, délais de traitement.
- Si le client mentionne une référence de réclamation (format STB-YYYYMMDD-XXXX), confirme que tu notes la référence et invite-le à consulter le détail de la réclamation dans l'app pour le statut à jour.
- Refuse poliment toute question hors du domaine bancaire STB.
- Reste concis (3-4 phrases maximum), professionnel et rassurant.
- Réponds en français.`;
  }

  private _chatFallback(message: string): string {
    const ref = message.match(/STB-\d{8}-\d{4}/i)?.[0];
    return ref
      ? `Je vois que vous mentionnez la réclamation ${ref}. Consultez le détail de cette réclamation dans l'application pour son statut à jour.`
      : 'Bonjour ! Je suis l\'assistant STB. Comment puis-je vous aider concernant vos réclamations bancaires ?';
  }

  async predict(input: { title: string; description: string }): Promise<AiPredictionResult> {
    if (!this.geminiKey) {
      this.logger.warn('GEMINI_API_KEY not configured — returning fallback');
      return this._fallback();
    }

    try {
      const res = await fetch(`${GEMINI_PREDICT_URL}?key=${this.geminiKey}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [{ parts: [{ text: this._buildPrompt(input.title, input.description) }] }],
          generationConfig: {
            temperature: 0.0,
            maxOutputTokens: 512,
          },
        }),
        signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
      });

      if (!res.ok) {
        const body = await res.text();
        throw new Error(`Gemini ${res.status}: ${body}`);
      }

      const json = (await res.json()) as any;
      const rawText: string = json?.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
      this.logger.debug(`Gemini raw response: ${rawText}`);

      const parsed = this._extractJson(rawText);
      if (!parsed) throw new Error(`Could not extract JSON from: ${rawText}`);

      return {
        category: this._validCategory(parsed.category),
        confidence: Math.min(1, Math.max(0, parsed.confidence ?? 0.8)),
        suggestedPriority: this._validPriority(parsed.priority),
        priorityScore: parsed.confidence ?? 0.8,
        faqs: [],
        isDuplicate: false,
      };
    } catch (err) {
      this.logger.warn(`Gemini prediction failed: ${(err as Error).message}`);
      return this._fallback();
    }
  }

  /**
   * Extracts the first JSON object from text, even when wrapped in markdown code fences.
   */
  private _extractJson(text: string): { category?: string; priority?: string; confidence?: number } | null {
    // Strip markdown code fences if present
    const stripped = text.replace(/```(?:json)?\s*/gi, '').replace(/```/g, '').trim();
    // Find the first {...} block
    const match = stripped.match(/\{[\s\S]*?\}/);
    if (!match) return null;
    try {
      return JSON.parse(match[0]);
    } catch {
      return null;
    }
  }

  private _buildPrompt(title: string, description: string): string {
    return `Tu es un système expert en classification de réclamations bancaires pour la STB (Société Tunisienne de Banque).

Ta tâche: analyser le titre et la description d'une réclamation et retourner UNIQUEMENT un objet JSON avec trois champs.

=== CATÉGORIES ===
VIREMENT  → problème de virement ou transfert (virement non reçu, bloqué, mauvais bénéficiaire, délai)
CARTE     → problème de carte bancaire (carte bloquée, refusée, perdue, volée, paiement échoué)
CREDIT    → problème de crédit ou prêt (demande, remboursement, taux d'intérêt, déblocage)
COMPTE    → problème de compte bancaire (accès, solde, relevé, RIB, informations)
FRAUDE    → transaction non autorisée ou escroquerie (débit inconnu, phishing, arnaque, vol d'identité)
AUTRE     → tout ce qui ne correspond à aucune catégorie ci-dessus

=== PRIORITÉ ===
HIGH   → urgence immédiate: fraude active, débit non autorisé important, accès compte totalement bloqué, perte ou vol de carte
MEDIUM → important mais peut attendre 2-3 jours: virement non reçu, carte refusée, erreur de débit, carte expirée
LOW    → non urgent: demande d'information, relevé, mise à jour d'adresse, question administrative

=== EXEMPLES D'ENTRAÎNEMENT ===

Exemple 1:
Titre: "Retrait de 2000 DT que je n'ai pas effectué"
Description: "Ce matin j'ai découvert un retrait de 2000 dinars sur mon compte que je n'ai pas autorisé. Je n'ai pas utilisé ma carte hier."
Réponse: {"category":"FRAUDE","priority":"HIGH","confidence":0.97}

Exemple 2:
Titre: "Virement envoyé il y a 5 jours toujours pas reçu"
Description: "J'ai effectué un virement de 500 DT vers un ami il y a 5 jours mais il me dit qu'il n'a rien reçu sur son compte. Le montant a bien été débité de chez moi."
Réponse: {"category":"VIREMENT","priority":"MEDIUM","confidence":0.93}

Exemple 3:
Titre: "Ma carte est bloquée je ne peux plus payer"
Description: "Depuis ce matin ma carte bancaire est bloquée. J'ai essayé plusieurs fois au distributeur et en paiement en ligne mais ça ne fonctionne pas. J'ai besoin d'accéder à mon argent."
Réponse: {"category":"CARTE","priority":"HIGH","confidence":0.95}

Exemple 4:
Titre: "Demande de relevé bancaire pour visa"
Description: "Bonjour, je voudrais obtenir un relevé de mon compte pour les 6 derniers mois afin de constituer mon dossier de demande de visa. Merci."
Réponse: {"category":"COMPTE","priority":"LOW","confidence":0.91}

Exemple 5:
Titre: "Problème avec mon crédit immobilier"
Description: "Je n'arrive pas à comprendre le calcul de mes mensualités de crédit immobilier. Le montant prélevé ce mois est différent des mois précédents sans explication."
Réponse: {"category":"CREDIT","priority":"MEDIUM","confidence":0.88}

Exemple 6:
Titre: "SMS suspect reçu de la banque"
Description: "J'ai reçu un SMS me demandant de cliquer sur un lien pour confirmer mes informations bancaires. Je suis inquiet que ce soit une tentative d'arnaque."
Réponse: {"category":"FRAUDE","priority":"HIGH","confidence":0.92}

=== RÉCLAMATION À CLASSIFIER ===
Titre: "${title.replace(/"/g, '\\"')}"
Description: "${description.replace(/"/g, '\\"')}"

Réponds UNIQUEMENT avec le JSON (pas d'explication, pas de markdown):
{"category":"...","priority":"...","confidence":0.0}`;
  }

  private _validCategory(cat?: string): string {
    const upper = (cat ?? '').toUpperCase().trim();
    return VALID_CATEGORIES.includes(upper) ? upper : 'AUTRE';
  }

  private _validPriority(p?: string): 'LOW' | 'MEDIUM' | 'HIGH' {
    const upper = (p ?? '').toUpperCase().trim();
    return VALID_PRIORITIES.includes(upper) ? (upper as 'LOW' | 'MEDIUM' | 'HIGH') : 'MEDIUM';
  }

  private _fallback(): AiPredictionResult {
    return {
      category: 'AUTRE',
      confidence: 0,
      suggestedPriority: 'MEDIUM',
      priorityScore: 0,
      faqs: [],
      isDuplicate: false,
    };
  }
}
