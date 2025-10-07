import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";

interface ReconciliationViewProps {
  cycleId: string;
}

export default function ReconciliationView({ cycleId }: ReconciliationViewProps) {
  return (
    <div className="space-y-4">
      <Card>
        <CardHeader>
          <CardTitle>Performance Reconciliation</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-muted-foreground text-center">
            Reconciliation feature coming soon
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
