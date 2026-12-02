"use client";

import useSWR from "swr";
import {
  Receipt,
  Users,
  UserCheck,
  UserPlus,
  Gauge,
  Star,
} from "lucide-react";
import {
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
  Legend,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  LineChart,
  Line,
} from "recharts";
import { getDashboardStats } from "@/lib/api";
import { StatCard } from "@/components/stat-card";

const STATUS_LABELS: Record<string, string> = {
  SOUMISE: "Soumise",
  EN_ATTENTE: "En attente",
  EN_COURS: "En cours",
  EN_ESCALADE: "Escaladée",
  RESOLUE: "Résolue",
  CLOTUREE: "Clôturée",
  REJETEE: "Rejetée",
};

// Validated categorical palette (dataviz skill) — fixed hue order, never cycled.
const PIE_COLORS = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#e87ba4", "#008300", "#4a3aa7"];

export default function DashboardHomePage() {
  const { data: stats, isLoading, error } = useSWR("dashboard-stats", getDashboardStats, {
    refreshInterval: 30000,
  });

  return (
    <div className="page-enter p-8">
      <div className="mb-8">
        <h1 className="text-[26px] font-black tracking-tight text-gray-900">Tableau de bord</h1>
        <p className="mt-1 text-sm text-gray-500">Vue d&apos;ensemble de l&apos;activité STB ReclamApp</p>
      </div>

      {error && (
        <div className="mb-6 rounded-lg bg-red-50 px-4 py-3 text-sm text-red-700">
          Erreur de chargement des statistiques.
        </div>
      )}

      {isLoading || !stats ? (
        <div className="grid grid-cols-4 gap-4">
          {Array.from({ length: 8 }).map((_, i) => (
            <div key={i} className="h-28 animate-pulse rounded-2xl bg-white/60" />
          ))}
        </div>
      ) : (
        <>
          <div className="grid grid-cols-2 gap-4 md:grid-cols-4">
            <StatCard label="Réclamations totales" value={stats.totalClaims} icon={Receipt} tone="primary" />
            <StatCard label="Clients" value={stats.totalClients} icon={Users} tone="primary" />
            <StatCard label="Agents & admins" value={stats.totalAgents} icon={UserCheck} tone="success" />
            <StatCard label="Nouveaux (7j)" value={stats.newUsersThisWeek} icon={UserPlus} tone="success" />
            <StatCard
              label="Conformité SLA"
              value={stats.slaCompliance !== null ? `${stats.slaCompliance}%` : "—"}
              icon={Gauge}
              tone={stats.slaCompliance !== null && stats.slaCompliance < 80 ? "error" : "success"}
            />
            <StatCard
              label="Note moyenne"
              value={stats.averageRating !== null ? stats.averageRating.toFixed(1) : "—"}
              icon={Star}
              tone="warning"
            />
            <StatCard label="En attente" value={stats.byStatus.SOUMISE ?? stats.byStatus.EN_ATTENTE ?? 0} icon={Receipt} tone="warning" />
            <StatCard label="En cours" value={stats.byStatus.EN_COURS ?? 0} icon={Receipt} tone="primary" />
          </div>

          <div className="mt-8 grid grid-cols-1 gap-6 lg:grid-cols-2">
            <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5 transition-shadow hover:shadow-md">
              <h2 className="mb-4 text-sm font-bold text-gray-900">Réclamations par statut</h2>
              {Object.keys(stats.byStatus).length === 0 ? (
                <EmptyChart />
              ) : (
                <ResponsiveContainer width="100%" height={260}>
                  <PieChart>
                    <Pie
                      data={Object.entries(stats.byStatus).map(([status, count]) => ({
                        name: STATUS_LABELS[status] ?? status,
                        value: count,
                      }))}
                      dataKey="value"
                      nameKey="name"
                      innerRadius={55}
                      outerRadius={90}
                      paddingAngle={2}
                    >
                      {Object.keys(stats.byStatus).map((_, i) => (
                        <Cell key={i} fill={PIE_COLORS[i % PIE_COLORS.length]} />
                      ))}
                    </Pie>
                    <Legend
                      layout="vertical"
                      align="right"
                      verticalAlign="middle"
                      iconType="circle"
                      wrapperStyle={{ fontSize: 12, color: "#52514e" }}
                    />
                    <Tooltip />
                  </PieChart>
                </ResponsiveContainer>
              )}
            </div>

            <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5 transition-shadow hover:shadow-md">
              <h2 className="mb-4 text-sm font-bold text-gray-900">Réclamations par catégorie</h2>
              {Object.keys(stats.byCategory).length === 0 ? (
                <EmptyChart />
              ) : (
                <ResponsiveContainer width="100%" height={260}>
                  <BarChart data={Object.entries(stats.byCategory).map(([category, count]) => ({ category, count }))}>
                    <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#EEF2F7" />
                    <XAxis dataKey="category" tick={{ fontSize: 12 }} />
                    <YAxis allowDecimals={false} tick={{ fontSize: 12 }} />
                    <Tooltip />
                    <Bar dataKey="count" fill="#0066CC" radius={[6, 6, 0, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              )}
            </div>

            <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5 transition-shadow hover:shadow-md">
              <h2 className="mb-4 text-sm font-bold text-gray-900">Volume — 14 derniers jours</h2>
              {stats.volumeLast14Days.length === 0 ? (
                <EmptyChart />
              ) : (
                <ResponsiveContainer width="100%" height={260}>
                  <LineChart data={stats.volumeLast14Days}>
                    <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#EEF2F7" />
                    <XAxis dataKey="date" tick={{ fontSize: 11 }} tickFormatter={(v) => v.slice(5)} />
                    <YAxis allowDecimals={false} tick={{ fontSize: 12 }} />
                    <Tooltip />
                    <Line type="monotone" dataKey="count" stroke="#003B7A" strokeWidth={2.5} dot={{ r: 3 }} />
                  </LineChart>
                </ResponsiveContainer>
              )}
            </div>

            <div className="rounded-2xl bg-white p-6 shadow-sm ring-1 ring-black/5 transition-shadow hover:shadow-md">
              <h2 className="mb-4 text-sm font-bold text-gray-900">Charge de travail des agents</h2>
              {stats.agentWorkload.length === 0 ? (
                <EmptyChart message="Aucune réclamation assignée pour le moment" />
              ) : (
                <ResponsiveContainer width="100%" height={260}>
                  <BarChart data={stats.agentWorkload} layout="vertical">
                    <CartesianGrid strokeDasharray="3 3" horizontal={false} stroke="#EEF2F7" />
                    <XAxis type="number" allowDecimals={false} tick={{ fontSize: 12 }} />
                    <YAxis type="category" dataKey="fullName" tick={{ fontSize: 12 }} width={110} />
                    <Tooltip />
                    <Bar dataKey="count" fill="#28A745" radius={[0, 6, 6, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              )}
            </div>
          </div>
        </>
      )}
    </div>
  );
}

function EmptyChart({ message = "Pas encore de données" }: { message?: string }) {
  return <div className="flex h-[260px] items-center justify-center text-sm text-gray-400">{message}</div>;
}
