import type { ClaimStatus, UserRole } from "@/lib/types";

const STATUS_CONFIG: Record<ClaimStatus, { label: string; className: string }> = {
  SOUMISE: { label: "Soumise", className: "bg-orange-100 text-orange-700" },
  EN_ATTENTE: { label: "En attente", className: "bg-orange-100 text-orange-700" },
  EN_COURS: { label: "En cours", className: "bg-blue-100 text-blue-700" },
  EN_ESCALADE: { label: "Escaladée", className: "bg-red-100 text-red-700" },
  RESOLUE: { label: "Résolue", className: "bg-green-100 text-green-700" },
  CLOTUREE: { label: "Clôturée", className: "bg-gray-200 text-gray-700" },
  REJETEE: { label: "Rejetée", className: "bg-red-100 text-red-700" },
};

export function StatusBadge({ status }: { status: ClaimStatus }) {
  const cfg = STATUS_CONFIG[status] ?? { label: status, className: "bg-gray-100 text-gray-700" };
  return (
    <span className={`inline-flex items-center rounded-full px-2.5 py-1 text-xs font-semibold ${cfg.className}`}>
      {cfg.label}
    </span>
  );
}

const PRIORITY_CONFIG: Record<string, { label: string; className: string }> = {
  LOW: { label: "Basse", className: "bg-green-50 text-green-700 border-green-200" },
  MEDIUM: { label: "Normale", className: "bg-blue-50 text-blue-700 border-blue-200" },
  HIGH: { label: "Haute", className: "bg-red-50 text-red-700 border-red-200" },
};

export function PriorityBadge({ priority }: { priority: string }) {
  const cfg = PRIORITY_CONFIG[priority] ?? { label: priority, className: "bg-gray-50 text-gray-700 border-gray-200" };
  return (
    <span className={`inline-flex items-center rounded-md border px-2 py-0.5 text-xs font-semibold ${cfg.className}`}>
      {cfg.label}
    </span>
  );
}

const ROLE_CONFIG: Record<UserRole, { label: string; className: string }> = {
  CLIENT: { label: "Client", className: "bg-gray-100 text-gray-700" },
  AGENT: { label: "Agent", className: "bg-blue-100 text-blue-700" },
  ADMIN: { label: "Admin", className: "bg-purple-100 text-purple-700" },
};

export function RoleBadge({ role }: { role: UserRole | string }) {
  const cfg = ROLE_CONFIG[role as UserRole] ?? { label: role, className: "bg-gray-100 text-gray-700" };
  return (
    <span className={`inline-flex items-center rounded-full px-2.5 py-1 text-xs font-semibold ${cfg.className}`}>
      {cfg.label}
    </span>
  );
}

export function ActiveBadge({ isActive }: { isActive: boolean }) {
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${
        isActive ? "bg-green-100 text-green-700" : "bg-red-100 text-red-700"
      }`}
    >
      <span className={`h-1.5 w-1.5 rounded-full ${isActive ? "bg-green-500" : "bg-red-500"}`} />
      {isActive ? "Actif" : "Désactivé"}
    </span>
  );
}
