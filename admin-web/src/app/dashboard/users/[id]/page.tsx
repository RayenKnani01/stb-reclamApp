"use client";

import { use, useState } from "react";
import useSWR from "swr";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, Mail, Phone, IdCard, CreditCard, Receipt, CheckCircle2, Trash2 } from "lucide-react";
import { deleteUser, getUser, updateUserRole, updateUserStatus } from "@/lib/api";
import { RoleBadge, ActiveBadge } from "@/components/badges";
import { getCurrentUser } from "@/lib/auth";

const ROLES = ["CLIENT", "AGENT", "ADMIN"];

export default function UserDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params);
  const router = useRouter();
  const { data: user, mutate } = useSWR(["admin-user", id], () => getUser(id));
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const me = getCurrentUser();
  const isSelf = me?.id === id;

  async function handleRoleChange(role: string) {
    setBusy(true);
    setError(null);
    try {
      await updateUserRole(id, role);
      await mutate();
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur");
    } finally {
      setBusy(false);
    }
  }

  async function handleStatusToggle() {
    if (!user) return;
    setBusy(true);
    setError(null);
    try {
      await updateUserStatus(id, !user.isActive);
      await mutate();
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur");
    } finally {
      setBusy(false);
    }
  }

  async function handleDelete() {
    if (!user) return;
    const warning =
      user.role === "CLIENT"
        ? `Supprimer définitivement ${user.fullName} ? Toutes ses réclamations, conversations, notifications et sessions de chatbot seront aussi supprimées. Cette action est irréversible.`
        : `Supprimer définitivement ${user.fullName} ? Ses réclamations et conversations assignées seront désassignées (non supprimées). Cette action est irréversible.`;
    if (!window.confirm(warning)) return;
    setBusy(true);
    setError(null);
    try {
      await deleteUser(id);
      router.push("/dashboard/users");
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur");
      setBusy(false);
    }
  }

  if (!user) {
    return <div className="p-8 text-sm text-gray-400">Chargement...</div>;
  }

  return (
    <div className="page-enter p-8">
      <Link href="/dashboard/users" className="mb-4 inline-flex items-center gap-1.5 text-sm text-gray-500 hover:text-stb-primary">
        <ArrowLeft size={16} /> Retour aux utilisateurs
      </Link>

      <div className="mb-6 flex items-center gap-4">
        <div className="flex h-14 w-14 items-center justify-center rounded-full bg-stb-primary text-lg font-black text-white">
          {user.fullName.slice(0, 2).toUpperCase()}
        </div>
        <div>
          <h1 className="text-xl font-black text-gray-900">{user.fullName}</h1>
          <div className="mt-1 flex items-center gap-2">
            <RoleBadge role={user.role} />
            <ActiveBadge isActive={user.isActive} />
          </div>
        </div>
      </div>

      {error && <div className="mb-4 rounded-lg bg-red-50 px-4 py-2.5 text-sm text-red-700">{error}</div>}
      {isSelf && (
        <div className="mb-4 rounded-lg bg-amber-50 px-4 py-2.5 text-sm text-amber-700">
          Vous ne pouvez pas modifier votre propre rôle ou statut.
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5 lg:col-span-2">
          <h2 className="mb-4 text-sm font-bold text-gray-900">Informations</h2>
          <dl className="grid grid-cols-1 gap-3 text-sm sm:grid-cols-2">
            <div className="flex items-center gap-2">
              <Mail size={14} className="text-gray-400" />
              <dd className="text-gray-700">{user.email}</dd>
            </div>
            <div className="flex items-center gap-2">
              <Phone size={14} className="text-gray-400" />
              <dd className="text-gray-700">{user.phone}</dd>
            </div>
            <div className="flex items-center gap-2">
              <IdCard size={14} className="text-gray-400" />
              <dd className="text-gray-700">CIN : {user.cin}</dd>
            </div>
            <div className="flex items-center gap-2">
              <CreditCard size={14} className="text-gray-400" />
              <dd className="text-gray-700">Compte : {user.numCompte}</dd>
            </div>
            <div className="flex items-center gap-2">
              <CheckCircle2 size={14} className={user.isEmailVerified ? "text-stb-success" : "text-gray-300"} />
              <dd className="text-gray-700">{user.isEmailVerified ? "Email vérifié" : "Email non vérifié"}</dd>
            </div>
          </dl>

          {user.role === "CLIENT" && (
            <div className="mt-6 grid grid-cols-2 gap-4 border-t border-gray-100 pt-6">
              <div className="rounded-xl bg-blue-50 p-4 text-center">
                <Receipt className="mx-auto mb-1 text-stb-accent" size={20} />
                <p className="text-xl font-black text-gray-900">{user.claimsCount ?? 0}</p>
                <p className="text-xs text-gray-500">Réclamations</p>
              </div>
              <div className="rounded-xl bg-green-50 p-4 text-center">
                <CheckCircle2 className="mx-auto mb-1 text-stb-success" size={20} />
                <p className="text-xl font-black text-gray-900">{user.resolvedCount ?? 0}</p>
                <p className="text-xs text-gray-500">Résolues</p>
              </div>
            </div>
          )}
        </section>

        <section className="space-y-4">
          <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-3 text-sm font-bold text-gray-900">Rôle</h2>
            <select
              disabled={busy || isSelf}
              value={user.role}
              onChange={(e) => handleRoleChange(e.target.value)}
              className="w-full rounded-lg border border-gray-200 px-3 py-2 text-sm outline-none focus:border-stb-accent disabled:bg-gray-50"
            >
              {ROLES.map((r) => (
                <option key={r} value={r}>
                  {r}
                </option>
              ))}
            </select>
          </div>

          <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-3 text-sm font-bold text-gray-900">Statut du compte</h2>
            <button
              disabled={busy || isSelf}
              onClick={handleStatusToggle}
              className={`w-full rounded-lg px-4 py-2 text-sm font-semibold transition disabled:opacity-50 ${
                user.isActive
                  ? "bg-red-50 text-red-700 hover:bg-red-100"
                  : "bg-green-50 text-green-700 hover:bg-green-100"
              }`}
            >
              {user.isActive ? "Désactiver le compte" : "Activer le compte"}
            </button>
          </div>

          <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-3 text-sm font-bold text-gray-900">Zone de danger</h2>
            <button
              disabled={busy || isSelf}
              onClick={handleDelete}
              className="flex w-full items-center justify-center gap-1.5 rounded-lg bg-red-50 px-4 py-2 text-sm font-semibold text-red-600 transition hover:bg-red-100 disabled:opacity-50"
            >
              <Trash2 size={14} /> Supprimer l&apos;utilisateur
            </button>
          </div>
        </section>
      </div>
    </div>
  );
}
