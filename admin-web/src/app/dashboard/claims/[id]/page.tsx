"use client";

import { use, useState } from "react";
import useSWR from "swr";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, User, Calendar, Tag, Flag, Paperclip, UserPlus, ExternalLink, MessageCirclePlus, Trash2 } from "lucide-react";
import { assignClaim, deleteClaim, getClaim, getClaimWorkflow, listAgents, transitionClaim } from "@/lib/api";
import { StatusBadge, PriorityBadge } from "@/components/badges";
import type { ClaimStatus, UserRef } from "@/lib/types";

const TRANSITIONS: Record<ClaimStatus, ClaimStatus[]> = {
  SOUMISE: ["EN_ATTENTE"],
  EN_ATTENTE: ["EN_COURS", "EN_ESCALADE", "REJETEE"],
  EN_COURS: ["RESOLUE", "EN_ESCALADE"],
  EN_ESCALADE: ["EN_COURS", "RESOLUE"],
  RESOLUE: ["CLOTUREE", "EN_COURS"],
  CLOTUREE: [],
  REJETEE: [],
};

const STATUS_LABELS: Record<ClaimStatus, string> = {
  SOUMISE: "Soumise",
  EN_ATTENTE: "En attente",
  EN_COURS: "En cours",
  EN_ESCALADE: "Escaladée",
  RESOLUE: "Résolue",
  CLOTUREE: "Clôturée",
  REJETEE: "Rejetée",
};

function asRef(v: UserRef | string | undefined): UserRef | null {
  if (!v || typeof v === "string") return null;
  return v;
}

export default function ClaimDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params);
  const router = useRouter();
  const { data: claim, mutate } = useSWR(["admin-claim", id], () => getClaim(id));
  const { data: workflow } = useSWR(["admin-claim-workflow", id], () => getClaimWorkflow(id));
  const { data: agents } = useSWR("admin-agents", listAgents);
  const [busy, setBusy] = useState(false);
  const [comment, setComment] = useState("");
  const [error, setError] = useState<string | null>(null);

  async function handleTransition(status: ClaimStatus) {
    setBusy(true);
    setError(null);
    try {
      await transitionClaim(id, status, comment || undefined);
      setComment("");
      await mutate();
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur");
    } finally {
      setBusy(false);
    }
  }

  async function handleAssign(agentId: string) {
    if (!agentId) return;
    setBusy(true);
    setError(null);
    try {
      await assignClaim(id, agentId);
      await mutate();
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur");
    } finally {
      setBusy(false);
    }
  }

  async function handleDelete() {
    if (!claim) return;
    if (!window.confirm(`Supprimer définitivement la réclamation ${claim.reference} ? Cette action est irréversible.`)) return;
    setBusy(true);
    setError(null);
    try {
      await deleteClaim(id);
      router.push("/dashboard/claims");
    } catch (err: unknown) {
      setError((err as { response?: { data?: { message?: string } } })?.response?.data?.message ?? "Erreur");
      setBusy(false);
    }
  }

  if (!claim) {
    return <div className="p-8 text-sm text-gray-400">Chargement...</div>;
  }

  const client = asRef(claim.clientId);
  const agent = asRef(claim.assignedAgentId);
  const nextStatuses = TRANSITIONS[claim.status] ?? [];

  return (
    <div className="page-enter p-8">
      <Link href="/dashboard/claims" className="mb-4 inline-flex items-center gap-1.5 text-sm text-gray-500 hover:text-stb-primary">
        <ArrowLeft size={16} /> Retour aux réclamations
      </Link>

      <div className="mb-6 flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="font-mono text-xs text-gray-400">{claim.reference}</p>
          <h1 className="text-xl font-black text-gray-900">{claim.title}</h1>
          <div className="mt-2 flex items-center gap-2">
            <StatusBadge status={claim.status} />
            <PriorityBadge priority={claim.priority} />
          </div>
        </div>
        <button
          disabled={busy}
          onClick={handleDelete}
          className="flex items-center gap-1.5 rounded-lg bg-red-50 px-3 py-2 text-xs font-semibold text-red-600 transition hover:bg-red-100 disabled:opacity-50"
        >
          <Trash2 size={14} /> Supprimer
        </button>
      </div>

      {error && <div className="mb-4 rounded-lg bg-red-50 px-4 py-2.5 text-sm text-red-700">{error}</div>}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        <div className="space-y-6 lg:col-span-2">
          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-3 text-sm font-bold text-gray-900">Description</h2>
            <p className="whitespace-pre-wrap text-sm text-gray-600">{claim.description}</p>
          </section>

          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-4 text-sm font-bold text-gray-900">Changer le statut</h2>
            {nextStatuses.length === 0 ? (
              <p className="text-sm text-gray-400">Aucune transition possible depuis cet état (statut final).</p>
            ) : (
              <>
                <input
                  value={comment}
                  onChange={(e) => setComment(e.target.value)}
                  placeholder="Commentaire (optionnel)"
                  className="mb-3 w-full rounded-lg border border-gray-200 px-3 py-2 text-sm outline-none focus:border-stb-accent"
                />
                <div className="flex flex-wrap gap-2">
                  {nextStatuses.map((s) => (
                    <button
                      key={s}
                      disabled={busy}
                      onClick={() => handleTransition(s)}
                      className="rounded-lg bg-stb-primary px-4 py-2 text-sm font-semibold text-white transition hover:bg-stb-accent disabled:opacity-50"
                    >
                      → {STATUS_LABELS[s]}
                    </button>
                  ))}
                </div>
              </>
            )}
          </section>

          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-4 text-sm font-bold text-gray-900">Historique du workflow</h2>
            {!workflow || workflow.length === 0 ? (
              <p className="text-sm text-gray-400">Aucun événement</p>
            ) : (
              <ol className="space-y-3">
                {workflow.map((event) => (
                  <li key={event._id} className="flex items-start gap-3 text-sm">
                    <div className="mt-1.5 h-2 w-2 shrink-0 rounded-full bg-stb-accent" />
                    <div>
                      <p className="font-medium text-gray-800">
                        {event.fromStatus ? `${STATUS_LABELS[event.fromStatus]} → ` : ""}
                        {STATUS_LABELS[event.toStatus]}
                      </p>
                      {event.comment && <p className="text-gray-500">{event.comment}</p>}
                      <p className="text-xs text-gray-400">{new Date(event.timestamp).toLocaleString("fr-FR")}</p>
                    </div>
                  </li>
                ))}
              </ol>
            )}
          </section>

          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-4 flex items-center gap-2 text-sm font-bold text-gray-900">
              <Paperclip size={16} /> Pièces jointes
            </h2>
            {claim.attachments.length === 0 ? (
              <p className="text-sm text-gray-400">Aucune pièce jointe</p>
            ) : (
              <ul className="space-y-2">
                {claim.attachments.map((a, i) => (
                  <li key={i} className="flex items-center justify-between rounded-lg border border-gray-100 px-3 py-2 text-sm">
                    <span className="truncate text-gray-700">{a.filename}</span>
                    <a
                      href={`${(process.env.NEXT_PUBLIC_API_URL ?? "").replace(/\/api\/?$/, "")}${a.url}`}
                      target="_blank"
                      rel="noreferrer"
                      className="flex items-center gap-1 text-stb-accent hover:underline"
                    >
                      <ExternalLink size={14} /> Ouvrir
                    </a>
                  </li>
                ))}
              </ul>
            )}
          </section>
        </div>

        <div className="space-y-6">
          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-4 text-sm font-bold text-gray-900">Détails</h2>
            <dl className="space-y-3 text-sm">
              <div className="flex items-center gap-2">
                <Tag size={14} className="text-gray-400" />
                <dt className="text-gray-500">Catégorie</dt>
                <dd className="ml-auto font-medium text-gray-800">{claim.category}</dd>
              </div>
              <div className="flex items-center gap-2">
                <Flag size={14} className="text-gray-400" />
                <dt className="text-gray-500">Priorité</dt>
                <dd className="ml-auto font-medium text-gray-800">{claim.priority}</dd>
              </div>
              <div className="flex items-center gap-2">
                <Calendar size={14} className="text-gray-400" />
                <dt className="text-gray-500">Créée le</dt>
                <dd className="ml-auto font-medium text-gray-800">{new Date(claim.createdAt).toLocaleDateString("fr-FR")}</dd>
              </div>
              <div className="flex items-center gap-2">
                <Calendar size={14} className="text-gray-400" />
                <dt className="text-gray-500">Échéance SLA</dt>
                <dd className="ml-auto font-medium text-gray-800">{new Date(claim.slaDeadline).toLocaleDateString("fr-FR")}</dd>
              </div>
              {claim.rating && (
                <div className="flex items-center gap-2">
                  <dt className="text-gray-500">Évaluation</dt>
                  <dd className="ml-auto font-medium text-gray-800">{"★".repeat(claim.rating)}</dd>
                </div>
              )}
            </dl>
          </section>

          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-3 flex items-center gap-2 text-sm font-bold text-gray-900">
              <User size={16} /> Client
            </h2>
            {client ? (
              <div className="text-sm">
                <p className="font-medium text-gray-800">{client.fullName}</p>
                <p className="text-gray-500">{client.email}</p>
                {client.cin && <p className="text-gray-400">CIN : {client.cin}</p>}
                <Link
                  href={`/dashboard/messages?clientId=${client._id}&claimId=${claim._id}&claimReference=${encodeURIComponent(claim.reference)}`}
                  className="mt-3 flex w-fit items-center gap-1.5 rounded-lg bg-blue-50 px-3 py-1.5 text-xs font-semibold text-stb-accent transition hover:bg-blue-100"
                >
                  <MessageCirclePlus size={14} /> Contacter le client
                </Link>
              </div>
            ) : (
              <p className="text-sm text-gray-400">Client introuvable</p>
            )}
          </section>

          <section className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5">
            <h2 className="mb-3 flex items-center gap-2 text-sm font-bold text-gray-900">
              <UserPlus size={16} /> Agent assigné
            </h2>
            {agent && (
              <p className="mb-3 text-sm">
                <span className="font-medium text-gray-800">{agent.fullName}</span>
                <span className="block text-gray-500">{agent.email}</span>
              </p>
            )}
            <select
              disabled={busy}
              defaultValue=""
              onChange={(e) => handleAssign(e.target.value)}
              className="w-full rounded-lg border border-gray-200 px-3 py-2 text-sm outline-none focus:border-stb-accent"
            >
              <option value="" disabled>
                {agent ? "Réassigner à..." : "Assigner à..."}
              </option>
              {agents?.map((a) => (
                <option key={a._id} value={a._id}>
                  {a.fullName} ({a.role})
                </option>
              ))}
            </select>
          </section>
        </div>
      </div>
    </div>
  );
}
