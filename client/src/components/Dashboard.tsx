import { Wifi, WifiOff, CloudOff, RefreshCw, Settings } from "lucide-react";
import { Button } from "@/components/ui/button";
import MetricCard from "./MetricCard";
import { useState } from "react";
import { useTheme } from "./ThemeProvider";
import { Moon, Sun as SunIcon } from "lucide-react";

export default function Dashboard() {
  const [isOnline] = useState(true);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const { theme, setTheme } = useTheme();

  const handleRefresh = () => {
    setIsRefreshing(true);
    console.log("Refreshing data...");
    setTimeout(() => setIsRefreshing(false), 1000);
  };

  const toggleTheme = () => {
    setTheme(theme === "dark" ? "light" : "dark");
  };

  const metrics = [
    { type: "temperature" as const, value: 22.5, unit: "°C", trend: 2.3, status: "optimal" as const, timestamp: "2 mins ago" },
    { type: "humidity" as const, value: 65, unit: "%", trend: -1.2, status: "warning" as const, timestamp: "2 mins ago" },
    { type: "co2" as const, value: 420, unit: "ppm", status: "optimal" as const, timestamp: "5 mins ago" },
    { type: "light" as const, value: 850, unit: "lux", trend: 5.1, status: "optimal" as const, timestamp: "1 min ago" },
    { type: "air_quality" as const, value: 95, unit: "AQI", status: "optimal" as const, timestamp: "3 mins ago" },
  ];

  return (
    <div className="min-h-screen bg-background">
      {!isOnline && (
        <div className="bg-warning/20 border-b border-warning/30 px-4 py-2 flex items-center gap-2">
          <CloudOff className="w-4 h-4 text-warning" />
          <span className="text-sm font-medium text-warning">Offline - data will sync when connected</span>
        </div>
      )}

      <header className="sticky top-0 z-10 bg-card border-b border-card-border px-4 py-3">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold" data-testid="text-page-title">Dashboard</h1>
            <p className="text-sm text-muted-foreground">Greenhouse A - North Field</p>
          </div>
          <div className="flex items-center gap-2">
            <Button
              size="icon"
              variant="ghost"
              onClick={toggleTheme}
              data-testid="button-theme-toggle"
            >
              {theme === "dark" ? <SunIcon className="w-5 h-5" /> : <Moon className="w-5 h-5" />}
            </Button>
            <div className="flex items-center gap-1 text-sm">
              {isOnline ? (
                <Wifi className="w-4 h-4 text-success" data-testid="icon-online" />
              ) : (
                <WifiOff className="w-4 h-4 text-muted-foreground" data-testid="icon-offline" />
              )}
            </div>
            <Button
              size="icon"
              variant="ghost"
              onClick={handleRefresh}
              disabled={isRefreshing}
              data-testid="button-refresh"
            >
              <RefreshCw className={`w-5 h-5 ${isRefreshing ? "animate-spin" : ""}`} />
            </Button>
          </div>
        </div>
      </header>

      <div className="p-4">
        <div className="grid grid-cols-2 gap-4">
          {metrics.map((metric, index) => (
            <MetricCard key={index} {...metric} />
          ))}
        </div>

        <div className="mt-6 p-4 bg-muted/50 rounded-xl">
          <h3 className="text-sm font-semibold mb-2">Quick Stats</h3>
          <div className="grid grid-cols-2 gap-4 text-sm">
            <div>
              <div className="text-muted-foreground">Readings Today</div>
              <div className="text-2xl font-bold font-mono">124</div>
            </div>
            <div>
              <div className="text-muted-foreground">Active Alerts</div>
              <div className="text-2xl font-bold font-mono text-warning">2</div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
