"use client";

import { Button } from "@/components/ui/button";
import useGetMe from "@/hooks/use-get-me";
import { apiFetch } from "@/lib/api";
import { useRouter } from "next/navigation";
import { useEffect } from "react";
import IncidentGuard from "./incident-guard";
import LeaveIncident from "./leave-incident";

interface AppShellProps {
  children: React.ReactNode;
}

const AppShell = ({ children }: AppShellProps) => {
  const router = useRouter();
  const { data, isPending, isError } = useGetMe();

  useEffect(() => {
    if (!isPending && (isError || !data)) {
      router.replace("/sign-in");
    }
  }, [data, isError, isPending, router]);

  const handleSignOut = async () => {
    await apiFetch("/api/auth/sign-out", { method: "POST" });
    router.replace("/sign-in");
  };

  if (isPending || isError || !data) {
    return null;
  }

  return (
    <IncidentGuard>
      <div className="flex flex-col h-dvh p-4 gap-4 ">
        <header className="flex justify-between items-center">
          <h1 className="text-xl">Einsatzmonitor</h1>
          <div className="flex gap-2">
            <LeaveIncident />
            <Button type="button" variant="outline" onClick={handleSignOut}>
              Abmelden
            </Button>
          </div>
        </header>
        <main className="flex justify-center items-center placeholder-chart h-full ">
          {children}
        </main>
      </div>
    </IncidentGuard>
  );
};

export default AppShell;
