"use client";

import { Button } from "@/components/ui/button";
import useGetMe from "@/hooks/use-get-me";
import useRemoveFiretruckFromIncident from "@/hooks/use-remove-firetruck-from-incident";

const LeaveIncident = () => {
  const mutation = useRemoveFiretruckFromIncident();
  const { data: me, isPending } = useGetMe();

  if (isPending || !me?.firetruck.activeIncident) {
    return null;
  }

  return (
    <form
      onSubmit={(event) => {
        event.preventDefault();
        mutation.mutate({ firetruckId: me.firetruck.id });
      }}
    >
      <Button type="submit" variant="outline">
        Einsatz verlassen
      </Button>
    </form>
  );
};

export default LeaveIncident;
