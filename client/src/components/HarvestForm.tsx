import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { useToast } from "@/hooks/use-toast";
import { Loader2 } from "lucide-react";
import { apiRequest } from "@/lib/queryClient";

interface HarvestFormProps {
  cycleId: string;
  userId: string;
  onSuccess: () => void;
}

export default function HarvestForm({ cycleId, userId, onSuccess }: HarvestFormProps) {
  const [harvestDate, setHarvestDate] = useState(new Date().toISOString().split("T")[0]);
  const [totalBirds, setTotalBirds] = useState("");
  const [totalWeight, setTotalWeight] = useState("");
  const [buyer, setBuyer] = useState("");
  const [pricePerKg, setPricePerKg] = useState("");
  const [notes, setNotes] = useState("");
  const { toast } = useToast();
  const queryClient = useQueryClient();

  const mutation = useMutation({
    mutationFn: async (data: any) => {
      const res = await apiRequest("POST", "/api/harvests", data);
      return res.json();
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["/api/harvests"] });
      queryClient.invalidateQueries({ queryKey: ["/api/cycles"] });
      queryClient.invalidateQueries({ queryKey: [`/api/cycles/${cycleId}`] });
      toast({
        title: "Success",
        description: "Harvest recorded successfully",
      });
      onSuccess();
    },
    onError: (error: any) => {
      toast({
        title: "Error",
        description: error.message || "Failed to record harvest",
        variant: "destructive",
      });
    },
  });

  const calculateAvgWeight = () => {
    const birds = parseFloat(totalBirds);
    const weight = parseFloat(totalWeight);
    if (birds > 0 && weight > 0) {
      return (weight / birds).toFixed(2);
    }
    return "0";
  };

  const calculateRevenue = () => {
    const weight = parseFloat(totalWeight);
    const price = parseFloat(pricePerKg);
    if (weight > 0 && price > 0) {
      return (weight * price).toFixed(2);
    }
    return "0";
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    mutation.mutate({
      cycleId,
      harvestDate,
      totalBirdsHarvested: parseInt(totalBirds),
      totalWeight,
      avgWeight: calculateAvgWeight(),
      buyer: buyer || null,
      pricePerKg: pricePerKg || null,
      totalRevenue: calculateRevenue(),
      harvestedBy: userId,
      status: "submitted",
      notes: notes || null,
    });
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div className="space-y-2">
        <Label htmlFor="harvestDate">Harvest Date *</Label>
        <Input
          id="harvestDate"
          type="date"
          value={harvestDate}
          onChange={(e) => setHarvestDate(e.target.value)}
          required
          data-testid="input-harvest-date"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="totalBirds">Total Birds Harvested *</Label>
        <Input
          id="totalBirds"
          type="number"
          placeholder="e.g., 4800"
          value={totalBirds}
          onChange={(e) => setTotalBirds(e.target.value)}
          required
          data-testid="input-total-birds"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="totalWeight">Total Weight (kg) *</Label>
        <Input
          id="totalWeight"
          type="number"
          step="0.01"
          placeholder="e.g., 9600"
          value={totalWeight}
          onChange={(e) => setTotalWeight(e.target.value)}
          required
          data-testid="input-total-weight"
        />
      </div>

      {totalBirds && totalWeight && (
        <div className="p-3 rounded-lg bg-muted">
          <p className="text-sm text-muted-foreground">Average Weight per Bird</p>
          <p className="text-lg font-semibold">{calculateAvgWeight()} kg</p>
        </div>
      )}

      <div className="space-y-2">
        <Label htmlFor="buyer">Buyer</Label>
        <Input
          id="buyer"
          placeholder="e.g., XYZ Processors"
          value={buyer}
          onChange={(e) => setBuyer(e.target.value)}
          data-testid="input-buyer"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="pricePerKg">Price per Kg</Label>
        <Input
          id="pricePerKg"
          type="number"
          step="0.01"
          placeholder="e.g., 120"
          value={pricePerKg}
          onChange={(e) => setPricePerKg(e.target.value)}
          data-testid="input-price-per-kg"
        />
      </div>

      {totalWeight && pricePerKg && (
        <div className="p-3 rounded-lg bg-muted">
          <p className="text-sm text-muted-foreground">Estimated Revenue</p>
          <p className="text-lg font-semibold">{calculateRevenue()} currency</p>
        </div>
      )}

      <div className="space-y-2">
        <Label htmlFor="notes">Notes</Label>
        <Textarea
          id="notes"
          placeholder="Any additional notes..."
          value={notes}
          onChange={(e) => setNotes(e.target.value)}
          rows={3}
          data-testid="input-notes"
        />
      </div>

      <Button
        type="submit"
        className="w-full"
        disabled={mutation.isPending}
        data-testid="button-submit-harvest"
      >
        {mutation.isPending ? (
          <>
            <Loader2 className="mr-2 h-4 w-4 animate-spin" />
            Recording...
          </>
        ) : (
          "Record Harvest"
        )}
      </Button>
    </form>
  );
}
