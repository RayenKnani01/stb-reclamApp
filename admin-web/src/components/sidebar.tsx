"use client";

import { useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  LayoutDashboard,
  Receipt,
  Users,
  Bell,
  MessageCircle,
  MessageSquare,
  LogOut,
} from "lucide-react";
import { clearSession, getCurrentUser } from "@/lib/auth";
import { disconnectSocket } from "@/lib/socket";

const NAV_ITEMS = [
  { href: "/dashboard", label: "Tableau de bord", icon: LayoutDashboard, exact: true },
  { href: "/dashboard/claims", label: "Réclamations", icon: Receipt },
  { href: "/dashboard/users", label: "Utilisateurs", icon: Users },
  { href: "/dashboard/messages", label: "Messagerie", icon: MessageCircle },
  { href: "/dashboard/notifications", label: "Notifications", icon: Bell },
  { href: "/dashboard/chatbot", label: "Conversations IA", icon: MessageSquare },
];

export function Sidebar() {
  const pathname = usePathname();
  const router = useRouter();
  const user = getCurrentUser();
  const [logoFailed, setLogoFailed] = useState(false);

  function handleLogout() {
    disconnectSocket();
    clearSession();
    router.push("/login");
  }

  return (
    <aside className="flex h-screen w-64 flex-col bg-stb-primary text-white">
      <div className="flex items-center gap-3 px-6 py-7">
        <div className="flex h-11 w-11 shrink-0 items-center justify-center overflow-hidden rounded-2xl bg-white/15 text-sm font-black tracking-wider shadow-inner">
          {logoFailed ? "STB" : (
            <img
              src="/logo.png"
              alt="STB"
              className="h-full w-full object-cover"
              onError={() => setLogoFailed(true)}
            />
          )}
        </div>
        <div>
          <p className="text-sm font-bold leading-tight">ReclamApp</p>
          <p className="text-xs text-white/55">Back-office</p>
        </div>
      </div>

      <nav className="flex-1 space-y-1 px-3 pt-2">
        {NAV_ITEMS.map((item) => {
          const active = item.exact ? pathname === item.href : pathname.startsWith(item.href);
          const Icon = item.icon;
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`group relative flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-all ${
                active
                  ? "bg-white text-stb-primary shadow-md shadow-black/10"
                  : "text-white/75 hover:bg-white/10 hover:text-white"
              }`}
            >
              {active && (
                <span className="absolute -left-3 top-1/2 h-5 w-1 -translate-y-1/2 rounded-r-full bg-stb-accent" />
              )}
              <Icon size={18} className={active ? "" : "opacity-80 group-hover:opacity-100"} />
              {item.label}
            </Link>
          );
        })}
      </nav>

      <div className="border-t border-white/10 px-3 py-4">
        <div className="mb-2 flex items-center gap-3 rounded-xl px-3 py-2.5 transition hover:bg-white/5">
          <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-white/90 text-sm font-bold text-stb-primary">
            {user?.fullName?.slice(0, 2).toUpperCase() ?? "??"}
          </div>
          <div className="min-w-0">
            <p className="truncate text-sm font-semibold">{user?.fullName}</p>
            <p className="truncate text-xs text-white/55">{user?.role}</p>
          </div>
        </div>
        <button
          onClick={handleLogout}
          className="flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-white/75 transition hover:bg-white/10 hover:text-white"
        >
          <LogOut size={18} />
          Déconnexion
        </button>
      </div>
    </aside>
  );
}
