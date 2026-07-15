import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useAddStationToIncident = () => {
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
        `/api/incidents/${incidentId}/stations`,
        {
          method: "POST",
          body: JSON.stringify({
            stationId: stationId,
          }),
        },
      );
      if (!response.ok) {
        throw new Error("Something went wrong.");
      }
      return;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({
        queryKey: ["incidents"],
      });
    },
  });
};

export default useAddStationToIncident;
