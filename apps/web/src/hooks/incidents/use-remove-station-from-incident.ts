import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useRemoveStationFromIncident = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({
      incidentId,
      stationId,
    }: {
      incidentId: string;
      stationId: string;
    }) => {
      const response = await apiFetch(
        `/api/incidents/${incidentId}/stations/${stationId}`,
        {
          method: "DELETE",
        },
      );

      if (!response.ok) {
        throw new Error("Something went wrong.");
      }

      return;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["incidents"] });
    },
  });
};

export default useRemoveStationFromIncident;
