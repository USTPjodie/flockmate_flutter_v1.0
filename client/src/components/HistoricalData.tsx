import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Calendar, Download, Filter } from "lucide-react";
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from "recharts";
import { useState } from "react";

export default function HistoricalData() {
  const [selectedPeriod, setSelectedPeriod] = useState("7d");

  const chartData = [
    { time: "Mon", temperature: 22, humidity: 65, co2: 420 },
    { time: "Tue", temperature: 23, humidity: 62, co2: 435 },
    { time: "Wed", temperature: 21, humidity: 68, co2: 410 },
    { time: "Thu", temperature: 24, humidity: 60, co2: 450 },
    { time: "Fri", temperature: 22.5, humidity: 65, co2: 425 },
    { time: "Sat", temperature: 23, humidity: 63, co2: 430 },
    { time: "Sun", temperature: 22, humidity: 66, co2: 415 },
  ];

  const periods = [
    { id: "24h", label: "24h" },
    { id: "7d", label: "7d" },
    { id: "30d", label: "30d" },
  ];

  return (
    <div className="min-h-screen bg-background">
      <header className="sticky top-0 z-10 bg-card border-b border-card-border px-4 py-3">
        <div className="flex items-center justify-between">
          <h1 className="text-2xl font-bold" data-testid="text-page-title">History</h1>
          <div className="flex gap-2">
            <Button size="icon" variant="ghost" data-testid="button-filter">
              <Filter className="w-5 h-5" />
            </Button>
            <Button size="icon" variant="ghost" data-testid="button-calendar">
              <Calendar className="w-5 h-5" />
            </Button>
          </div>
        </div>
      </header>

      <div className="p-4 space-y-4">
        <div className="flex gap-2">
          {periods.map((period) => (
            <Button
              key={period.id}
              variant={selectedPeriod === period.id ? "default" : "outline"}
              size="sm"
              onClick={() => setSelectedPeriod(period.id)}
              data-testid={`button-period-${period.id}`}
            >
              {period.label}
            </Button>
          ))}
        </div>

        <Card className="p-4">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold">Temperature Trend</h3>
            <span className="text-sm text-muted-foreground">Last 7 days</span>
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <LineChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
              <XAxis 
                dataKey="time" 
                stroke="hsl(var(--muted-foreground))"
                style={{ fontSize: '12px' }}
              />
              <YAxis 
                stroke="hsl(var(--muted-foreground))"
                style={{ fontSize: '12px' }}
              />
              <Tooltip 
                contentStyle={{
                  backgroundColor: 'hsl(var(--card))',
                  border: '1px solid hsl(var(--border))',
                  borderRadius: '6px',
                }}
              />
              <Line 
                type="monotone" 
                dataKey="temperature" 
                stroke="hsl(var(--chart-1))" 
                strokeWidth={2}
                dot={{ fill: 'hsl(var(--chart-1))', r: 4 }}
              />
            </LineChart>
          </ResponsiveContainer>
        </Card>

        <Card className="p-4">
          <div className="flex items-center justify-between mb-4">
            <h3 className="font-semibold">Humidity Trend</h3>
            <span className="text-sm text-muted-foreground">Last 7 days</span>
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <LineChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
              <XAxis 
                dataKey="time" 
                stroke="hsl(var(--muted-foreground))"
                style={{ fontSize: '12px' }}
              />
              <YAxis 
                stroke="hsl(var(--muted-foreground))"
                style={{ fontSize: '12px' }}
              />
              <Tooltip 
                contentStyle={{
                  backgroundColor: 'hsl(var(--card))',
                  border: '1px solid hsl(var(--border))',
                  borderRadius: '6px',
                }}
              />
              <Line 
                type="monotone" 
                dataKey="humidity" 
                stroke="hsl(var(--chart-2))" 
                strokeWidth={2}
                dot={{ fill: 'hsl(var(--chart-2))', r: 4 }}
              />
            </LineChart>
          </ResponsiveContainer>
        </Card>

        <Button variant="outline" className="w-full h-14" data-testid="button-export">
          <Download className="w-5 h-5 mr-2" />
          Export Data
        </Button>
      </div>
    </div>
  );
}
