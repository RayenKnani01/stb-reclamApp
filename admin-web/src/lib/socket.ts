import { io, type Socket } from "socket.io-client";
import { getAccessToken } from "./auth";

let socket: Socket | null = null;

/** Single app-wide socket, authenticated the same way as the backend gateway expects (auth.token handshake field). */
export function getSocket(): Socket | null {
  const token = getAccessToken();
  if (!token) return null;

  if (socket?.connected) return socket;

  const baseURL = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:3000/api";
  const origin = baseURL.replace(/\/api\/?$/, "");

  socket?.disconnect();
  socket = io(origin, {
    transports: ["websocket"],
    auth: { token },
    autoConnect: true,
  });
  return socket;
}

export function disconnectSocket() {
  socket?.disconnect();
  socket = null;
}
