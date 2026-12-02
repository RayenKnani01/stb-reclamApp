"use client";

import { useEffect, useRef, useState, type FormEvent } from "react";
import useSWR from "swr";
import { useSearchParams } from "next/navigation";
import {
  Search,
  MessageCirclePlus,
  MessageCircle,
  Send,
  Headset,
  Receipt,
  X,
  User as UserIcon,
  Trash2,
} from "lucide-react";
import {
  deleteConversation,
  getConversation,
  getUser,
  listConversations,
  listUsers,
  reactToMessage,
  sendConversationMessage,
  startConversation,
} from "@/lib/api";
import { getSocket } from "@/lib/socket";
import { getCurrentUser } from "@/lib/auth";
import { REACTION_EMOJIS, type AdminUser, type Conversation, type SupportMessage } from "@/lib/types";

function initials(name: string) {
  return name.trim().slice(0, 2).toUpperCase();
}

function relativeTime(iso?: string) {
  if (!iso) return "";
  const diffMs = Date.now() - new Date(iso).getTime();
  const mins = Math.floor(diffMs / 60000);
  if (mins < 1) return "à l'instant";
  if (mins < 60) return `il y a ${mins} min`;
  const hours = Math.floor(mins / 60);
  if (hours < 24) return `il y a ${hours} h`;
  const days = Math.floor(hours / 24);
  if (days < 7) return `il y a ${days} j`;
  return new Date(iso).toLocaleDateString("fr-FR");
}

export default function MessagesPage() {
  const searchParams = useSearchParams();
  const urlClientId = searchParams.get("clientId");
  const presetClaimId = searchParams.get("claimId") ?? undefined;
  const presetClaimReference = searchParams.get("claimReference") ?? undefined;

  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [composing, setComposing] = useState(Boolean(urlClientId));
  const [composeClientId, setComposeClientId] = useState<string | null>(urlClientId);
  const [listSearch, setListSearch] = useState("");

  const { data: list, isLoading: listLoading, mutate: mutateList } = useSWR(
    ["admin-conversations", listSearch],
    () => listConversations({ page: 1, limit: 50, search: listSearch || undefined }),
    { keepPreviousData: true },
  );

  // The full client directory — lets admin reach anyone, not only people who've already written in.
  const { data: allClients, isLoading: clientsLoading } = useSWR(
    ["admin-clients-directory", listSearch],
    () => listUsers({ role: "CLIENT", limit: 100, search: listSearch || undefined }),
  );

  const { data: thread, mutate: mutateThread } = useSWR(
    selectedId ? ["admin-conversation", selectedId] : null,
    () => getConversation(selectedId!),
  );

  useEffect(() => {
    const socket = getSocket();
    if (!socket) return;
    const onNew = (payload: { conversationId: string }) => {
      mutateList();
      if (payload.conversationId === selectedId) mutateThread();
    };
    const onRead = (payload: { conversationId: string }) => {
      mutateList();
      if (payload.conversationId === selectedId) mutateThread();
    };
    socket.on("messaging:new", onNew);
    socket.on("messaging:read", onRead);
    socket.on("messaging:reaction", onNew);
    return () => {
      socket.off("messaging:new", onNew);
      socket.off("messaging:read", onRead);
      socket.off("messaging:reaction", onNew);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [selectedId]);

  function openConversation(id: string) {
    setSelectedId(id);
    setComposing(false);
  }

  function openCompose(clientId?: string) {
    setComposeClientId(clientId ?? null);
    setComposing(true);
    setSelectedId(null);
  }

  async function handleStarted(conversation: Conversation) {
    setComposing(false);
    setSelectedId(conversation._id);
    await mutateList();
  }

  async function handleDeleteConversation(e: React.MouseEvent, id: string, clientName: string) {
    e.stopPropagation();
    if (!window.confirm(`Supprimer définitivement la conversation avec ${clientName} ? Cette action est irréversible.`)) return;
    await deleteConversation(id);
    if (id === selectedId) setSelectedId(null);
    await mutateList();
  }

  return (
    <div className="page-enter flex h-full">
      {/* Conversation list */}
      <div className="flex w-96 shrink-0 flex-col border-r border-gray-100 bg-white">
        <div className="border-b border-gray-100 p-5">
          <div className="mb-3 flex items-center justify-between">
            <h1 className="text-xl font-black tracking-tight text-gray-900">Messagerie</h1>
            <button
              onClick={() => openCompose()}
              title="Nouveau message"
              className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-r from-stb-primary to-stb-accent text-white shadow-md shadow-stb-primary/20 transition hover:brightness-105"
            >
              <MessageCirclePlus size={18} />
            </button>
          </div>
          <div className="relative">
            <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
            <input
              value={listSearch}
              onChange={(e) => setListSearch(e.target.value)}
              placeholder="Rechercher un client..."
              className="w-full rounded-xl border border-gray-200 bg-gray-50 py-2 pl-9 pr-3 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
            />
          </div>
        </div>

        <div className="flex-1 overflow-y-auto">
          {listLoading && <div className="px-4 py-10 text-center text-sm text-gray-400">Chargement...</div>}

          {!listLoading && (list?.items.length ?? 0) > 0 && (
            <p className="px-4 pb-1.5 pt-3 text-[11px] font-bold uppercase tracking-wide text-gray-400">Conversations</p>
          )}
          {list?.items.map((c) => {
            const unread = c.staffUnreadCount > 0;
            const clientName = c.clientId?.fullName ?? "Utilisateur supprimé";
            const active = !composing && c._id === selectedId;
            return (
              <div key={c._id} className={`group relative border-b border-gray-50 ${active ? "bg-blue-50" : "hover:bg-gray-50"}`}>
                <button
                  onClick={() => openConversation(c._id)}
                  className="flex w-full items-center gap-3 py-3.5 pl-4 pr-11 text-left"
                >
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-stb-primary text-xs font-bold text-white">
                    {initials(clientName)}
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-2">
                      <p className={`truncate text-sm ${unread ? "font-bold text-gray-900" : "font-semibold text-gray-800"}`}>
                        {clientName}
                      </p>
                      <span className="shrink-0 text-[11px] text-gray-400">{relativeTime(c.lastMessageAt)}</span>
                    </div>
                    <div className="mt-0.5 flex items-center justify-between gap-2">
                      <p className={`truncate text-xs ${unread ? "font-medium text-gray-700" : "text-gray-500"}`}>
                        {c.lastMessagePreview ?? "Aucun message"}
                      </p>
                      {unread && (
                        <span className="flex h-4.5 min-w-4.5 shrink-0 items-center justify-center rounded-full bg-stb-accent px-1.5 text-[10px] font-bold text-white">
                          {c.staffUnreadCount}
                        </span>
                      )}
                    </div>
                  </div>
                </button>
                <button
                  onClick={(e) => handleDeleteConversation(e, c._id, clientName)}
                  title="Supprimer la conversation"
                  className="absolute right-2 top-1/2 -translate-y-1/2 rounded-lg p-1.5 text-gray-300 opacity-0 transition hover:bg-red-50 hover:text-red-600 group-hover:opacity-100"
                >
                  <Trash2 size={14} />
                </button>
              </div>
            );
          })}

          {/* All clients — reach anyone, whether or not they've already written in */}
          {(() => {
            const conversedIds = new Set((list?.items ?? []).map((c) => c.clientId?._id).filter(Boolean));
            const rest = (allClients?.items ?? []).filter((u) => !conversedIds.has(u._id));
            if (!clientsLoading && rest.length === 0 && (list?.items.length ?? 0) > 0) return null;
            return (
              <>
                <p className="px-4 pb-1.5 pt-4 text-[11px] font-bold uppercase tracking-wide text-gray-400">Tous les clients</p>
                {clientsLoading && rest.length === 0 && (
                  <div className="px-4 py-6 text-center text-sm text-gray-400">Chargement...</div>
                )}
                {!clientsLoading && rest.length === 0 && (list?.items.length ?? 0) === 0 && (
                  <div className="px-4 py-16 text-center text-gray-400">
                    <MessageCircle className="mx-auto mb-2 text-gray-300" size={28} />
                    <p className="text-sm">Aucun client trouvé</p>
                  </div>
                )}
                {rest.map((u) => {
                  const active = composing && composeClientId === u._id;
                  return (
                    <button
                      key={u._id}
                      onClick={() => openCompose(u._id)}
                      className={`flex w-full items-center gap-3 border-b border-gray-50 px-4 py-3 text-left transition-colors ${
                        active ? "bg-blue-50" : "hover:bg-gray-50"
                      }`}
                    >
                      <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-gray-200 text-xs font-bold text-gray-600">
                        {initials(u.fullName)}
                      </div>
                      <div className="min-w-0 flex-1">
                        <p className="truncate text-sm font-medium text-gray-800">{u.fullName}</p>
                        <p className="truncate text-xs text-gray-400">{u.email}</p>
                      </div>
                    </button>
                  );
                })}
              </>
            );
          })()}
        </div>
      </div>

      {/* Main panel */}
      <div className="flex-1 bg-[#F3F6FB]">
        {composing ? (
          <ComposePanel
            presetClientId={composeClientId}
            claimId={composeClientId === urlClientId ? presetClaimId : undefined}
            claimReference={composeClientId === urlClientId ? presetClaimReference : undefined}
            onCancel={() => setComposing(false)}
            onSent={handleStarted}
          />
        ) : selectedId && thread ? (
          <ThreadPanel
            conversation={thread}
            onSend={async (content, claimId) => {
              await sendConversationMessage(selectedId, content, claimId);
              await Promise.all([mutateThread(), mutateList()]);
            }}
            onReact={async (messageId, emoji) => {
              await reactToMessage(selectedId, messageId, emoji);
              await Promise.all([mutateThread(), mutateList()]);
            }}
            onDelete={async () => {
              const clientName = thread.clientId?.fullName ?? "cet utilisateur";
              if (!window.confirm(`Supprimer définitivement la conversation avec ${clientName} ? Cette action est irréversible.`)) return;
              await deleteConversation(selectedId);
              setSelectedId(null);
              await mutateList();
            }}
          />
        ) : (
          <div className="flex h-full flex-col items-center justify-center text-gray-400">
            <div className="mb-3 flex h-16 w-16 items-center justify-center rounded-full bg-white shadow-sm ring-1 ring-black/5">
              <Headset size={26} className="text-gray-300" />
            </div>
            <p className="text-sm">Sélectionnez une conversation ou démarrez-en une nouvelle</p>
          </div>
        )}
      </div>
    </div>
  );
}

// ─── Thread panel ────────────────────────────────────────────────────────────

function dayLabel(iso: string) {
  const d = new Date(iso);
  const today = new Date();
  const yesterday = new Date(today);
  yesterday.setDate(today.getDate() - 1);
  const sameDay = (a: Date, b: Date) => a.toDateString() === b.toDateString();
  if (sameDay(d, today)) return "Aujourd'hui";
  if (sameDay(d, yesterday)) return "Hier";
  return d.toLocaleDateString("fr-FR", { day: "numeric", month: "long", year: "numeric" });
}

function ThreadPanel({
  conversation,
  onSend,
  onReact,
  onDelete,
}: {
  conversation: Conversation;
  onSend: (content: string, claimId?: string) => Promise<void>;
  onReact: (messageId: string, emoji: string) => Promise<void>;
  onDelete: () => Promise<void>;
}) {
  const [text, setText] = useState("");
  const [sending, setSending] = useState(false);
  const bottomRef = useRef<HTMLDivElement>(null);
  const clientName = conversation.clientId?.fullName ?? "Utilisateur supprimé";
  const meId = getCurrentUser()?.id;

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [conversation.messages.length]);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!text.trim()) return;
    setSending(true);
    try {
      await onSend(text.trim());
      setText("");
    } finally {
      setSending(false);
    }
  }

  return (
    <div className="flex h-full flex-col">
      <div className="flex items-center gap-3 border-b border-gray-100 bg-white px-6 py-4 shadow-sm">
        <div className="flex h-9 w-9 items-center justify-center rounded-full bg-stb-primary text-xs font-bold text-white">
          {initials(clientName)}
        </div>
        <div className="min-w-0 flex-1">
          <p className="text-sm font-bold text-gray-900">{clientName}</p>
          <p className="text-xs text-gray-500">{conversation.clientId?.email ?? ""}</p>
        </div>
        <button
          onClick={onDelete}
          title="Supprimer la conversation"
          className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg text-gray-400 transition hover:bg-red-50 hover:text-red-600"
        >
          <Trash2 size={16} />
        </button>
      </div>

      <div className="flex-1 overflow-y-auto px-6 pb-6 pt-14">
        {conversation.messages.length === 0 ? (
          <div className="flex h-full flex-col items-center justify-center text-gray-400">
            <Headset size={32} className="mb-2 text-gray-300" />
            Aucun message pour l&apos;instant
          </div>
        ) : (
          <div className="mx-auto flex max-w-2xl flex-col gap-1">
            {conversation.messages.map((m, i) => {
              const day = dayLabel(m.createdAt);
              const prevDay = i > 0 ? dayLabel(conversation.messages[i - 1].createdAt) : null;
              const showDaySeparator = day !== prevDay;
              return (
                <MessageBubble
                  key={m._id ?? i}
                  message={m}
                  showDaySeparator={showDaySeparator}
                  dayText={day}
                  meId={meId}
                  onReact={(emoji) => onReact(m._id, emoji)}
                />
              );
            })}
            <div ref={bottomRef} />
          </div>
        )}
      </div>

      <form onSubmit={handleSubmit} className="flex items-center gap-3 border-t border-gray-100 bg-white px-6 py-4">
        <input
          value={text}
          onChange={(e) => setText(e.target.value)}
          placeholder="Écrivez votre réponse..."
          className="flex-1 rounded-xl border border-gray-200 px-4 py-2.5 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
        />
        <button
          type="submit"
          disabled={sending || !text.trim()}
          className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-gradient-to-r from-stb-primary to-stb-accent text-white shadow-lg shadow-stb-primary/20 transition hover:brightness-105 disabled:opacity-50 disabled:hover:brightness-100"
        >
          <Send size={18} />
        </button>
      </form>
    </div>
  );
}

// ─── Message bubble ──────────────────────────────────────────────────────────

function MessageBubble({
  message,
  showDaySeparator,
  dayText,
  meId,
  onReact,
}: {
  message: SupportMessage;
  showDaySeparator: boolean;
  dayText: string;
  meId?: string;
  onReact: (emoji: string) => void;
}) {
  const isStaff = message.senderRole === "STAFF";
  const myReaction = meId ? message.reactions.find((r) => r.userId === meId)?.emoji : undefined;

  const grouped: { emoji: string; count: number; mine: boolean }[] = [];
  for (const r of message.reactions) {
    const existing = grouped.find((g) => g.emoji === r.emoji);
    if (existing) {
      existing.count += 1;
      if (r.userId === meId) existing.mine = true;
    } else {
      grouped.push({ emoji: r.emoji, count: 1, mine: r.userId === meId });
    }
  }

  return (
    <>
      {showDaySeparator && (
        <div className="my-4 flex items-center justify-center">
          <span className="rounded-full bg-white px-3 py-1 text-[11px] font-semibold text-gray-400 shadow-sm ring-1 ring-black/5">
            {dayText}
          </span>
        </div>
      )}
      <div className={`group flex pt-6 pb-1 ${isStaff ? "justify-end" : "justify-start"}`}>
        <div className={`relative max-w-[75%] ${grouped.length > 0 ? "mb-3" : ""}`}>
          {message.claimReference && (
            <div
              className={`mb-1 flex w-fit items-center gap-1 rounded-full px-2.5 py-1 text-[11px] font-semibold ${
                isStaff ? "ml-auto bg-blue-50 text-stb-accent" : "bg-gray-100 text-gray-600"
              }`}
            >
              <Receipt size={11} /> {message.claimReference}
            </div>
          )}

          {/* Hover reaction toolbar — Messenger-style floating emoji row */}
          <div
            className={`pointer-events-none absolute -top-10 z-10 flex items-center gap-0.5 rounded-full bg-white px-1.5 py-1 opacity-0 shadow-lg ring-1 ring-black/5 transition-all duration-150 group-hover:pointer-events-auto group-hover:opacity-100 ${
              isStaff ? "right-0" : "left-0"
            }`}
          >
            {REACTION_EMOJIS.map((emoji) => (
              <button
                key={emoji}
                type="button"
                onClick={() => onReact(emoji)}
                title={emoji === myReaction ? "Retirer la réaction" : "Réagir"}
                className={`rounded-full p-1 text-base leading-none transition hover:scale-125 ${
                  emoji === myReaction ? "bg-blue-50" : ""
                }`}
              >
                {emoji}
              </button>
            ))}
          </div>

          <div
            className={`rounded-2xl px-4 py-2.5 text-sm shadow-sm transition-shadow group-hover:shadow-md ${
              isStaff ? "bg-stb-primary text-white" : "bg-white text-gray-800 ring-1 ring-black/5"
            }`}
          >
            {message.content}
          </div>

          {grouped.length > 0 && (
            <div className={`absolute -bottom-3 flex gap-0.5 ${isStaff ? "right-1" : "left-1"}`}>
              {grouped.map((g) => (
                <button
                  type="button"
                  key={g.emoji}
                  onClick={() => onReact(g.emoji)}
                  className={`flex items-center gap-0.5 rounded-full border px-1.5 py-0.5 text-[11px] shadow-sm transition hover:scale-105 ${
                    g.mine ? "border-stb-accent bg-blue-50" : "border-gray-100 bg-white"
                  }`}
                >
                  <span>{g.emoji}</span>
                  {g.count > 1 && <span className="font-semibold text-gray-500">{g.count}</span>}
                </button>
              ))}
            </div>
          )}

          <div className={`mt-1 flex items-center gap-1 text-[11px] text-gray-400 ${isStaff ? "justify-end" : "justify-start"}`}>
            <span>{new Date(message.createdAt).toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit" })}</span>
            {isStaff && <span className={message.readAt ? "text-stb-accent" : ""}>{message.readAt ? "Lu" : "Envoyé"}</span>}
          </div>
        </div>
      </div>
    </>
  );
}

// ─── Compose panel ───────────────────────────────────────────────────────────

function ComposePanel({
  presetClientId,
  claimId,
  claimReference,
  onCancel,
  onSent,
}: {
  presetClientId: string | null;
  claimId?: string;
  claimReference?: string;
  onCancel: () => void;
  onSent: (conversation: Conversation) => void;
}) {
  const { data: presetClient } = useSWR(
    presetClientId ? ["compose-preset-client", presetClientId] : null,
    () => getUser(presetClientId!),
  );

  const [pickedClient, setPickedClient] = useState<AdminUser | null>(null);
  const [search, setSearch] = useState("");
  const [content, setContent] = useState("");
  const [sending, setSending] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const selected = pickedClient ?? presetClient ?? null;

  const { data: results } = useSWR(
    !selected && search.trim().length > 0 ? ["compose-user-search", search] : null,
    () => listUsers({ search, limit: 10, role: "CLIENT" }),
  );

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!selected || !content.trim()) return;
    setSending(true);
    setError(null);
    try {
      const conversation = await startConversation(selected._id, content.trim(), claimId);
      setContent("");
      setPickedClient(null);
      onSent(conversation);
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur d'envoi");
    } finally {
      setSending(false);
    }
  }

  return (
    <div className="flex h-full flex-col">
      <div className="flex items-center justify-between border-b border-gray-100 bg-white px-6 py-4">
        <p className="text-sm font-bold text-gray-900">Nouveau message</p>
        <button onClick={onCancel} className="rounded-lg p-1.5 text-gray-400 hover:bg-gray-100 hover:text-gray-600">
          <X size={18} />
        </button>
      </div>

      <div className="flex flex-1 items-start justify-center overflow-y-auto px-6 py-10">
        <div className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
          {error && <div className="mb-4 rounded-xl bg-red-50 px-4 py-2.5 text-sm text-red-700">{error}</div>}

          {claimReference && (
            <div className="mb-4 flex items-center gap-2 rounded-xl bg-blue-50 px-4 py-2.5 text-sm text-stb-accent">
              <Receipt size={16} /> Concernant la réclamation <span className="font-bold">{claimReference}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="mb-1 block text-sm font-medium text-gray-700">Destinataire</label>

              {selected ? (
                <div className="flex items-center gap-3 rounded-xl border border-gray-200 bg-gray-50 px-3 py-2.5">
                  <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-stb-primary text-xs font-bold text-white">
                    {initials(selected.fullName)}
                  </div>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold text-gray-900">{selected.fullName}</p>
                    <p className="truncate text-xs text-gray-500">{selected.email}</p>
                  </div>
                  {!presetClientId && (
                    <button
                      type="button"
                      onClick={() => setPickedClient(null)}
                      className="rounded-full p-1 text-gray-400 hover:bg-gray-200 hover:text-gray-600"
                    >
                      <X size={16} />
                    </button>
                  )}
                </div>
              ) : (
                <>
                  <div className="relative">
                    <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
                    <input
                      value={search}
                      onChange={(e) => setSearch(e.target.value)}
                      placeholder="Rechercher un client par nom, email ou CIN..."
                      className="w-full rounded-xl border border-gray-200 py-2.5 pl-9 pr-3 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
                    />
                  </div>
                  {search.trim().length > 0 && (
                    <div className="mt-1.5 max-h-48 overflow-y-auto rounded-xl border border-gray-100 shadow-sm">
                      {results?.items.length === 0 && (
                        <p className="px-3 py-2.5 text-sm text-gray-400">Aucun client trouvé</p>
                      )}
                      {results?.items.map((u) => (
                        <button
                          type="button"
                          key={u._id}
                          onClick={() => {
                            setPickedClient(u);
                            setSearch("");
                          }}
                          className="flex w-full items-center gap-2 px-3 py-2 text-left text-sm transition hover:bg-gray-50"
                        >
                          <UserIcon size={14} className="text-gray-400" />
                          <span className="font-medium text-gray-900">{u.fullName}</span>
                          <span className="text-gray-400">— {u.email}</span>
                        </button>
                      ))}
                    </div>
                  )}
                </>
              )}
            </div>

            <div>
              <label className="mb-1 block text-sm font-medium text-gray-700">Message</label>
              <textarea
                required
                maxLength={2000}
                rows={5}
                value={content}
                onChange={(e) => setContent(e.target.value)}
                placeholder="Écrivez votre message..."
                className="w-full rounded-xl border border-gray-200 px-3 py-2.5 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
              />
            </div>

            <button
              type="submit"
              disabled={sending || !selected || !content.trim()}
              className="flex items-center gap-2 rounded-xl bg-gradient-to-r from-stb-primary to-stb-accent px-5 py-2.5 text-sm font-bold text-white shadow-lg shadow-stb-primary/20 transition hover:brightness-105 disabled:opacity-50 disabled:hover:brightness-100"
            >
              <Send size={16} /> {sending ? "Envoi en cours..." : "Envoyer"}
            </button>
          </form>
        </div>
      </div>
    </div>
  );
}
