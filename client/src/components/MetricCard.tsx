import { Card } from "@/components/ui/card";
import { TrendingUp, TrendingDown, Thermometer, Droplets, Wind, Sun, Activity } from "lucide-react";
import { LucideIcon } from "lucide-react";

interface MetricCardProps {
  type: "temperature" | "humidity" | "co2" | "light" | "air_quality";
  value: number;
  unit: string;
  trend?: number;
  status: "optimal" | "warning" | "critical";
  timestamp?: string;
}

const iconMap: Record<string, LucideIcon> = {
  temperature: Thermometer,
  humidity: Droplets,
  co2: Wind,
  light: Sun,
  air_quality: Activity,
};

const statusColors = {
  optimal: "bg-optimal/10 text-optimal",
  warning: "bg-warning/10 text-warning",
  critical: "bg-error/10 text-error",
};

export default function MetricCard({ type, value, unit, trend, status, timestamp }: MetricCardProps) {
  const Icon = iconMap[type];
  const label = type.replace(/_/g, " ").replace(/\b\w/g, (l) => l.toUpperCase());

  return (
    <Card className="p-4 h-40 flex flex-col justify-between hover-elevate">
      <div className="flex items-start justify-between">
        <div className={`w-10 h-10 rounded-xl ${statusColors[status]} flex items-center justify-center`}>
          <Icon className="w-5 h-5" data-testid={`icon-metric-${type}`} />
        </div>
        {trend !== undefined && (
          <div className="flex items-center gap-1 text-sm">
            {trend > 0 ? (
              <TrendingUp className="w-4 h-4 text-success" data-testid="icon-trend-up" />
            ) : (
              <TrendingDown className="w-4 h-4 text-error" data-testid="icon-trend-down" />
            )}
            <span className={trend > 0 ? "text-success" : "text-error"}>
              {Math.abs(trend)}%
            </span>
          </div>
        )}
      </div>

      <div>
        <div className="font-mono text-4xl font-bold mb-1" data-testid={`text-metric-value-${type}`}>
          {value}
          <span className="text-lg ml-1 text-muted-foreground">{unit}</span>
        </div>
        <div className="text-sm font-semibold text-foreground">{label}</div>
        {timestamp && (
          <div className="text-xs text-muted-foreground mt-1" data-testid="text-timestamp">
            {timestamp}
          </div>
        )}
      </div>
    </Card>
  );
}
