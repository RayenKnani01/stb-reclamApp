"use client";

import { use } from "react";
import useSWR from "swr";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, Bot, Trash2, User } from "lucide-react";
import { deleteChatSession, getChatSession } from "@/lib/api";

export default function ChatSessionDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params);
  const router = useRouter();
  const { data: session } = useSWR(["admin-chat-session", id], () => getChatSession(id));

  if (!session) {
    return <div className="p-8 text-sm text-gray-400">Chargement...</div>;
  }

  async function handleDelete() {
    if (!window.confirm("Supprimer définitivement cette session de chatbot ? Cette action est irréversible.")) return;
    await deleteChatSession(id);
    router.push("/dashboard/chatbot");
  }

  return (
    <div className="page-enter p-8">
      <Link href="/dashboard/chatbot" className="mb-4 inline-flex items-center gap-1.5 text-sm text-gray-500 hover:text-stb-primary">
        <ArrowLeft size={16} /> Retour aux conversations
      </Link>

      <div className="mb-6 flex items-start justify-between gap-4">
        <div>
          <h1 className="text-xl font-black text-gray-900">{session.userId?.fullName ?? "Client"}</h1>
          <p className="text-sm text-gray-500">{session.userId?.email}</p>
        </div>
        <button
          onClick={handleDelete}
          className="flex items-center gap-1.5 rounded-lg bg-red-50 px-3 py-2 text-xs font-semibold text-red-600 transition hover:bg-red-100"
        >
          <Trash2 size={14} /> Supprimer
        </button>
      </div>

      <div className="max-w-2xl space-y-3 rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
        {session.messages.map((m, i) => (
          <div key={i} className={`flex items-start gap-2 ${m.role === "user" ? "justify-end" : ""}`}>
            {m.role === "assistant" && (
              <div className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-blue-100 text-stb-accent">
                <Bot size={14} />
              </div>
            )}
            <div
              className={`max-w-[75%] rounded-2xl px-3.5 py-2 text-sm ${
                m.role === "user" ? "bg-stb-primary text-white" : "bg-gray-100 text-gray-800"
              }`}
            >
              {m.content}
              <p className={`mt-1 text-[10px] ${m.role === "user" ? "text-white/60" : "text-gray-400"}`}>
                {new Date(m.timestamp).toLocaleTimeString("fr-FR")}
              </p>
            </div>
            {m.role === "user" && (
              <div className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-stb-primary text-white">
                <User size={14} />
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
