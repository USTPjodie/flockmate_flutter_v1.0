import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { AlertTriangle, CheckCircle, XCircle, Clock } from "lucide-react";
import { useState } from "react";

interface Alert {
  id: string;
  title: string;
  message: string;
  severity: "info" | "warning" | "critical";
  metricValue: number;
  unit: string;
  timestamp: string;
  status: "active" | "acknowledged" | "resolved";
}

export default function AlertsList() {
  const [alerts, setAlerts] = useState<Alert[]>([
    {
      id: "1",
      title: "High Temperature",
      message: "Temperature exceeded threshold of 25°C",
      severity: "warning",
      metricValue: 27.5,
      unit: "°C",
      timestamp: "15 mins ago",
      status: "active",
    },
    {
      id: "2",
      title: "Critical CO2 Level",
      message: "CO2 concentration critically high",
      severity: "critical",
      metricValue: 1200,
      unit: "ppm",
      timestamp: "1 hour ago",
      status: "active",
    },
    {
      id: "3",
      title: "Low Humidity",
      message: "Humidity below optimal range",
      severity: "info",
      metricValue: 45,
      unit: "%",
      timestamp: "2 hours ago",
      status: "acknowledged",
    },
  ]);

  const acknowledgeAlert = (id: string) => {
    setAlerts(alerts.map(alert =>
      alert.id === id ? { ...alert, status: "acknowledged" as const } : alert
    ));
    console.log("Alert acknowledged:", id);
  };

  const resolveAlert = (id: string) => {
    setAlerts(alerts.map(alert =>
      alert.id === id ? { ...alert, status: "resolved" as const } : alert
    ));
    console.log("Alert resolved:", id);
  };

  const severityColors = {
    info: "bg-info/10 text-info border-info/20",
    warning: "bg-warning/10 text-warning border-warning/20",
    critical: "bg-error/10 text-error border-error/20",
  };

  const severityIcons = {
    info: Clock,
    warning: AlertTriangle,
    critical: XCircle,
  };

  return (
    <div className="min-h-screen bg-background">
      <header className="sticky top-0 z-10 bg-card border-b border-card-border px-4 py-3">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold" data-testid="text-page-title">Alerts</h1>
            <p className="text-sm text-muted-foreground">
              {alerts.filter(a => a.status === "active").length} active alerts
            </p>
          </div>
        </div>
      </header>

      <div className="p-4 space-y-3">
        {alerts.map((alert) => {
          const Icon = severityIcons[alert.severity];
          
          return (
            <Card
              key={alert.id}
              className={`p-4 ${alert.status === "resolved" ? "opacity-50" : ""}`}
              data-testid={`card-alert-${alert.id}`}
            >
              <div className="flex gap-3">
                <div className={`w-10 h-10 rounded-xl ${severityColors[alert.severity]} flex items-center justify-center flex-shrink-0`}>
                  <Icon className="w-5 h-5" />
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-start justify-between gap-2 mb-1">
                    <h3 className="font-semibold" data-testid={`text-alert-title-${alert.id}`}>{alert.title}</h3>
                    <Badge variant={alert.severity === "critical" ? "destructive" : "secondary"} className="flex-shrink-0">
                      {alert.severity}
                    </Badge>
                  </div>
                  <p className="text-sm text-muted-foreground mb-2">{alert.message}</p>
                  <div className="flex items-center gap-4 text-sm">
                    <span className="font-mono font-semibold">
                      {alert.metricValue} {alert.unit}
                    </span>
                    <span className="text-muted-foreground">{alert.timestamp}</span>
                  </div>
                  {alert.status === "active" && (
                    <div className="flex gap-2 mt-3">
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() => acknowledgeAlert(alert.id)}
                        data-testid={`button-acknowledge-${alert.id}`}
                      >
                        Acknowledge
                      </Button>
                      <Button
                        size="sm"
                        onClick={() => resolveAlert(alert.id)}
                        data-testid={`button-resolve-${alert.id}`}
                      >
                        <CheckCircle className="w-4 h-4 mr-1" />
                        Resolve
                      </Button>
                    </div>
                  )}
                  {alert.status === "acknowledged" && (
                    <div className="flex items-center gap-2 mt-3 text-sm text-muted-foreground">
                      <CheckCircle className="w-4 h-4" />
                      Acknowledged
                    </div>
                  )}
                  {alert.status === "resolved" && (
                    <div className="flex items-center gap-2 mt-3 text-sm text-success">
                      <CheckCircle className="w-4 h-4" />
                      Resolved
                    </div>
                  )}
                </div>
              </div>
            </Card>
          );
        })}
      </div>
    </div>
  );
}
