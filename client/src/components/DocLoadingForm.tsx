import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { useToast } from "@/hooks/use-toast";
import { Loader2 } from "lucide-react";
import { apiRequest } from "@/lib/queryClient";

interface DocLoadingFormProps {
  cycleId: string;
  userId: string;
  onSuccess: () => void;
}

export default function DocLoadingForm({ cycleId, userId, onSuccess }: DocLoadingFormProps) {
  const [loadingDate, setLoadingDate] = useState(new Date().toISOString().split("T")[0]);
  const [numberOfChicks, setNumberOfChicks] = useState("");
  const [supplier, setSupplier] = useState("");
  const [batchNumber, setBatchNumber] = useState("");
  const [notes, setNotes] = useState("");
  const { toast } = useToast();
  const queryClient = useQueryClient();

  const mutation = useMutation({
    mutationFn: async (data: any) => {
      const res = await apiRequest("POST", "/api/doc-loadings", data);
      return res.json();
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["/api/doc-loadings"] });
      queryClient.invalidateQueries({ queryKey: ["/api/cycles"] });
      queryClient.invalidateQueries({ queryKey: [`/api/cycles/${cycleId}`] });
      toast({
        title: "Success",
        description: "DOC loading recorded successfully",
      });
      onSuccess();
    },
    onError: (error: any) => {
      toast({
        title: "Error",
        description: error.message || "Failed to record DOC loading",
        variant: "destructive",
      });
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    mutation.mutate({
      cycleId,
      loadingDate,
      numberOfChicks: parseInt(numberOfChicks),
      supplier: supplier || null,
      batchNumber: batchNumber || null,
      loadedBy: userId,
      notes: notes || null,
    });
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div className="space-y-2">
        <Label htmlFor="loadingDate">Loading Date *</Label>
        <Input
          id="loadingDate"
          type="date"
          value={loadingDate}
          onChange={(e) => setLoadingDate(e.target.value)}
          required
          data-testid="input-loading-date"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="numberOfChicks">Number of Chicks *</Label>
        <Input
          id="numberOfChicks"
          type="number"
          placeholder="e.g., 5000"
          value={numberOfChicks}
          onChange={(e) => setNumberOfChicks(e.target.value)}
          required
          data-testid="input-number-chicks"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="supplier">Supplier</Label>
        <Input
          id="supplier"
          placeholder="e.g., ABC Hatchery"
          value={supplier}
          onChange={(e) => setSupplier(e.target.value)}
          data-testid="input-supplier"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="batchNumber">Batch Number</Label>
        <Input
          id="batchNumber"
          placeholder="e.g., B-2025-001"
          value={batchNumber}
          onChange={(e) => setBatchNumber(e.target.value)}
          data-testid="input-batch-number"
        />
      </div>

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
        data-testid="button-submit-doc"
      >
        {mutation.isPending ? (
          <>
            <Loader2 className="mr-2 h-4 w-4 animate-spin" />
            Recording...
          </>
        ) : (
          "Record DOC Loading"
        )}
      </Button>
    </form>
  );
}
