import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useUpdateCrewLocked = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({
      firetruckId,
      locked,
    }: {
      firetruckId: string;
      locked: boolean;
    }) => {
      const response = await apiFetch(
        `/api/firetrucks/${firetruckId}/crew`,
        {
          method: "PATCH",
          body: JSON.stringify({
            locked: locked,
          }),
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

export default useUpdateCrewLocked;
