"use client";

import { useState } from "react";
import useSWR from "swr";
import { useRouter } from "next/navigation";
import { ChevronLeft, ChevronRight, MessageSquare, Trash2 } from "lucide-react";
import { deleteChatSession, listChatSessions } from "@/lib/api";

export default function ChatbotSessionsPage() {
  const router = useRouter();
  const [page, setPage] = useState(1);
  const { data, isLoading, mutate } = useSWR(["admin-chat-sessions", page], () => listChatSessions(page, 20), {
    keepPreviousData: true,
  });

  async function handleDelete(e: React.MouseEvent, id: string, clientName: string) {
    e.stopPropagation();
    if (!window.confirm(`Supprimer définitivement la session de chatbot de ${clientName} ? Cette action est irréversible.`)) return;
    await deleteChatSession(id);
    await mutate();
  }

  return (
    <div className="page-enter p-8">
      <div className="mb-6">
        <h1 className="text-2xl font-black text-gray-900">Conversations avec l&apos;assistant IA</h1>
        <p className="text-sm text-gray-500">{data?.meta.total ?? "…"} session(s) au total</p>
      </div>

      <div className="overflow-hidden rounded-2xl bg-white shadow-sm ring-1 ring-black/5">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-gray-100 bg-gray-50 text-xs font-semibold uppercase tracking-wide text-gray-500">
            <tr>
              <th className="px-4 py-3">Client</th>
              <th className="px-4 py-3">Dernier message</th>
              <th className="px-4 py-3">Messages</th>
              <th className="px-4 py-3">Dernière activité</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {isLoading && (
              <tr>
                <td colSpan={5} className="px-4 py-10 text-center text-gray-400">
                  Chargement...
                </td>
              </tr>
            )}
            {!isLoading && data?.items.length === 0 && (
              <tr>
                <td colSpan={5} className="px-4 py-16 text-center text-gray-400">
                  <MessageSquare className="mx-auto mb-2 text-gray-300" size={32} />
                  Aucune conversation pour le moment
                </td>
              </tr>
            )}
            {data?.items.map((s) => (
              <tr
                key={s._id}
                onClick={() => router.push(`/dashboard/chatbot/${s._id}`)}
                className="cursor-pointer border-b border-gray-50 transition hover:bg-blue-50/40"
              >
                <td className="px-4 py-3 font-medium text-gray-900">{s.user?.fullName ?? "—"}</td>
                <td className="max-w-[360px] truncate px-4 py-3 text-gray-600">{s.lastMessage?.content}</td>
                <td className="px-4 py-3 text-gray-500">{s.messageCount}</td>
                <td className="px-4 py-3 text-gray-500">{new Date(s.updatedAt).toLocaleString("fr-FR")}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center justify-end">
                    <button
                      onClick={(e) => handleDelete(e, s._id, s.user?.fullName ?? "ce client")}
                      title="Supprimer"
                      className="rounded-lg p-1.5 text-gray-400 transition hover:bg-red-50 hover:text-red-600"
                    >
                      <Trash2 size={14} />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {data && data.meta.totalPages > 1 && (
        <div className="mt-4 flex items-center justify-between text-sm text-gray-500">
          <span>
            Page {data.meta.page} / {data.meta.totalPages}
          </span>
          <div className="flex gap-2">
            <button
              disabled={page <= 1}
              onClick={() => setPage((p) => p - 1)}
              className="flex items-center gap-1 rounded-lg border border-gray-200 bg-white px-3 py-1.5 disabled:opacity-40"
            >
              <ChevronLeft size={14} /> Précédent
            </button>
            <button
              disabled={page >= data.meta.totalPages}
              onClick={() => setPage((p) => p + 1)}
              className="flex items-center gap-1 rounded-lg border border-gray-200 bg-white px-3 py-1.5 disabled:opacity-40"
            >
              Suivant <ChevronRight size={14} />
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
