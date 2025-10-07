import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { useToast } from "@/hooks/use-toast";
import { Loader2 } from "lucide-react";
import { apiRequest } from "@/lib/queryClient";

interface SupplyDeliveryFormProps {
  cycleId: string;
  userId: string;
  onSuccess: () => void;
}

export default function SupplyDeliveryForm({ cycleId, userId, onSuccess }: SupplyDeliveryFormProps) {
  const [deliveryDate, setDeliveryDate] = useState(new Date().toISOString().split("T")[0]);
  const [supplyType, setSupplyType] = useState("");
  const [quantity, setQuantity] = useState("");
  const [unit, setUnit] = useState("");
  const [supplier, setSupplier] = useState("");
  const [cost, setCost] = useState("");
  const [notes, setNotes] = useState("");
  const { toast } = useToast();
  const queryClient = useQueryClient();

  const mutation = useMutation({
    mutationFn: async (data: any) => {
      const res = await apiRequest("POST", "/api/supply-deliveries", data);
      return res.json();
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["/api/supply-deliveries"] });
      toast({
        title: "Success",
        description: "Supply delivery recorded successfully",
      });
      onSuccess();
    },
    onError: (error: any) => {
      toast({
        title: "Error",
        description: error.message || "Failed to record supply delivery",
        variant: "destructive",
      });
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    mutation.mutate({
      cycleId,
      deliveryDate,
      supplyType,
      quantity,
      unit,
      supplier: supplier || null,
      cost: cost || null,
      deliveredBy: userId,
      status: "submitted",
      notes: notes || null,
    });
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div className="space-y-2">
        <Label htmlFor="deliveryDate">Delivery Date *</Label>
        <Input
          id="deliveryDate"
          type="date"
          value={deliveryDate}
          onChange={(e) => setDeliveryDate(e.target.value)}
          required
          data-testid="input-delivery-date"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="supplyType">Supply Type *</Label>
        <Select value={supplyType} onValueChange={setSupplyType} required>
          <SelectTrigger id="supplyType" data-testid="select-supply-type">
            <SelectValue placeholder="Select supply type" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="feed">Feed</SelectItem>
            <SelectItem value="medicine">Medicine</SelectItem>
            <SelectItem value="vaccine">Vaccine</SelectItem>
            <SelectItem value="equipment">Equipment</SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div className="grid grid-cols-2 gap-4">
        <div className="space-y-2">
          <Label htmlFor="quantity">Quantity *</Label>
          <Input
            id="quantity"
            type="number"
            step="0.01"
            placeholder="e.g., 100"
            value={quantity}
            onChange={(e) => setQuantity(e.target.value)}
            required
            data-testid="input-quantity"
          />
        </div>
        <div className="space-y-2">
          <Label htmlFor="unit">Unit *</Label>
          <Input
            id="unit"
            placeholder="e.g., kg, bags"
            value={unit}
            onChange={(e) => setUnit(e.target.value)}
            required
            data-testid="input-unit"
          />
        </div>
      </div>

      <div className="space-y-2">
        <Label htmlFor="supplier">Supplier</Label>
        <Input
          id="supplier"
          placeholder="e.g., ABC Feeds"
          value={supplier}
          onChange={(e) => setSupplier(e.target.value)}
          data-testid="input-supplier"
        />
      </div>

      <div className="space-y-2">
        <Label htmlFor="cost">Cost</Label>
        <Input
          id="cost"
          type="number"
          step="0.01"
          placeholder="e.g., 5000"
          value={cost}
          onChange={(e) => setCost(e.target.value)}
          data-testid="input-cost"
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
        data-testid="button-submit-supply"
      >
        {mutation.isPending ? (
          <>
            <Loader2 className="mr-2 h-4 w-4 animate-spin" />
            Recording...
          </>
        ) : (
          "Record Supply Delivery"
        )}
      </Button>
    </form>
  );
}
