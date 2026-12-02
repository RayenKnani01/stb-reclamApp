"use client";

import { useState } from "react";
import useSWR from "swr";
import { useRouter } from "next/navigation";
import { Search, ChevronLeft, ChevronRight, Receipt, Pencil, Trash2 } from "lucide-react";
import { deleteClaim, listClaims } from "@/lib/api";
import { StatusBadge, PriorityBadge } from "@/components/badges";
import type { UserRef } from "@/lib/types";

const STATUSES = ["SOUMISE", "EN_ATTENTE", "EN_COURS", "EN_ESCALADE", "RESOLUE", "CLOTUREE", "REJETEE"];
const CATEGORIES = ["VIREMENT", "CARTE", "CREDIT", "COMPTE", "FRAUDE", "AUTRE"];
const PRIORITIES = ["LOW", "MEDIUM", "HIGH"];

function clientName(ref: UserRef | string): string {
  return typeof ref === "string" ? ref : ref.fullName;
}

export default function ClaimsListPage() {
  const router = useRouter();
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("");
  const [category, setCategory] = useState("");
  const [priority, setPriority] = useState("");

  const { data, isLoading, mutate } = useSWR(
    ["admin-claims", page, search, status, category, priority],
    () =>
      listClaims({
        page,
        limit: 20,
        search: search || undefined,
        status: status || undefined,
        category: category || undefined,
        priority: priority || undefined,
      }),
    { keepPreviousData: true },
  );

  function resetAndSet<T>(setter: (v: T) => void) {
    return (v: T) => {
      setPage(1);
      setter(v);
    };
  }

  async function handleDelete(e: React.MouseEvent, id: string, reference: string) {
    e.stopPropagation();
    if (!window.confirm(`Supprimer définitivement la réclamation ${reference} ? Cette action est irréversible.`)) return;
    await deleteClaim(id);
    await mutate();
  }

  return (
    <div className="page-enter p-8">
      <div className="mb-6 flex items-center justify-between">
        <div>
          <h1 className="text-[26px] font-black tracking-tight text-gray-900">Réclamations</h1>
          <p className="mt-1 text-sm text-gray-500">{data?.meta.total ?? "…"} réclamation(s) au total</p>
        </div>
      </div>

      <div className="mb-4 flex flex-wrap gap-3">
        <div className="relative flex-1 min-w-[220px]">
          <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
          <input
            value={search}
            onChange={(e) => resetAndSet(setSearch)(e.target.value)}
            placeholder="Rechercher par titre ou référence..."
            className="w-full rounded-xl border border-gray-200 bg-white py-2.5 pl-9 pr-3 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
          />
        </div>
        <select
          value={status}
          onChange={(e) => resetAndSet(setStatus)(e.target.value)}
          className="rounded-xl border border-gray-200 bg-white px-3 py-2.5 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
        >
          <option value="">Tous les statuts</option>
          {STATUSES.map((s) => (
            <option key={s} value={s}>
              {s}
            </option>
          ))}
        </select>
        <select
          value={category}
          onChange={(e) => resetAndSet(setCategory)(e.target.value)}
          className="rounded-xl border border-gray-200 bg-white px-3 py-2.5 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
        >
          <option value="">Toutes catégories</option>
          {CATEGORIES.map((c) => (
            <option key={c} value={c}>
              {c}
            </option>
          ))}
        </select>
        <select
          value={priority}
          onChange={(e) => resetAndSet(setPriority)(e.target.value)}
          className="rounded-xl border border-gray-200 bg-white px-3 py-2.5 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
        >
          <option value="">Toutes priorités</option>
          {PRIORITIES.map((p) => (
            <option key={p} value={p}>
              {p}
            </option>
          ))}
        </select>
      </div>

      <div className="overflow-hidden rounded-2xl bg-white shadow-sm ring-1 ring-black/5 transition-shadow hover:shadow-md">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-gray-100 bg-gray-50/80 text-xs font-semibold uppercase tracking-wide text-gray-500 backdrop-blur">
            <tr>
              <th className="px-4 py-3">Référence</th>
              <th className="px-4 py-3">Titre</th>
              <th className="px-4 py-3">Client</th>
              <th className="px-4 py-3">Catégorie</th>
              <th className="px-4 py-3">Priorité</th>
              <th className="px-4 py-3">Statut</th>
              <th className="px-4 py-3">Créée le</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {isLoading && (
              <tr>
                <td colSpan={8} className="px-4 py-10 text-center text-gray-400">
                  Chargement...
                </td>
              </tr>
            )}
            {!isLoading && data?.items.length === 0 && (
              <tr>
                <td colSpan={8} className="px-4 py-16 text-center text-gray-400">
                  <Receipt className="mx-auto mb-2 text-gray-300" size={32} />
                  Aucune réclamation ne correspond à ces critères
                </td>
              </tr>
            )}
            {data?.items.map((claim) => (
              <tr
                key={claim._id}
                onClick={() => router.push(`/dashboard/claims/${claim._id}`)}
                className="cursor-pointer border-b border-gray-50 transition-colors last:border-0 hover:bg-blue-50/40"
              >
                <td className="px-4 py-3 font-mono text-xs text-gray-500">{claim.reference}</td>
                <td className="max-w-[240px] truncate px-4 py-3 font-medium text-gray-900">{claim.title}</td>
                <td className="px-4 py-3 text-gray-600">{clientName(claim.clientId)}</td>
                <td className="px-4 py-3 text-gray-600">{claim.category}</td>
                <td className="px-4 py-3">
                  <PriorityBadge priority={claim.priority} />
                </td>
                <td className="px-4 py-3">
                  <StatusBadge status={claim.status} />
                </td>
                <td className="px-4 py-3 text-gray-500">{new Date(claim.createdAt).toLocaleDateString("fr-FR")}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center justify-end gap-1">
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        router.push(`/dashboard/claims/${claim._id}`);
                      }}
                      title="Modifier"
                      className="rounded-lg p-1.5 text-gray-400 transition hover:bg-blue-50 hover:text-stb-accent"
                    >
                      <Pencil size={14} />
                    </button>
                    <button
                      onClick={(e) => handleDelete(e, claim._id, claim.reference)}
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
              className="flex items-center gap-1 rounded-xl border border-gray-200 bg-white px-3 py-1.5 hover:bg-gray-50 disabled:opacity-40 disabled:hover:bg-white"
            >
              <ChevronLeft size={14} /> Précédent
            </button>
            <button
              disabled={page >= data.meta.totalPages}
              onClick={() => setPage((p) => p + 1)}
              className="flex items-center gap-1 rounded-xl border border-gray-200 bg-white px-3 py-1.5 hover:bg-gray-50 disabled:opacity-40 disabled:hover:bg-white"
            >
              Suivant <ChevronRight size={14} />
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
