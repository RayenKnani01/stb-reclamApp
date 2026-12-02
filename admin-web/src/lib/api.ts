import axios from "axios";
import { clearSession, getAccessToken } from "./auth";
import type {
  AdminUser,
  ChatSessionDetail,
  ChatSessionSummary,
  Claim,
  ClaimStatus,
  Conversation,
  CurrentUser,
  DashboardStats,
  PageMeta,
  WorkflowEvent,
} from "./types";

const baseURL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:3000/api";

export const api = axios.create({ baseURL });

api.interceptors.request.use((config) => {
  const token = getAccessToken();
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

api.interceptors.response.use(
  (res) => res,
  (error) => {
    if (error.response?.status === 401 && typeof window !== "undefined") {
      clearSession();
      if (!window.location.pathname.startsWith("/login")) {
        window.location.href = "/login";
      }
    }
    return Promise.reject(error);
  },
);

function unwrap<T>(promise: Promise<{ data: { data: T } }>): Promise<T> {
  return promise.then((res) => res.data.data);
}

// ─── Auth ──────────────────────────────────────────────────────────────────

export async function login(email: string, password: string) {
  const res = await api.post<{
    success: boolean;
    data: { accessToken: string; refreshToken: string; user: CurrentUser };
  }>("/auth/login", { email, password });
  return res.data.data;
}

// ─── Dashboard ─────────────────────────────────────────────────────────────

export function getDashboardStats() {
  return unwrap<DashboardStats>(api.get("/admin/dashboard/stats"));
}

// ─── Claims ────────────────────────────────────────────────────────────────

export interface ListClaimsParams {
  page?: number;
  limit?: number;
  status?: string;
  category?: string;
  priority?: string;
  assignedAgentId?: string;
  search?: string;
  sortBy?: string;
  sortOrder?: "asc" | "desc";
}

export async function listClaims(params: ListClaimsParams) {
  const res = await api.get<{ success: boolean; data: Claim[]; meta: PageMeta }>("/admin/claims", { params });
  return { items: res.data.data, meta: res.data.meta };
}

export function getClaim(id: string) {
  return unwrap<Claim>(api.get(`/admin/claims/${id}`));
}

export function getClaimWorkflow(id: string) {
  return unwrap<WorkflowEvent[]>(api.get(`/claims/${id}/workflow`));
}

export function transitionClaim(id: string, status: ClaimStatus, comment?: string) {
  return unwrap<Claim>(api.patch(`/admin/claims/${id}/status`, { status, comment }));
}

export function assignClaim(id: string, agentId: string) {
  return unwrap<Claim>(api.patch(`/admin/claims/${id}/assign`, { agentId }));
}

export function deleteClaim(id: string) {
  return api.delete<{ success: boolean; data: { message: string } }>(`/admin/claims/${id}`);
}

// ─── Users ─────────────────────────────────────────────────────────────────

export interface ListUsersParams {
  page?: number;
  limit?: number;
  search?: string;
  role?: string;
}

export async function listUsers(params: ListUsersParams) {
  const res = await api.get<{ success: boolean; data: AdminUser[]; meta: PageMeta }>("/admin/users", { params });
  return { items: res.data.data, meta: res.data.meta };
}

export function getUser(id: string) {
  return unwrap<AdminUser>(api.get(`/admin/users/${id}`));
}

export function updateUserRole(id: string, role: string) {
  return unwrap<AdminUser>(api.patch(`/admin/users/${id}/role`, { role }));
}

export function updateUserStatus(id: string, isActive: boolean) {
  return unwrap<AdminUser>(api.patch(`/admin/users/${id}/status`, { isActive }));
}

export function listAgents() {
  return unwrap<{ _id: string; fullName: string; email: string; role: string }[]>(api.get("/admin/agents"));
}

export function deleteUser(id: string) {
  return api.delete<{ success: boolean; data: { message: string } }>(`/admin/users/${id}`);
}

// ─── Notifications ───────────────────────────────────────────────────────────

export function broadcastNotification(title: string, body: string, userId?: string, userIds?: string[]) {
  return api.post<{ success: boolean; data: { message: string } }>("/admin/notifications/broadcast", {
    title,
    body,
    userId,
    userIds,
  });
}

// ─── Chatbot logs ────────────────────────────────────────────────────────────

export async function listChatSessions(page = 1, limit = 20) {
  const res = await api.get<{ success: boolean; data: ChatSessionSummary[]; meta: PageMeta }>(
    "/admin/chatbot/sessions",
    { params: { page, limit } },
  );
  return { items: res.data.data, meta: res.data.meta };
}

export function getChatSession(id: string) {
  return unwrap<ChatSessionDetail>(api.get(`/admin/chatbot/sessions/${id}`));
}

export function deleteChatSession(id: string) {
  return api.delete<{ success: boolean; data: { message: string } }>(`/admin/chatbot/sessions/${id}`);
}

// ─── Messaging ─────────────────────────────────────────────────────────────

export async function listConversations(params: { page?: number; limit?: number; search?: string }) {
  const res = await api.get<{ success: boolean; data: Conversation[]; meta: PageMeta }>(
    "/admin/messaging/conversations",
    { params },
  );
  return { items: res.data.data, meta: res.data.meta };
}

export function getConversation(id: string) {
  return unwrap<Conversation>(api.get(`/admin/messaging/conversations/${id}`));
}

export function deleteConversation(id: string) {
  return api.delete<{ success: boolean; data: { message: string } }>(`/admin/messaging/conversations/${id}`);
}

export function sendConversationMessage(id: string, content: string, claimId?: string) {
  return unwrap<Conversation>(api.post(`/admin/messaging/conversations/${id}/messages`, { content, claimId }));
}

export function startConversation(clientId: string, content: string, claimId?: string) {
  return unwrap<Conversation>(api.post("/admin/messaging/start", { clientId, content, claimId }));
}

export function reactToMessage(conversationId: string, messageId: string, emoji: string) {
  return unwrap<Conversation>(
    api.post(`/admin/messaging/conversations/${conversationId}/messages/${messageId}/react`, { emoji }),
  );
}
