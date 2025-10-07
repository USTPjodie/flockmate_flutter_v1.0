import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { useToast } from "@/hooks/use-toast";
import { Loader2 } from "lucide-react";
import { apiRequest } from "@/lib/queryClient";

interface NewCycleFormProps {
  userId: string;
  role: string;
  onSuccess: () => void;
}

export default function NewCycleForm({ userId, role, onSuccess }: NewCycleFormProps) {
  const [cycleNumber, setCycleNumber] = useState("");
  const [houseNumber, setHouseNumber] = useState("");
  const [targetBirds, setTargetBirds] = useState("");
  const [startDate, setStartDate] = useState("");
  const [notes, setNotes] = useState("");
  const { toast } = useToast();
  const queryClient = useQueryClient();

  const createCycleMutation = useMutation({
    mutationFn: async (data: any) => {
      const res = await apiRequest("POST", "/api/cycles", data);
      return res.json();
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["/api/cycles"] });
      toast({
        title: "Success",
        description: "New cycle created successfully",
      });
      onSuccess();
    },
    onError: (error: any) => {
      toast({
        title: "Error",
        description: error.message || "Failed to create cycle",
        variant: "destructive",
      });
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    const cycleData: any = {
      cycleNumber,
      houseNumber: houseNumber || null,
      targetBirds: targetBirds ? parseInt(targetBirds) : null,
      startDate: startDate || null,
      status: "planned",
      notes: notes || null,
    };

    // Set appropriate ID based on role
    if (role === "farmer") {
      cycleData.farmerId = userId;
    } else if (role === "technician") {
      cycleData.technicianId = userId;
    }

    createCycleMutation.mutate(cycleData);
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div className="space-y-2">
        <Label htmlFor="cycleNumber">Cycle Number *</Label>
        <Input
          id="cycleNumber"
          placeholder="e.g., C-2025-001"
          value={cycleNumber}
          onChange={(e) => setCycleNumber(e.target.value)}
          required
          data-testid="input-cycle-number"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="houseNumber">House Number</Label>
        <Input
          id="houseNumber"
          placeholder="e.g., H-1"
          value={houseNumber}
          onChange={(e) => setHouseNumber(e.target.value)}
          data-testid="input-house-number"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="targetBirds">Target Number of Birds</Label>
        <Input
          id="targetBirds"
          type="number"
          placeholder="e.g., 5000"
          value={targetBirds}
          onChange={(e) => setTargetBirds(e.target.value)}
          data-testid="input-target-birds"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="startDate">Start Date</Label>
        <Input
          id="startDate"
          type="date"
          value={startDate}
          onChange={(e) => setStartDate(e.target.value)}
          data-testid="input-start-date"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="notes">Notes</Label>
        <Textarea
          id="notes"
          placeholder="Add any notes about this cycle..."
          value={notes}
          onChange={(e) => setNotes(e.target.value)}
          rows={3}
          data-testid="input-notes"
        />
      </div>

      <Button
        type="submit"
        className="w-full"
        disabled={createCycleMutation.isPending}
        data-testid="button-submit-cycle"
      >
        {createCycleMutation.isPending ? (
          <>
            <Loader2 className="mr-2 h-4 w-4 animate-spin" />
            Creating...
          </>
        ) : (
          "Create Cycle"
        )}
      </Button>
    </form>
  );
}
