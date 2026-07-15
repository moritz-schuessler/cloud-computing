import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useAddFirefighterToCrew = () => {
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
        `/api/firetrucks/${firetruckId}/firefighter`,
        {
          method: "POST",
          body: JSON.stringify({
            firefighterId: firefighterId,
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

export default useAddFirefighterToCrew ;
