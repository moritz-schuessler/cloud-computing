import { useMutation, useQueryClient } from "@tanstack/react-query";
import { apiFetch } from "@/lib/api";

const useCreateIncident = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({
      keyword,
      adress,
    }: {
      keyword: string;
      adress: string;
    }) => {
      const response = await apiFetch(`/api/incidents`, {
        method: "POST",
        body: JSON.stringify({
          keyword,
          adress,
        }),
      });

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

export default useCreateIncident;
