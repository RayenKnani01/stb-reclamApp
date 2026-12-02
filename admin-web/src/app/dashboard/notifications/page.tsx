"use client";

import { useState, type FormEvent } from "react";
import useSWR from "swr";
import { Send, CheckCircle2, X, Search, Users, User } from "lucide-react";
import { broadcastNotification, listUsers } from "@/lib/api";
import type { AdminUser } from "@/lib/types";

type Mode = "ALL" | "SPECIFIC";

export default function NotificationsPage() {
  const [mode, setMode] = useState<Mode>("ALL");
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [search, setSearch] = useState("");
  const [selected, setSelected] = useState<AdminUser[]>([]);
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const { data } = useSWR(
    mode === "SPECIFIC" && search.trim().length > 0 ? ["notif-user-search", search] : null,
    () => listUsers({ search, limit: 10 }),
  );

  function toggleSelect(u: AdminUser) {
    setSelected((prev) =>
      prev.some((s) => s._id === u._id) ? prev.filter((s) => s._id !== u._id) : [...prev, u],
    );
  }

  function removeSelected(id: string) {
    setSelected((prev) => prev.filter((s) => s._id !== id));
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (mode === "SPECIFIC" && selected.length === 0) {
      setError("Sélectionnez au moins un utilisateur");
      return;
    }
    setBusy(true);
    setError(null);
    setResult(null);
    try {
      const userIds = mode === "SPECIFIC" ? selected.map((s) => s._id) : undefined;
      const res = await broadcastNotification(title, body, undefined, userIds);
      setResult(res.data.data.message);
      setTitle("");
      setBody("");
      setSelected([]);
      setSearch("");
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur d'envoi");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="page-enter p-8">
      <div className="mb-6">
        <h1 className="text-2xl font-black text-gray-900">Notifications</h1>
        <p className="text-sm text-gray-500">Envoyer un message à tous les clients ou à des utilisateurs spécifiques</p>
      </div>

      <div className="max-w-xl rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
        {result && (
          <div className="mb-4 flex items-center gap-2 rounded-lg bg-green-50 px-4 py-2.5 text-sm text-green-700">
            <CheckCircle2 size={16} /> {result}
          </div>
        )}
        {error && <div className="mb-4 rounded-lg bg-red-50 px-4 py-2.5 text-sm text-red-700">{error}</div>}

        <div className="mb-4 flex gap-2">
          <button
            type="button"
            onClick={() => setMode("ALL")}
            className={`flex flex-1 items-center justify-center gap-1.5 rounded-lg border px-3 py-2 text-sm font-semibold transition ${
              mode === "ALL"
                ? "border-stb-accent bg-blue-50 text-stb-accent"
                : "border-gray-200 text-gray-500 hover:bg-gray-50"
            }`}
          >
            <Users size={15} /> Tous les clients
          </button>
          <button
            type="button"
            onClick={() => setMode("SPECIFIC")}
            className={`flex flex-1 items-center justify-center gap-1.5 rounded-lg border px-3 py-2 text-sm font-semibold transition ${
              mode === "SPECIFIC"
                ? "border-stb-accent bg-blue-50 text-stb-accent"
                : "border-gray-200 text-gray-500 hover:bg-gray-50"
            }`}
          >
            <User size={15} /> Utilisateur(s) spécifique(s)
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          {mode === "SPECIFIC" && (
            <div>
              <label className="mb-1 block text-sm font-medium text-gray-700">Destinataires</label>

              {selected.length > 0 && (
                <div className="mb-2 flex flex-wrap gap-1.5">
                  {selected.map((u) => (
                    <span
                      key={u._id}
                      className="flex items-center gap-1 rounded-full bg-blue-50 py-1 pl-2.5 pr-1.5 text-xs font-medium text-stb-accent"
                    >
                      {u.fullName}
                      <button type="button" onClick={() => removeSelected(u._id)} className="rounded-full p-0.5 hover:bg-blue-100">
                        <X size={12} />
                      </button>
                    </span>
                  ))}
                </div>
              )}

              <div className="relative">
                <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
                <input
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  placeholder="Rechercher par nom, email ou CIN..."
                  className="w-full rounded-lg border border-gray-200 py-2.5 pl-9 pr-3 text-sm outline-none focus:border-stb-accent"
                />
              </div>

              {search.trim().length > 0 && (
                <div className="mt-1.5 max-h-48 overflow-y-auto rounded-lg border border-gray-100 shadow-sm">
                  {data?.items.length === 0 && (
                    <p className="px-3 py-2.5 text-sm text-gray-400">Aucun utilisateur trouvé</p>
                  )}
                  {data?.items.map((u) => {
                    const isSelected = selected.some((s) => s._id === u._id);
                    return (
                      <button
                        type="button"
                        key={u._id}
                        onClick={() => toggleSelect(u)}
                        className={`flex w-full items-center justify-between px-3 py-2 text-left text-sm transition ${
                          isSelected ? "bg-blue-50" : "hover:bg-gray-50"
                        }`}
                      >
                        <span>
                          <span className="font-medium text-gray-900">{u.fullName}</span>{" "}
                          <span className="text-gray-400">— {u.email}</span>
                        </span>
                        {isSelected && <CheckCircle2 size={14} className="text-stb-accent" />}
                      </button>
                    );
                  })}
                </div>
              )}
            </div>
          )}

          <div>
            <label className="mb-1 block text-sm font-medium text-gray-700">Titre</label>
            <input
              required
              maxLength={150}
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="Ex : Maintenance prévue"
              className="w-full rounded-lg border border-gray-200 px-3 py-2.5 text-sm outline-none focus:border-stb-accent"
            />
          </div>
          <div>
            <label className="mb-1 block text-sm font-medium text-gray-700">Message</label>
            <textarea
              required
              maxLength={1000}
              rows={4}
              value={body}
              onChange={(e) => setBody(e.target.value)}
              placeholder="Décrivez le message à diffuser..."
              className="w-full rounded-lg border border-gray-200 px-3 py-2.5 text-sm outline-none focus:border-stb-accent"
            />
          </div>
          <button
            type="submit"
            disabled={busy}
            className="flex items-center gap-2 rounded-lg bg-gradient-to-r from-stb-primary to-stb-accent px-5 py-2.5 text-sm font-bold text-white shadow-lg shadow-stb-primary/20 disabled:opacity-60"
          >
            <Send size={16} />
            {busy
              ? "Envoi en cours..."
              : mode === "ALL"
                ? "Diffuser à tous les clients"
                : `Envoyer à ${selected.length || ""} utilisateur(s)`}
          </button>
        </form>
      </div>
    </div>
  );
}
