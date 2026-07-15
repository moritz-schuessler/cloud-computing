import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useAddFiretruckToIncident = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({
      firetruckId,
      incidentId,
    }: {
      firetruckId: string;
      incidentId: string;
    }) => {
      const response = await apiFetch(
        `/api/firetrucks/${firetruckId}/incident`,
        {
          method: "POST",
          body: JSON.stringify({
            incidentId: incidentId,
          }),
        },
      );
      if (!response.ok) {
        throw new Error("Something went wrong.");
      }
      return await response.json();
    },
    onSuccess: (data, parameter) => {
      queryClient.invalidateQueries({
        queryKey: ["firetruck", parameter.firetruckId],
      });
      queryClient.invalidateQueries({
        queryKey: ["incident"],
      });
      queryClient.invalidateQueries({
        queryKey: ["active-incident"],
      });
      queryClient.invalidateQueries({
        queryKey: ["me"],
      });
    },
  });
};

export default useAddFiretruckToIncident;
