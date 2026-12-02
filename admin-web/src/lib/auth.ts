import type { CurrentUser } from "./types";

const ACCESS_TOKEN_KEY = "stb_admin_access_token";
const REFRESH_TOKEN_KEY = "stb_admin_refresh_token";
const USER_KEY = "stb_admin_user";

export function saveSession(accessToken: string, refreshToken: string, user: CurrentUser) {
  localStorage.setItem(ACCESS_TOKEN_KEY, accessToken);
  localStorage.setItem(REFRESH_TOKEN_KEY, refreshToken);
  localStorage.setItem(USER_KEY, JSON.stringify(user));
}

export function getAccessToken(): string | null {
  if (typeof window === "undefined") return null;
  return localStorage.getItem(ACCESS_TOKEN_KEY);
}

export function getCurrentUser(): CurrentUser | null {
  if (typeof window === "undefined") return null;
  const raw = localStorage.getItem(USER_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw) as CurrentUser;
  } catch {
    return null;
  }
}

export function clearSession() {
  localStorage.removeItem(ACCESS_TOKEN_KEY);
  localStorage.removeItem(REFRESH_TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
}

export function isStaff(user: CurrentUser | null): boolean {
  return user?.role === "ADMIN" || user?.role === "AGENT";
}
