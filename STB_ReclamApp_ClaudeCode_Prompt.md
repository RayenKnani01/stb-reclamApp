# STB ReclamApp — Full Project Prompt for Claude Code

---

## 🎯 PROJECT OVERVIEW

Build a complete **mobile banking complaint management system** called **STB ReclamApp** for **Société Tunisienne de Banque (STB)**, Tunisia's largest public bank.

**Stack:**
- **Frontend:** Flutter 3.x (iOS + Android)
- **Backend:** NestJS (Node.js + TypeScript)
- **Database:** MongoDB (with Mongoose ODM)
- **AI:** Python FastAPI microservice (NLP classification)
- **Notifications:** Firebase Cloud Messaging (FCM)
- **Cache/Queue:** Redis + Bull.js
- **File Storage:** AWS S3 or MinIO
- **Auth:** JWT (Access Token 1h + Refresh Token 7d)

---

## 📁 PROJECT STRUCTURE TO CREATE

```
stb-reclamapp/
├── mobile/                  # Flutter app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/
│   │   │   ├── constants/
│   │   │   │   ├── app_colors.dart
│   │   │   │   ├── app_strings.dart
│   │   │   │   └── app_routes.dart
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart
│   │   │   └── network/
│   │   │       └── api_client.dart      # Dio HTTP client
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   │   ├── screens/
│   │   │   │   │   ├── login_screen.dart
│   │   │   │   │   ├── register_screen.dart
│   │   │   │   │   └── otp_screen.dart
│   │   │   │   ├── bloc/
│   │   │   │   │   └── auth_bloc.dart
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository.dart
│   │   │   ├── home/
│   │   │   │   └── screens/
│   │   │   │       └── home_screen.dart
│   │   │   ├── claims/
│   │   │   │   ├── screens/
│   │   │   │   │   ├── claims_list_screen.dart
│   │   │   │   │   ├── claim_detail_screen.dart
│   │   │   │   │   └── submit_claim_screen.dart
│   │   │   │   ├── bloc/
│   │   │   │   │   └── claims_bloc.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── claim_card.dart
│   │   │   │       ├── status_badge.dart
│   │   │   │       ├── workflow_timeline.dart
│   │   │   │       └── ai_prediction_box.dart
│   │   │   ├── chatbot/
│   │   │   │   ├── screens/
│   │   │   │   │   └── chatbot_screen.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── chat_bubble.dart
│   │   │   │       └── suggestion_chips.dart
│   │   │   └── notifications/
│   │   │       └── screens/
│   │   │           └── notifications_screen.dart
│   │   └── shared/
│   │       └── widgets/
│   │           ├── custom_button.dart
│   │           ├── custom_input.dart
│   │           └── bottom_nav_bar.dart
│   └── pubspec.yaml
│
├── backend/                 # NestJS API
│   ├── src/
│   │   ├── main.ts
│   │   ├── app.module.ts
│   │   ├── modules/
│   │   │   ├── auth/
│   │   │   │   ├── auth.module.ts
│   │   │   │   ├── auth.controller.ts
│   │   │   │   ├── auth.service.ts
│   │   │   │   ├── strategies/
│   │   │   │   │   ├── jwt.strategy.ts
│   │   │   │   │   └── jwt-refresh.strategy.ts
│   │   │   │   └── guards/
│   │   │   │       ├── jwt-auth.guard.ts
│   │   │   │       └── roles.guard.ts
│   │   │   ├── users/
│   │   │   │   ├── users.module.ts
│   │   │   │   ├── users.controller.ts
│   │   │   │   ├── users.service.ts
│   │   │   │   └── schemas/
│   │   │   │       └── user.schema.ts
│   │   │   ├── claims/
│   │   │   │   ├── claims.module.ts
│   │   │   │   ├── claims.controller.ts
│   │   │   │   ├── claims.service.ts
│   │   │   │   └── schemas/
│   │   │   │       └── claim.schema.ts
│   │   │   ├── workflow/
│   │   │   │   ├── workflow.module.ts
│   │   │   │   ├── workflow.service.ts
│   │   │   │   └── schemas/
│   │   │   │       └── workflow-event.schema.ts
│   │   │   ├── notifications/
│   │   │   │   ├── notifications.module.ts
│   │   │   │   ├── notifications.service.ts
│   │   │   │   └── processors/
│   │   │   │       └── notification.processor.ts
│   │   │   ├── chatbot/
│   │   │   │   ├── chatbot.module.ts
│   │   │   │   ├── chatbot.controller.ts
│   │   │   │   └── chatbot.service.ts
│   │   │   └── ai/
│   │   │       ├── ai.module.ts
│   │   │       └── ai.service.ts
│   │   └── common/
│   │       ├── decorators/
│   │       │   └── roles.decorator.ts
│   │       ├── filters/
│   │       │   └── http-exception.filter.ts
│   │       └── interceptors/
│   │           └── transform.interceptor.ts
│   ├── package.json
│   └── .env.example
│
├── ai-service/              # Python FastAPI
│   ├── main.py
│   ├── models/
│   │   └── classifier.py
│   ├── routes/
│   │   └── predict.py
│   └── requirements.txt
│
└── docker-compose.yml       # MongoDB + Redis + MinIO
```

---

## 🎨 DESIGN SYSTEM (implement exactly)

```dart
// app_colors.dart
class AppColors {
  static const primary    = Color(0xFF003B7A);  // STB Deep Blue
  static const accent     = Color(0xFF0066CC);  // STB Accent Blue
  static const lightBlue  = Color(0xFFE8F0FB);  // Light blue bg
  static const success    = Color(0xFF28A745);  // Green
  static const warning    = Color(0xFFFF6B35);  // Orange
  static const error      = Color(0xFFDC3545);  // Red
  static const dark       = Color(0xFF111827);  // Near black text
  static const gray       = Color(0xFF6B7280);  // Secondary text
  static const grayBorder = Color(0xFFD1D5DB);  // Input borders
  static const grayBg     = Color(0xFFF9FAFB);  // Input backgrounds
  static const white      = Color(0xFFFFFFFF);
}
```

---

## 📱 FLUTTER SCREENS — FULL IMPLEMENTATION

### SCREEN 1: Login Screen (`login_screen.dart`)

```dart
// Implement a complete login screen with:
// - Status bar with STB blue background
// - Hero header (height: 210px) with:
//   - STB logo circle (white circle, "STB" text in blue)
//   - Decorative background ellipses for depth
//   - Bank name: "Société Tunisienne de Banque"
//   - Subtitle: "Système de Réclamations Clients"
// - White card with shadow containing:
//   - Title "Connexion" (24px bold)
//   - Subtitle "Bienvenue sur votre espace STB" (gray)
//   - Blue accent divider line (50px wide, 4px height)
//   - Email field with @ icon
//   - Password field with lock icon + eye toggle
//   - "Mot de passe oublié ?" right-aligned link
//   - Primary blue button "Se connecter" with shadow
//   - OR divider with lines
//   - Biometric button (outlined, lightBlue bg)
//   - "Pas encore inscrit ? S'inscrire" footer
// - Form validation (email format, password min 8 chars)
// - Loading state on button during API call
// - Error snackbar on failed login
// - Navigate to HomeScreen on success
// - Navigate to RegisterScreen on S'inscrire tap
// - Navigate to ForgotPasswordScreen on link tap
```

### SCREEN 2: Register Screen (`register_screen.dart`)

```dart
// 3-step registration wizard:
// Step 1 — Personal Info:
//   - Full name, CIN/Passport, STB account number, phone
// Step 2 — Email & Account:
//   - Email (unique check), confirm email
// Step 3 — Security:
//   - Password (min 8 chars, 1 uppercase, 1 number, 1 special)
//   - Confirm password
//   - Terms & conditions checkbox
//
// UI elements:
// - Step progress pills at top (3 pills, active = blue)
// - White card form
// - "Suivant →" button advances step
// - "← Retour" goes back
// - On step 3 submit: POST /auth/register
// - Show OTP screen for email verification
// - All fields validated before advancing
```

### SCREEN 3: Home Dashboard (`home_screen.dart`)

```dart
// Layout (scrollable):
// - Top bar (blue bg):
//   - "Bonjour, [UserName] 👋"
//   - Subtitle "Que puis-je faire pour vous ?"
//   - Notification bell (orange dot if unread)
// - 3 Stats cards row:
//   - "En attente" (orange) | "En cours" (blue) | "Résolues" (green)
//   - Each card: big number + label + colored bottom border
//   - Tap navigates to ClaimsListScreen with filter applied
// - "Actions rapides" section (2x2 grid):
//   - 📝 Nouvelle réclamation → SubmitClaimScreen
//   - 📋 Mes réclamations → ClaimsListScreen
//   - 🤖 Chatbot IA → ChatbotScreen
//   - 📊 Suivi Workflow → ClaimsListScreen
// - "Réclamations récentes" section:
//   - Title + "Voir tout →" link
//   - Last 3 claims as ClaimCard widgets
// - Bottom navigation bar (4 tabs + center FAB)
// - FAB (+) opens SubmitClaimScreen
```

### SCREEN 4: Claims List (`claims_list_screen.dart`)

```dart
// - AppBar with title "Mes Réclamations" + total count
// - Search bar (real-time filter)
// - Horizontal filter chips:
//   TOUT | EN ATTENTE | EN COURS | RÉSOLUE | CLÔTURÉE
// - ListView of ClaimCard widgets:
//   - Reference number (STB-YYYYMMDD-XXXX)
//   - Title (max 2 lines)
//   - Row of chips: category + status + priority
//   - Agent name + date
//   - Right arrow
//   - Tap → ClaimDetailScreen
// - Pull to refresh
// - Infinite scroll pagination (20 per page)
// - Empty state illustration when no claims
//
// ClaimCard widget colors by status:
// SOUMISE → blue chip
// EN_ATTENTE → orange chip
// EN_COURS → blue chip
// EN_ESCALADE → red chip
// RESOLUE → green chip
// CLOTUREE → gray chip
// REJETEE → red chip
```

### SCREEN 5: Submit Claim (`submit_claim_screen.dart`)

```dart
// 3-step form:
//
// STEP 1 — Détails:
// - Title input (max 150 chars)
// - Description textarea (min 20, max 2000 chars, char counter)
// - Date picker for incident date
// - Optional amount field (numeric, DT currency)
// - AI Prediction Box (shown after 800ms debounce on description):
//   - "🤖 Prédiction IA" header in blue
//   - Detected category badge + confidence percentage bar
//   - Suggested priority badge (HAUTE/MOYENNE/FAIBLE)
//   - "✎ Modifier" button to override
//   - Call POST /claims/predict on description change
//
// STEP 2 — Type & Priorité:
// - Category dropdown (Virement, Carte, Compte, Crédit, Fraude, Autre)
// - Sub-category (dynamic based on category)
// - Priority (pre-filled from AI, editable)
//
// STEP 3 — Fichiers:
// - File upload (max 3 files, 10MB each, PDF/JPEG/PNG)
// - Preview thumbnails
// - Submit button "Soumettre la réclamation"
// - On success: show reference number modal, navigate to ClaimDetail
```

### SCREEN 6: Claim Detail (`claim_detail_screen.dart`)

```dart
// - AppBar with back button + claim reference
// - Info card:
//   - Title (bold)
//   - Row: category chip + status chip + priority chip
//   - Agent assigned + date created
//   - SLA timer countdown (red if < 20% remaining)
// - Description card (expandable if long)
// - Attachments section (downloadable)
// - Workflow Timeline widget:
//   - Vertical timeline with 6 steps
//   - Each step: circle icon + status name + date + comment
//   - Completed: green filled circle with ✓
//   - Current: blue filled circle with animation pulse
//   - Pending: gray outlined circle
//   - Connecting vertical line (green for done, gray for pending)
// - Comments section (agent/client messages)
// - Bottom actions:
//   - "💬 Ajouter commentaire" (outlined button)
//   - "⭐ Évaluer" (only shown if RESOLUE/CLOTUREE status)
// - Rating dialog: 1-5 stars + optional comment
```

### SCREEN 7: Chatbot (`chatbot_screen.dart`)

```dart
// - Header: back arrow + robot icon + "Assistant STB" + online dot
// - Chat message list (reverse scroll):
//   - Bot messages: left-aligned, gray background, rounded (top-left = 4px)
//   - User messages: right-aligned, blue background, rounded (top-right = 4px)
//   - Timestamps below each message
//   - Bot avatar (robot emoji in circle)
// - Quick suggestion chips (shown only at start):
//   "📋 Mes réclamations"
//   "📝 Nouvelle réclamation"
//   "📞 Contacter un agent"
//   "❓ FAQ"
// - Typing indicator (3 animated dots) while waiting
// - Input bar at bottom:
//   - Text field "Posez votre question..."
//   - Attachment icon
//   - Send button (blue circle with arrow)
// - POST /chatbot/message on send
// - Handle streaming response if available
// - Show claim status inline if bot detects reference number
```

### SCREEN 8: Notifications (`notifications_screen.dart`)

```dart
// - AppBar with "Notifications" + unread count badge
// - "Tout marquer comme lu" action button
// - ListView of notification items:
//   - Colored left border (4px) by type:
//     - Claim update → blue
//     - SLA alert → orange
//     - Resolved → green
//     - Escalation → red
//     - Chatbot → purple
//   - Icon in colored circle
//   - Title (bold if unread)
//   - Body text (2 lines max)
//   - Relative time (il y a 5 min, 2h, 1 jour...)
//   - Blue dot indicator if unread
//   - Light blue background if unread
// - Tap → navigates to related claim
// - Swipe to dismiss
// - Pull to refresh
// - Empty state: "Aucune notification"
```

---

## 🔧 BACKEND — NESTJS IMPLEMENTATION

### Auth Module

```typescript
// POST /auth/register
// Body: { cin, numCompte, fullName, email, phone, password }
// - Validate all fields with class-validator
// - Check email uniqueness
// - Hash password with bcrypt (rounds: 12)
// - Create user in MongoDB
// - Send verification email with token
// - Return 201 + message

// POST /auth/login
// Body: { email, password }
// - Find user by email
// - Compare password hash
// - Block after 5 failed attempts (Redis, 15min lockout)
// - Generate accessToken (JWT, 1h) + refreshToken (JWT, 7d)
// - Store refresh token hash in Redis
// - Return tokens + user profile

// POST /auth/refresh
// Body: { refreshToken }
// - Verify refresh token
// - Check against Redis store
// - Issue new access token
// - Rotate refresh token

// POST /auth/logout
// - Invalidate refresh token in Redis

// POST /auth/verify-otp
// Body: { userId, otp }
// - Check OTP in Redis (5min TTL)
// - Mark user as verified

// POST /auth/forgot-password
// POST /auth/reset-password
```

### Claims Module

```typescript
// GET /claims
// Query: { page, limit, status, category, search, sortBy, sortOrder }
// - Auth guard required
// - Return paginated claims for current user
// - Populate: assignedAgent name

// POST /claims
// Body: { title, description, category, subCategory, priority, attachments[], aiPrediction }
// - Generate reference: STB-YYYYMMDD-XXXX (auto-increment)
// - Calculate SLA deadline based on priority:
//   HIGH: +24h, MEDIUM: +72h, LOW: +168h
// - Create claim with status: SOUMISE
// - Trigger workflow initialization
// - Send notification to client
// - Return claim with reference

// GET /claims/:id
// - Verify claim belongs to current user (or agent/admin)

// POST /claims/predict
// Body: { title, description }
// - Call AI microservice
// - Return { category, confidence, suggestedPriority, faqs[] }

// GET /claims/:id/workflow
// - Return full workflow history sorted by timestamp

// PATCH /claims/:id/rate
// Body: { rating: 1-5, comment? }
// - Only allowed if status is RESOLUE or CLOTUREE
```

### Workflow Module

```typescript
// Implement state machine with these transitions:
// SOUMISE → EN_ATTENTE (auto, on agent assignment)
// EN_ATTENTE → EN_COURS (agent action)
// EN_ATTENTE → EN_ESCALADE (auto, SLA breach)
// EN_ATTENTE → REJETEE (agent action)
// EN_COURS → RESOLUE (agent action)
// EN_COURS → EN_ESCALADE (manual or auto)
// EN_ESCALADE → EN_COURS (supervisor action)
// EN_ESCALADE → RESOLUE (supervisor action)
// RESOLUE → CLOTUREE (client confirm OR auto after 5 days)
// RESOLUE → EN_COURS (client contests)

// SLA Scheduler (Bull cron every 30min):
// - Find claims where slaDeadline < now + 20% buffer
// - Trigger escalation if not already escalated
// - Send SLA alert notification

// Every state change creates a WorkflowEvent document:
// { claimId, actorId, fromStatus, toStatus, comment, timestamp }
```

### Notifications Module

```typescript
// Send via FCM (Firebase Admin SDK):
// - CLAIM_SUBMITTED: to client
// - CLAIM_ASSIGNED: to agent
// - STATUS_CHANGED: to client
// - SLA_ALERT: to agent + supervisor
// - CLAIM_RESOLVED: to client (push + email + SMS)
// - ESCALATION: to supervisor

// Bull Queue processor:
// - Retry on failure (max 3 attempts, exponential backoff)
// - Log delivery status

// PUT /users/fcm-token
// Body: { fcmToken }
// - Update user's FCM token in MongoDB
```

### Chatbot Module

```typescript
// POST /chatbot/message
// Body: { message, sessionId? }
// - Load session history from MongoDB
// - Build system prompt with STB banking context
// - Apply guardrails (block non-banking topics)
// - Detect intent: FAQ | STATUS_CHECK | SUBMIT_CLAIM | ESCALATE
// - If STATUS_CHECK: extract claim reference, query ClaimsService
// - Call LLM API (OpenAI or local model)
// - Save message to ChatSession
// - Return response

// GET /chatbot/history
// - Return last 50 messages for current session

// DELETE /chatbot/session
// - Clear session history
```

---

## 🤖 AI MICROSERVICE — PYTHON FASTAPI

```python
# POST /predict
# Body: { title: str, description: str }
# Returns: { category, confidence, suggestedPriority, priorityScore, faqs[], isDuplicate }
#
# Implementation:
# - Use scikit-learn TF-IDF + LogisticRegression classifier
# - OR use sentence-transformers for better accuracy
# - Categories: Virement, Carte, Compte, Crédit, Fraude, Réclamation_Générale
# - Priority rules:
#   HIGH: keywords [fraude, vol, bloqué, urgent, arnaque] OR amount > 5000
#   MEDIUM: keywords [retard, erreur, frais] OR amount 500-5000
#   LOW: everything else
# - Return top 3 categories with confidence scores
# - Include 3 relevant FAQ suggestions
```

---

## 🗄️ MONGODB SCHEMAS

```typescript
// User Schema
{
  _id: ObjectId,
  cin: String (unique),
  numCompte: String (unique),
  fullName: String,
  email: String (unique, lowercase),
  phone: String,
  passwordHash: String,
  role: enum['CLIENT', 'AGENT', 'ADMIN'],
  fcmTokens: [String],
  isActive: Boolean (default: true),
  isEmailVerified: Boolean (default: false),
  failedLoginAttempts: Number (default: 0),
  lockUntil: Date,
  preferences: {
    notifPush: Boolean,
    notifEmail: Boolean,
    notifSms: Boolean,
    language: String (default: 'fr'),
    darkMode: Boolean,
  },
  createdAt: Date,
  updatedAt: Date,
  lastLogin: Date,
}

// Claim Schema
{
  _id: ObjectId,
  reference: String (unique, STB-YYYYMMDD-XXXX),
  clientId: ObjectId (ref: User),
  title: String,
  description: String,
  category: String,
  subCategory: String,
  priority: enum['LOW', 'MEDIUM', 'HIGH'],
  status: enum['SOUMISE','EN_ATTENTE','EN_COURS','EN_ESCALADE','RESOLUE','CLOTUREE','REJETEE'],
  assignedAgentId: ObjectId (ref: User),
  slaDeadline: Date,
  aiPrediction: {
    category: String,
    confidence: Number,
    suggestedPriority: String,
    priorityScore: Number,
  },
  attachments: [{
    filename: String,
    url: String,
    mimeType: String,
    sizeBytes: Number,
    uploadedAt: Date,
  }],
  rating: Number (1-5),
  ratingComment: String,
  closedAt: Date,
  createdAt: Date,
  updatedAt: Date,
}

// WorkflowEvent Schema
{
  _id: ObjectId,
  claimId: ObjectId (ref: Claim),
  actorId: ObjectId (ref: User),
  fromStatus: String,
  toStatus: String,
  comment: String,
  timestamp: Date,
}

// Notification Schema
{
  _id: ObjectId,
  userId: ObjectId (ref: User),
  claimId: ObjectId (ref: Claim),
  type: String,
  title: String,
  body: String,
  isRead: Boolean (default: false),
  channel: enum['PUSH', 'EMAIL', 'SMS'],
  status: enum['SENT', 'DELIVERED', 'FAILED'],
  createdAt: Date,
}

// ChatSession Schema
{
  _id: ObjectId,
  userId: ObjectId (ref: User),
  messages: [{
    role: enum['user', 'assistant'],
    content: String,
    timestamp: Date,
  }],
  createdAt: Date,
  updatedAt: Date,
}
```

---

## ⚙️ CONFIGURATION FILES

### `.env.example` (backend)
```env
# App
PORT=3000
NODE_ENV=development

# MongoDB
MONGODB_URI=mongodb://localhost:27017/stb-reclamapp

# JWT
JWT_ACCESS_SECRET=your-access-secret-key
JWT_REFRESH_SECRET=your-refresh-secret-key
JWT_ACCESS_EXPIRY=1h
JWT_REFRESH_EXPIRY=7d

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379

# Firebase
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email

# Email (Nodemailer)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password

# AI Service
AI_SERVICE_URL=http://localhost:5000

# OpenAI (Chatbot)
OPENAI_API_KEY=your-openai-key

# S3 / MinIO
S3_ENDPOINT=http://localhost:9000
S3_ACCESS_KEY=minioadmin
S3_SECRET_KEY=minioadmin
S3_BUCKET=stb-attachments
```

### `docker-compose.yml`
```yaml
version: '3.8'
services:
  mongodb:
    image: mongo:7
    ports: ["27017:27017"]
    volumes: [mongo_data:/data/db]

  redis:
    image: redis:7-alpine
    ports: ["6379:6379"]

  minio:
    image: minio/minio
    ports: ["9000:9000", "9001:9001"]
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin
    command: server /data --console-address ":9001"
    volumes: [minio_data:/data]

volumes:
  mongo_data:
  minio_data:
```

### `pubspec.yaml` (Flutter)
```yaml
dependencies:
  flutter: {sdk: flutter}
  flutter_bloc: ^8.1.3
  dio: ^5.3.2
  get_it: ^7.6.4
  flutter_secure_storage: ^9.0.0
  firebase_messaging: ^14.7.1
  firebase_core: ^2.21.0
  image_picker: ^1.0.4
  file_picker: ^6.1.1
  cached_network_image: ^3.3.0
  intl: ^0.18.1
  shimmer: ^3.0.0
  lottie: ^2.7.0
  local_auth: ^2.1.7       # Biometric
  equatable: ^2.0.5
  json_annotation: ^4.8.1
  retrofit: ^4.0.3
  logger: ^2.0.2+1
```

---

## 🚀 IMPLEMENTATION INSTRUCTIONS FOR CLAUDE CODE

**Start with this order:**

1. **Setup** → Create folder structure, docker-compose, install dependencies
2. **Backend Auth** → User schema + register + login + JWT + guards
3. **Backend Claims** → Claim schema + CRUD + AI prediction endpoint
4. **Backend Workflow** → State machine + SLA scheduler
5. **Backend Notifications** → FCM + Bull Queue processor
6. **Backend Chatbot** → Session management + LLM integration
7. **AI Service** → FastAPI + TF-IDF classifier
8. **Flutter Core** → Theme + colors + API client + routing
9. **Flutter Auth Screens** → Login + Register + OTP
10. **Flutter Home** → Dashboard + bottom nav
11. **Flutter Claims** → List + Detail + Submit with AI box
12. **Flutter Chatbot** → Chat UI + bubbles + input
13. **Flutter Notifications** → List + FCM handler
14. **Testing** → Unit tests for services + widget tests

**Key rules:**
- All API responses wrapped in `{ success: bool, data: any, message: string }`
- All dates in ISO 8601 format
- All amounts in DT (Tunisian Dinar)
- Language: French throughout the UI
- Error messages in French
- Use `class-validator` DTOs for all endpoints
- Every Flutter screen must handle: loading state + error state + empty state
- Use BLoC pattern for state management in Flutter
- Implement proper error handling with custom exceptions

---

## 📋 API RESPONSE FORMAT

```typescript
// Success
{ "success": true, "data": {...}, "message": "Réclamation créée avec succès" }

// Error
{ "success": false, "error": "INVALID_CREDENTIALS", "message": "Email ou mot de passe incorrect" }

// Paginated
{
  "success": true,
  "data": [...],
  "meta": { "total": 42, "page": 1, "limit": 20, "totalPages": 3 }
}
```
