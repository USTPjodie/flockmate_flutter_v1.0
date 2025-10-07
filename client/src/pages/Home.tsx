import { useAuth } from "@/contexts/AuthContext";
import { useQuery } from "@tanstack/react-query";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Bird, TrendingUp, AlertCircle, Package } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import type { Cycle } from "@shared/schema";

export default function Home() {
  const { user } = useAuth();
  
  // Get user profile to determine role
  const { data: profile } = useQuery<any>({
    queryKey: ["/api/profile", user?.id],
    enabled: !!user?.id,
  });

  const { data: cycles, isLoading } = useQuery<Cycle[]>({
    queryKey: ["/api/cycles", { userId: user?.id, role: profile?.role }],
    enabled: !!user?.id && !!profile?.role,
  });

  const activeCycles = cycles?.filter(c => c.status === "active") || [];
  const plannedCycles = cycles?.filter(c => c.status === "planned") || [];
  const harvestedCycles = cycles?.filter(c => c.status === "harvested") || [];

  return (
    <div className="min-h-screen bg-background p-4 pb-20">
      <div className="max-w-4xl mx-auto space-y-6">
        <div className="flex items-center gap-3 mb-6">
          <div className="flex items-center justify-center w-12 h-12 rounded-xl bg-primary/10">
            <Bird className="w-6 h-6 text-primary" />
          </div>
          <div>
            <h1 className="text-2xl font-bold" data-testid="text-page-title">Dashboard</h1>
            <p className="text-sm text-muted-foreground">
              {profile?.role === "technician" ? "Poultry Technician" : "Poultry Farmer"}
            </p>
          </div>
        </div>

        {isLoading ? (
          <div className="grid grid-cols-2 gap-4">
            {[1, 2, 3, 4].map((i) => (
              <Card key={i}>
                <CardHeader className="flex flex-row items-center justify-between gap-2 space-y-0 pb-2">
                  <Skeleton className="h-4 w-20" />
                  <Skeleton className="h-4 w-4 rounded" />
                </CardHeader>
                <CardContent>
                  <Skeleton className="h-8 w-12 mb-1" />
                  <Skeleton className="h-3 w-16" />
                </CardContent>
              </Card>
            ))}
          </div>
        ) : (
          <div className="grid grid-cols-2 gap-4">
            <Card data-testid="card-active-cycles">
              <CardHeader className="flex flex-row items-center justify-between gap-2 space-y-0 pb-2">
                <CardTitle className="text-sm font-medium">Active Cycles</CardTitle>
                <TrendingUp className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold" data-testid="text-active-count">{activeCycles.length}</div>
                <p className="text-xs text-muted-foreground">Currently running</p>
              </CardContent>
            </Card>

            <Card data-testid="card-planned-cycles">
              <CardHeader className="flex flex-row items-center justify-between gap-2 space-y-0 pb-2">
                <CardTitle className="text-sm font-medium">Planned</CardTitle>
                <Package className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold" data-testid="text-planned-count">{plannedCycles.length}</div>
                <p className="text-xs text-muted-foreground">Upcoming cycles</p>
              </CardContent>
            </Card>

            <Card data-testid="card-harvested-cycles">
              <CardHeader className="flex flex-row items-center justify-between gap-2 space-y-0 pb-2">
                <CardTitle className="text-sm font-medium">Harvested</CardTitle>
                <Bird className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold" data-testid="text-harvested-count">{harvestedCycles.length}</div>
                <p className="text-xs text-muted-foreground">Ready to close</p>
              </CardContent>
            </Card>

            <Card data-testid="card-total-cycles">
              <CardHeader className="flex flex-row items-center justify-between gap-2 space-y-0 pb-2">
                <CardTitle className="text-sm font-medium">Total Cycles</CardTitle>
                <AlertCircle className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold" data-testid="text-total-count">{cycles?.length || 0}</div>
                <p className="text-xs text-muted-foreground">All time</p>
              </CardContent>
            </Card>
          </div>
        )}

        <Card>
          <CardHeader>
            <CardTitle>Recent Cycles</CardTitle>
          </CardHeader>
          <CardContent>
            {isLoading ? (
              <div className="space-y-3">
                {[1, 2, 3].map((i) => (
                  <Skeleton key={i} className="h-16 w-full" />
                ))}
              </div>
            ) : cycles && cycles.length > 0 ? (
              <div className="space-y-3">
                {cycles.slice(0, 5).map((cycle) => (
                  <div
                    key={cycle.id}
                    className="flex items-center justify-between p-3 rounded-lg border hover-elevate active-elevate-2"
                    data-testid={`cycle-${cycle.id}`}
                  >
                    <div className="flex-1">
                      <h3 className="font-medium" data-testid={`text-cycle-number-${cycle.id}`}>
                        {cycle.cycleNumber}
                      </h3>
                      <p className="text-sm text-muted-foreground">
                        {cycle.houseNumber && `House ${cycle.houseNumber} • `}
                        {cycle.targetBirds ? `${cycle.targetBirds.toLocaleString()} birds` : "No target set"}
                      </p>
                    </div>
                    <div className="text-right">
                      <div
                        className={`inline-flex px-2 py-1 text-xs font-medium rounded-md ${
                          cycle.status === "active"
                            ? "bg-green-500/10 text-green-600 dark:text-green-400"
                            : cycle.status === "planned"
                            ? "bg-blue-500/10 text-blue-600 dark:text-blue-400"
                            : cycle.status === "harvested"
                            ? "bg-orange-500/10 text-orange-600 dark:text-orange-400"
                            : "bg-gray-500/10 text-gray-600 dark:text-gray-400"
                        }`}
                        data-testid={`badge-status-${cycle.id}`}
                      >
                        {cycle.status}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="text-center py-8 text-muted-foreground" data-testid="text-no-cycles">
                No cycles yet. Start a new cycle to begin.
              </div>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
