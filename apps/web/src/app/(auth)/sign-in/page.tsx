"use client";

import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import useGetStations from "@/hooks/stations/use-get-stations";
import { apiFetch } from "@/lib/api";
import { useRouter } from "next/navigation";
import { FormEvent, useState } from "react";

const SignInPage = () => {
  const router = useRouter();
  const { data: stations } = useGetStations();
  const [radioIdentification, setRadioIdentification] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();

    if (!radioIdentification) {
      return;
    }

    setIsSubmitting(true);

    try {
      const response = await apiFetch("/api/auth", {
        method: "POST",
        body: JSON.stringify({ radioIdentification }),
      });

      if (!response.ok) {
        return;
      }

      router.replace("/incident");
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <main className="flex justify-center items-center w-dvw h-dvh">
      <form
        onSubmit={handleSubmit}
        className="flex gap-4 justify-center w-full p-4"
      >
        <Select
          value={radioIdentification}
          onValueChange={setRadioIdentification}
        >
          <SelectTrigger className="max-w-full w-[40ch]">
            <SelectValue placeholder="Feuerwehrauto" />
          </SelectTrigger>
          <SelectContent>
            {stations?.map((station) => (
              <SelectGroup key={station.id}>
                <SelectLabel>{station.name}</SelectLabel>
                {station.firetrucks.map((firetruck) => (
                  <SelectItem
                    value={firetruck.radioIdentification}
                    key={firetruck.id}
                  >
                    {firetruck.radioIdentification}
                  </SelectItem>
                ))}
              </SelectGroup>
            ))}
          </SelectContent>
        </Select>
        <Button type="submit" disabled={!radioIdentification || isSubmitting}>
          Sign in
        </Button>
      </form>
    </main>
  );
};

export default SignInPage;
