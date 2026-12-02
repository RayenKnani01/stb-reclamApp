export type ClaimStatus =
  | "SOUMISE"
  | "EN_ATTENTE"
  | "EN_COURS"
  | "EN_ESCALADE"
  | "RESOLUE"
  | "CLOTUREE"
  | "REJETEE";

export type UserRole = "CLIENT" | "AGENT" | "ADMIN";

export interface CurrentUser {
  id: string;
  fullName: string;
  email: string;
  role: UserRole;
}

export interface UserRef {
  _id: string;
  fullName: string;
  email: string;
  cin?: string;
  phone?: string;
}

export interface AdminUser {
  _id: string;
  cin: string;
  numCompte: string;
  fullName: string;
  email: string;
  phone: string;
  role: UserRole;
  isActive: boolean;
  isEmailVerified: boolean;
  createdAt: string;
  updatedAt: string;
  preferences?: { notifPush: boolean; notifEmail: boolean; notifSms: boolean; language: string };
  claimsCount?: number;
  resolvedCount?: number;
}

export interface Attachment {
  filename: string;
  url: string;
  mimeType: string;
  sizeBytes: number;
  uploadedAt: string;
}

export interface Claim {
  _id: string;
  reference: string;
  clientId: UserRef | string;
  assignedAgentId?: UserRef | string;
  title: string;
  description: string;
  category: string;
  subCategory?: string;
  priority: "LOW" | "MEDIUM" | "HIGH";
  status: ClaimStatus;
  slaDeadline: string;
  attachments: Attachment[];
  rating?: number;
  ratingComment?: string;
  closedAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface WorkflowEvent {
  _id: string;
  claimId: string;
  actorId?: string;
  fromStatus?: ClaimStatus;
  toStatus: ClaimStatus;
  comment?: string;
  timestamp: string;
}

export interface PageMeta {
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

export interface DashboardStats {
  totalClaims: number;
  totalClients: number;
  totalAgents: number;
  newUsersThisWeek: number;
  byStatus: Partial<Record<ClaimStatus, number>>;
  byCategory: Record<string, number>;
  byPriority: Record<string, number>;
  agentWorkload: { agentId: string; fullName: string; count: number }[];
  volumeLast14Days: { date: string; count: number }[];
  slaCompliance: number | null;
  averageRating: number | null;
  ratingCount: number;
}

export interface ChatMessage {
  role: "user" | "assistant";
  content: string;
  timestamp: string;
}

export interface ChatSessionSummary {
  _id: string;
  user: UserRef;
  messageCount: number;
  lastMessage: ChatMessage;
  updatedAt: string;
}

export interface ChatSessionDetail {
  _id: string;
  userId: UserRef;
  messages: ChatMessage[];
  createdAt: string;
  updatedAt: string;
}

/** Fixed, Messenger-style reaction set — mirrors backend REACTION_EMOJIS. */
export const REACTION_EMOJIS = ["👍", "❤️", "😆", "😮", "😢", "😡"] as const;

export interface MessageReaction {
  emoji: string;
  userId: string;
  role: "CLIENT" | "STAFF";
}

export interface SupportMessage {
  _id: string;
  senderId: string;
  senderRole: "CLIENT" | "STAFF";
  content: string;
  createdAt: string;
  readAt?: string;
  claimId?: string;
  claimReference?: string;
  reactions: MessageReaction[];
}

export interface Conversation {
  _id: string;
  // null when the referenced user account has since been deleted.
  clientId: UserRef | null;
  assignedAgentId?: UserRef;
  messages: SupportMessage[];
  clientUnreadCount: number;
  staffUnreadCount: number;
  lastMessageAt?: string;
  lastMessagePreview?: string;
  createdAt: string;
  updatedAt: string;
}
