import { useState } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog";
import { Plus, Loader2 } from "lucide-react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useToast } from "@/hooks/use-toast";
import { apiRequest } from "@/lib/queryClient";

interface GrowerMonitoringProps {
  cycleId: string;
  userId: string;
}

export default function GrowerMonitoring({ cycleId, userId }: GrowerMonitoringProps) {
  const [isOpen, setIsOpen] = useState(false);
  const [recordDate, setRecordDate] = useState(new Date().toISOString().split("T")[0]);
  const [age, setAge] = useState("");
  const [mortality, setMortality] = useState("0");
  const [feedConsumption, setFeedConsumption] = useState("");
  const [waterConsumption, setWaterConsumption] = useState("");
  const [avgWeight, setAvgWeight] = useState("");
  const [temperature, setTemperature] = useState("");
  const [humidity, setHumidity] = useState("");
  const [notes, setNotes] = useState("");
  const { toast } = useToast();
  const queryClient = useQueryClient();

  const mutation = useMutation({
    mutationFn: async (data: any) => {
      const res = await apiRequest("POST", "/api/grower-records", data);
      return res.json();
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["/api/grower-records"] });
      toast({
        title: "Success",
        description: "Grower record added successfully",
      });
      setIsOpen(false);
    },
    onError: (error: any) => {
      toast({
        title: "Error",
        description: error.message || "Failed to add grower record",
        variant: "destructive",
      });
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    
    mutation.mutate({
      cycleId,
      recordDate,
      age: parseInt(age),
      mortality: parseInt(mortality),
      feedConsumption: feedConsumption || null,
      waterConsumption: waterConsumption || null,
      avgWeight: avgWeight || null,
      temperature: temperature || null,
      humidity: humidity || null,
      recordedBy: userId,
      notes: notes || null,
    });
  };

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <h3 className="text-lg font-semibold">Daily Records</h3>
        <Dialog open={isOpen} onOpenChange={setIsOpen}>
          <DialogTrigger asChild>
            <Button size="sm" data-testid="button-add-record">
              <Plus className="h-4 w-4 mr-2" />
              Add Record
            </Button>
          </DialogTrigger>
          <DialogContent className="max-w-md max-h-[90vh] overflow-y-auto">
            <DialogHeader>
              <DialogTitle>Add Daily Record</DialogTitle>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-2">
                <Label htmlFor="recordDate">Record Date *</Label>
                <Input
                  id="recordDate"
                  type="date"
                  value={recordDate}
                  onChange={(e) => setRecordDate(e.target.value)}
                  required
                  data-testid="input-record-date"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="age">Age (days) *</Label>
                <Input
                  id="age"
                  type="number"
                  placeholder="e.g., 15"
                  value={age}
                  onChange={(e) => setAge(e.target.value)}
                  required
                  data-testid="input-age"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="mortality">Mortality</Label>
                <Input
                  id="mortality"
                  type="number"
                  placeholder="e.g., 5"
                  value={mortality}
                  onChange={(e) => setMortality(e.target.value)}
                  data-testid="input-mortality"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="feedConsumption">Feed Consumption (kg)</Label>
                <Input
                  id="feedConsumption"
                  type="number"
                  step="0.01"
                  placeholder="e.g., 150"
                  value={feedConsumption}
                  onChange={(e) => setFeedConsumption(e.target.value)}
                  data-testid="input-feed"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="waterConsumption">Water Consumption (L)</Label>
                <Input
                  id="waterConsumption"
                  type="number"
                  step="0.01"
                  placeholder="e.g., 300"
                  value={waterConsumption}
                  onChange={(e) => setWaterConsumption(e.target.value)}
                  data-testid="input-water"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="avgWeight">Average Weight (kg)</Label>
                <Input
                  id="avgWeight"
                  type="number"
                  step="0.01"
                  placeholder="e.g., 1.5"
                  value={avgWeight}
                  onChange={(e) => setAvgWeight(e.target.value)}
                  data-testid="input-avg-weight"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="temperature">Temperature (°C)</Label>
                  <Input
                    id="temperature"
                    type="number"
                    step="0.1"
                    placeholder="e.g., 28.5"
                    value={temperature}
                    onChange={(e) => setTemperature(e.target.value)}
                    data-testid="input-temperature"
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="humidity">Humidity (%)</Label>
                  <Input
                    id="humidity"
                    type="number"
                    step="0.1"
                    placeholder="e.g., 65"
                    value={humidity}
                    onChange={(e) => setHumidity(e.target.value)}
                    data-testid="input-humidity"
                  />
                </div>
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
                data-testid="button-submit-record"
              >
                {mutation.isPending ? (
                  <>
                    <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                    Saving...
                  </>
                ) : (
                  "Save Record"
                )}
              </Button>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      <Card>
        <CardContent className="p-6">
          <p className="text-muted-foreground text-center">
            Grower monitoring records will appear here
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
