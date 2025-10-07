import { useAuth } from "@/contexts/AuthContext";
import { useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Plus, Bird, Calendar } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { useLocation } from "wouter";
import type { Cycle } from "@shared/schema";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog";
import NewCycleForm from "@/components/NewCycleForm";

export default function Cycles() {
  const { user } = useAuth();
  const [, setLocation] = useLocation();
  const [isNewCycleOpen, setIsNewCycleOpen] = useState(false);
  
  const { data: profile } = useQuery<any>({
    queryKey: ["/api/profile", user?.id],
    enabled: !!user?.id,
  });

  const { data: cycles, isLoading } = useQuery<Cycle[]>({
    queryKey: ["/api/cycles", { userId: user?.id, role: profile?.role }],
    enabled: !!user?.id && !!profile?.role,
  });

  const getStatusColor = (status: string) => {
    switch (status) {
      case "active":
        return "bg-green-500/10 text-green-600 dark:text-green-400";
      case "planned":
        return "bg-blue-500/10 text-blue-600 dark:text-blue-400";
      case "harvested":
        return "bg-orange-500/10 text-orange-600 dark:text-orange-400";
      case "completed":
        return "bg-purple-500/10 text-purple-600 dark:text-purple-400";
      default:
        return "bg-gray-500/10 text-gray-600 dark:text-gray-400";
    }
  };

  return (
    <div className="min-h-screen bg-background p-4 pb-20">
      <div className="max-w-4xl mx-auto space-y-6">
        <div className="flex items-center justify-between mb-6">
          <div className="flex items-center gap-3">
            <div className="flex items-center justify-center w-12 h-12 rounded-xl bg-primary/10">
              <Bird className="w-6 h-6 text-primary" />
            </div>
            <div>
              <h1 className="text-2xl font-bold" data-testid="text-page-title">Cycles</h1>
              <p className="text-sm text-muted-foreground">Manage poultry production cycles</p>
            </div>
          </div>
          
          <Dialog open={isNewCycleOpen} onOpenChange={setIsNewCycleOpen}>
            <DialogTrigger asChild>
              <Button data-testid="button-new-cycle">
                <Plus className="h-4 w-4 mr-2" />
                New Cycle
              </Button>
            </DialogTrigger>
            <DialogContent className="max-w-md max-h-[90vh] overflow-y-auto">
              <DialogHeader>
                <DialogTitle>Start New Cycle</DialogTitle>
              </DialogHeader>
              <NewCycleForm 
                userId={user?.id || ""}
                role={profile?.role || "farmer"}
                onSuccess={() => setIsNewCycleOpen(false)}
              />
            </DialogContent>
          </Dialog>
        </div>

        {isLoading ? (
          <div className="space-y-4">
            {[1, 2, 3].map((i) => (
              <Skeleton key={i} className="h-32 w-full" />
            ))}
          </div>
        ) : cycles && cycles.length > 0 ? (
          <div className="space-y-4">
            {cycles.map((cycle) => (
              <Card 
                key={cycle.id} 
                className="hover-elevate active-elevate-2 cursor-pointer"
                onClick={() => setLocation(`/cycles/${cycle.id}`)}
                data-testid={`card-cycle-${cycle.id}`}
              >
                <CardHeader className="flex flex-row items-start justify-between gap-2 space-y-0 pb-3">
                  <div className="flex-1">
                    <CardTitle className="text-lg" data-testid={`text-cycle-number-${cycle.id}`}>
                      {cycle.cycleNumber}
                    </CardTitle>
                    <p className="text-sm text-muted-foreground mt-1">
                      {cycle.houseNumber && `House ${cycle.houseNumber}`}
                    </p>
                  </div>
                  <div
                    className={`inline-flex px-2 py-1 text-xs font-medium rounded-md ${getStatusColor(cycle.status)}`}
                    data-testid={`badge-status-${cycle.id}`}
                  >
                    {cycle.status}
                  </div>
                </CardHeader>
                <CardContent>
                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <p className="text-xs text-muted-foreground">Target Birds</p>
                      <p className="text-sm font-medium" data-testid={`text-target-${cycle.id}`}>
                        {cycle.targetBirds?.toLocaleString() || "Not set"}
                      </p>
                    </div>
                    {cycle.startDate && (
                      <div>
                        <p className="text-xs text-muted-foreground">Start Date</p>
                        <p className="text-sm font-medium flex items-center gap-1">
                          <Calendar className="h-3 w-3" />
                          {new Date(cycle.startDate).toLocaleDateString()}
                        </p>
                      </div>
                    )}
                  </div>
                  {cycle.notes && (
                    <p className="text-xs text-muted-foreground mt-3 line-clamp-2">
                      {cycle.notes}
                    </p>
                  )}
                </CardContent>
              </Card>
            ))}
          </div>
        ) : (
          <Card>
            <CardContent className="text-center py-12">
              <Bird className="h-12 w-12 mx-auto mb-4 text-muted-foreground" />
              <p className="text-muted-foreground mb-4" data-testid="text-no-cycles">
                No cycles yet. Start your first cycle to begin.
              </p>
              <Dialog open={isNewCycleOpen} onOpenChange={setIsNewCycleOpen}>
                <DialogTrigger asChild>
                  <Button data-testid="button-start-first-cycle">
                    <Plus className="h-4 w-4 mr-2" />
                    Start First Cycle
                  </Button>
                </DialogTrigger>
                <DialogContent className="max-w-md max-h-[90vh] overflow-y-auto">
                  <DialogHeader>
                    <DialogTitle>Start New Cycle</DialogTitle>
                  </DialogHeader>
                  <NewCycleForm 
                    userId={user?.id || ""}
                    role={profile?.role || "farmer"}
                    onSuccess={() => setIsNewCycleOpen(false)}
                  />
                </DialogContent>
              </Dialog>
            </CardContent>
          </Card>
        )}
      </div>
    </div>
  );
}
