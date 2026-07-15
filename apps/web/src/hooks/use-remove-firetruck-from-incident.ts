import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useRemoveFiretruckFromIncident = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({ firetruckId }: { firetruckId: string }) => {
      const response = await apiFetch(
        `/api/firetrucks/${firetruckId}/incident`,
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
      queryClient.invalidateQueries();
    },
  });
};

export default useRemoveFiretruckFromIncident;
