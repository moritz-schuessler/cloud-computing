import { IncidentEntity } from "@alarm-monitor/shared/src";
import { useQuery } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useGetStationIncidents = (stationId: string | undefined) => {
  return useQuery({
    queryKey: ["station/me/incidents"],
    queryFn: async () => {
      const response = await apiFetch(
        `/api/stations/${stationId!}/incidents`,
      );
      return (await response.json()) as IncidentEntity[];
    },
    enabled: !!stationId,
  });
};

export default useGetStationIncidents;
