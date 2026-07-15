import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useRemoveFirefighterFromCrew = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({
      firetruckId,
      firefighterId,
    }: {
      firetruckId: string;
      firefighterId: string;
    }) => {
      const response = await apiFetch(
        `/api/firetrucks/${firetruckId}/crew/${firefighterId}`,
        {
          method: "DELETE",
        },
      );

      if (!response.ok) {
        throw new Error("Something went wrong.");
      }

      return;
    },
    onSuccess: (data, variables) => {
      queryClient.invalidateQueries({
        queryKey: ["firetruck", variables.firetruckId],
      });
    },
  });
};

export default useRemoveFirefighterFromCrew;
