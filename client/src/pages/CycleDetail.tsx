import { useAuth } from "@/contexts/AuthContext";
import { useQuery } from "@tanstack/react-query";
import { useRoute, useLocation } from "wouter";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Bird, ArrowLeft, Plus, Package, TrendingUp, Harvest, FileText } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { useState } from "react";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog";
import type { Cycle } from "@shared/schema";
import DocLoadingForm from "@/components/DocLoadingForm";
import SupplyDeliveryForm from "@/components/SupplyDeliveryForm";
import GrowerMonitoring from "@/components/GrowerMonitoring";
import HarvestForm from "@/components/HarvestForm";
import ReconciliationView from "@/components/ReconciliationView";

export default function CycleDetail() {
  const [, params] = useRoute("/cycles/:id");
  const cycleId = params?.id;
  const [, setLocation] = useLocation();
  const { user } = useAuth();
  const [activeDialog, setActiveDialog] = useState<string | null>(null);

  const { data: profile } = useQuery<any>({
    queryKey: ["/api/profile", user?.id],
    enabled: !!user?.id,
  });

  const { data: cycle, isLoading } = useQuery<Cycle>({
    queryKey: [`/api/cycles/${cycleId}`],
    enabled: !!cycleId,
  });

  const isTechnician = profile?.role === "technician";

  if (isLoading) {
    return (
      <div className="min-h-screen bg-background p-4 pb-20">
        <div className="max-w-4xl mx-auto space-y-6">
          <Skeleton className="h-12 w-full" />
          <Skeleton className="h-32 w-full" />
          <div className="grid grid-cols-2 gap-4">
            {[1, 2, 3, 4].map((i) => (
              <Skeleton key={i} className="h-24" />
            ))}
          </div>
        </div>
      </div>
    );
  }

  if (!cycle) {
    return (
      <div className="min-h-screen bg-background p-4 flex items-center justify-center">
        <div className="text-center">
          <p className="text-muted-foreground">Cycle not found</p>
          <Button onClick={() => setLocation("/cycles")} className="mt-4">
            Back to Cycles
          </Button>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background p-4 pb-20">
      <div className="max-w-4xl mx-auto space-y-6">
        <div className="flex items-center gap-3 mb-6">
          <Button
            variant="ghost"
            size="icon"
            onClick={() => setLocation("/cycles")}
            data-testid="button-back"
          >
            <ArrowLeft className="h-5 w-5" />
          </Button>
          <div className="flex-1">
            <h1 className="text-2xl font-bold" data-testid="text-cycle-number">
              {cycle.cycleNumber}
            </h1>
            <p className="text-sm text-muted-foreground">
              {cycle.houseNumber && `House ${cycle.houseNumber}`}
            </p>
          </div>
          <div
            className={`px-3 py-1 text-sm font-medium rounded-md ${
              cycle.status === "active"
                ? "bg-green-500/10 text-green-600 dark:text-green-400"
                : cycle.status === "planned"
                ? "bg-blue-500/10 text-blue-600 dark:text-blue-400"
                : cycle.status === "harvested"
                ? "bg-orange-500/10 text-orange-600 dark:text-orange-400"
                : "bg-gray-500/10 text-gray-600 dark:text-gray-400"
            }`}
            data-testid="badge-status"
          >
            {cycle.status}
          </div>
        </div>

        <Card>
          <CardHeader>
            <CardTitle>Cycle Information</CardTitle>
          </CardHeader>
          <CardContent className="grid grid-cols-2 gap-4">
            <div>
              <p className="text-xs text-muted-foreground">Target Birds</p>
              <p className="text-sm font-medium">
                {cycle.targetBirds?.toLocaleString() || "Not set"}
              </p>
            </div>
            {cycle.startDate && (
              <div>
                <p className="text-xs text-muted-foreground">Start Date</p>
                <p className="text-sm font-medium">
                  {new Date(cycle.startDate).toLocaleDateString()}
                </p>
              </div>
            )}
            {cycle.endDate && (
              <div>
                <p className="text-xs text-muted-foreground">End Date</p>
                <p className="text-sm font-medium">
                  {new Date(cycle.endDate).toLocaleDateString()}
                </p>
              </div>
            )}
          </CardContent>
        </Card>

        <div className="space-y-3">
          <h2 className="text-lg font-semibold">Actions</h2>

          <Dialog open={activeDialog === "doc"} onOpenChange={(open) => setActiveDialog(open ? "doc" : null)}>
            <DialogTrigger asChild>
              <Button
                variant="outline"
                className="w-full justify-start h-auto py-4"
                data-testid="button-doc-loading"
              >
                <div className="flex items-center gap-3 flex-1">
                  <div className="flex items-center justify-center w-10 h-10 rounded-lg bg-primary/10">
                    <Bird className="h-5 w-5 text-primary" />
                  </div>
                  <div className="text-left">
                    <p className="font-medium">DOC Loading</p>
                    <p className="text-xs text-muted-foreground">Record day-old chicks</p>
                  </div>
                </div>
              </Button>
            </DialogTrigger>
            <DialogContent className="max-w-md max-h-[90vh] overflow-y-auto">
              <DialogHeader>
                <DialogTitle>DOC Loading</DialogTitle>
              </DialogHeader>
              <DocLoadingForm
                cycleId={cycleId || ""}
                userId={user?.id || ""}
                onSuccess={() => setActiveDialog(null)}
              />
            </DialogContent>
          </Dialog>

          <Dialog open={activeDialog === "supply"} onOpenChange={(open) => setActiveDialog(open ? "supply" : null)}>
            <DialogTrigger asChild>
              <Button
                variant="outline"
                className="w-full justify-start h-auto py-4"
                data-testid="button-supply-delivery"
              >
                <div className="flex items-center gap-3 flex-1">
                  <div className="flex items-center justify-center w-10 h-10 rounded-lg bg-primary/10">
                    <Package className="h-5 w-5 text-primary" />
                  </div>
                  <div className="text-left">
                    <p className="font-medium">Supply Delivery</p>
                    <p className="text-xs text-muted-foreground">Record feed, medicine, etc.</p>
                  </div>
                </div>
              </Button>
            </DialogTrigger>
            <DialogContent className="max-w-md max-h-[90vh] overflow-y-auto">
              <DialogHeader>
                <DialogTitle>Supply Delivery</DialogTitle>
              </DialogHeader>
              <SupplyDeliveryForm
                cycleId={cycleId || ""}
                userId={user?.id || ""}
                onSuccess={() => setActiveDialog(null)}
              />
            </DialogContent>
          </Dialog>

          <Button
            variant="outline"
            className="w-full justify-start h-auto py-4"
            onClick={() => setLocation(`/cycles/${cycleId}/grower`)}
            data-testid="button-grower-monitoring"
          >
            <div className="flex items-center gap-3 flex-1">
              <div className="flex items-center justify-center w-10 h-10 rounded-lg bg-primary/10">
                <TrendingUp className="h-5 w-5 text-primary" />
              </div>
              <div className="text-left">
                <p className="font-medium">Grower Monitoring</p>
                <p className="text-xs text-muted-foreground">Daily records & performance</p>
              </div>
            </div>
          </Button>

          <Dialog open={activeDialog === "harvest"} onOpenChange={(open) => setActiveDialog(open ? "harvest" : null)}>
            <DialogTrigger asChild>
              <Button
                variant="outline"
                className="w-full justify-start h-auto py-4"
                data-testid="button-harvest"
              >
                <div className="flex items-center gap-3 flex-1">
                  <div className="flex items-center justify-center w-10 h-10 rounded-lg bg-primary/10">
                    <Harvest className="h-5 w-5 text-primary" />
                  </div>
                  <div className="text-left">
                    <p className="font-medium">Make Harvest</p>
                    <p className="text-xs text-muted-foreground">Record harvest details</p>
                  </div>
                </div>
              </Button>
            </DialogTrigger>
            <DialogContent className="max-w-md max-h-[90vh] overflow-y-auto">
              <DialogHeader>
                <DialogTitle>Harvest</DialogTitle>
              </DialogHeader>
              <HarvestForm
                cycleId={cycleId || ""}
                userId={user?.id || ""}
                onSuccess={() => setActiveDialog(null)}
              />
            </DialogContent>
          </Dialog>

          {isTechnician && cycle.status === "harvested" && (
            <Button
              variant="outline"
              className="w-full justify-start h-auto py-4"
              onClick={() => setLocation(`/cycles/${cycleId}/reconciliation`)}
              data-testid="button-reconciliation"
            >
              <div className="flex items-center gap-3 flex-1">
                <div className="flex items-center justify-center w-10 h-10 rounded-lg bg-primary/10">
                  <FileText className="h-5 w-5 text-primary" />
                </div>
                <div className="text-left">
                  <p className="font-medium">Performance Reconciliation</p>
                  <p className="text-xs text-muted-foreground">Analyze cycle performance</p>
                </div>
              </div>
            </Button>
          )}
        </div>
      </div>
    </div>
  );
}
