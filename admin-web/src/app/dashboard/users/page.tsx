"use client";

import { useState } from "react";
import useSWR from "swr";
import { useRouter } from "next/navigation";
import { Search, ChevronLeft, ChevronRight, Users as UsersIcon, Pencil, Trash2 } from "lucide-react";
import { deleteUser, listUsers } from "@/lib/api";
import { RoleBadge, ActiveBadge } from "@/components/badges";
import { getCurrentUser } from "@/lib/auth";

const ROLES = ["CLIENT", "AGENT", "ADMIN"];

export default function UsersListPage() {
  const router = useRouter();
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");
  const [role, setRole] = useState("");

  const { data, isLoading, mutate } = useSWR(
    ["admin-users", page, search, role],
    () => listUsers({ page, limit: 20, search: search || undefined, role: role || undefined }),
    { keepPreviousData: true },
  );

  const meId = getCurrentUser()?.id;

  function resetAndSet<T>(setter: (v: T) => void) {
    return (v: T) => {
      setPage(1);
      setter(v);
    };
  }

  async function handleDelete(e: React.MouseEvent, id: string, fullName: string, role: string) {
    e.stopPropagation();
    const warning =
      role === "CLIENT"
        ? `Supprimer définitivement ${fullName} ? Toutes ses réclamations, conversations, notifications et sessions de chatbot seront aussi supprimées. Cette action est irréversible.`
        : `Supprimer définitivement ${fullName} ? Ses réclamations et conversations assignées seront désassignées (non supprimées). Cette action est irréversible.`;
    if (!window.confirm(warning)) return;
    await deleteUser(id);
    await mutate();
  }

  return (
    <div className="page-enter p-8">
      <div className="mb-6">
        <h1 className="text-[26px] font-black tracking-tight text-gray-900">Utilisateurs</h1>
        <p className="mt-1 text-sm text-gray-500">{data?.meta.total ?? "…"} utilisateur(s) au total</p>
      </div>

      <div className="mb-4 flex flex-wrap gap-3">
        <div className="relative flex-1 min-w-[220px]">
          <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
          <input
            value={search}
            onChange={(e) => resetAndSet(setSearch)(e.target.value)}
            placeholder="Rechercher par nom, email ou CIN..."
            className="w-full rounded-xl border border-gray-200 bg-white py-2.5 pl-9 pr-3 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
          />
        </div>
        <select
          value={role}
          onChange={(e) => resetAndSet(setRole)(e.target.value)}
          className="rounded-xl border border-gray-200 bg-white px-3 py-2.5 text-sm outline-none focus:border-stb-accent focus:ring-2 focus:ring-stb-accent/15"
        >
          <option value="">Tous les rôles</option>
          {ROLES.map((r) => (
            <option key={r} value={r}>
              {r}
            </option>
          ))}
        </select>
      </div>

      <div className="overflow-hidden rounded-2xl bg-white shadow-sm ring-1 ring-black/5 transition-shadow hover:shadow-md">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-gray-100 bg-gray-50/80 text-xs font-semibold uppercase tracking-wide text-gray-500 backdrop-blur">
            <tr>
              <th className="px-4 py-3">Nom</th>
              <th className="px-4 py-3">Email</th>
              <th className="px-4 py-3">Rôle</th>
              <th className="px-4 py-3">Statut</th>
              <th className="px-4 py-3">Inscrit le</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {isLoading && (
              <tr>
                <td colSpan={6} className="px-4 py-10 text-center text-gray-400">
                  Chargement...
                </td>
              </tr>
            )}
            {!isLoading && data?.items.length === 0 && (
              <tr>
                <td colSpan={6} className="px-4 py-16 text-center text-gray-400">
                  <UsersIcon className="mx-auto mb-2 text-gray-300" size={32} />
                  Aucun utilisateur ne correspond à ces critères
                </td>
              </tr>
            )}
            {data?.items.map((u) => (
              <tr
                key={u._id}
                onClick={() => router.push(`/dashboard/users/${u._id}`)}
                className="cursor-pointer border-b border-gray-50 transition-colors last:border-0 hover:bg-blue-50/40"
              >
                <td className="px-4 py-3 font-medium text-gray-900">{u.fullName}</td>
                <td className="px-4 py-3 text-gray-600">{u.email}</td>
                <td className="px-4 py-3">
                  <RoleBadge role={u.role} />
                </td>
                <td className="px-4 py-3">
                  <ActiveBadge isActive={u.isActive} />
                </td>
                <td className="px-4 py-3 text-gray-500">{new Date(u.createdAt).toLocaleDateString("fr-FR")}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center justify-end gap-1">
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        router.push(`/dashboard/users/${u._id}`);
                      }}
                      title="Modifier"
                      className="rounded-lg p-1.5 text-gray-400 transition hover:bg-blue-50 hover:text-stb-accent"
                    >
                      <Pencil size={14} />
                    </button>
                    <button
                      disabled={u._id === meId}
                      onClick={(e) => handleDelete(e, u._id, u.fullName, u.role)}
                      title={u._id === meId ? "Vous ne pouvez pas supprimer votre propre compte" : "Supprimer"}
                      className="rounded-lg p-1.5 text-gray-400 transition hover:bg-red-50 hover:text-red-600 disabled:cursor-not-allowed disabled:opacity-30 disabled:hover:bg-transparent disabled:hover:text-gray-400"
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
