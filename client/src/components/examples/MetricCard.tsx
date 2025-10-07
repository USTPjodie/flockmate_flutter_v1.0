import MetricCard from "../MetricCard";

export default function MetricCardExample() {
  return (
    <div className="grid grid-cols-2 gap-4 p-4 bg-background">
      <MetricCard
        type="temperature"
        value={22.5}
        unit="°C"
        trend={2.3}
        status="optimal"
        timestamp="2 mins ago"
      />
      <MetricCard
        type="humidity"
        value={65}
        unit="%"
        trend={-1.2}
        status="warning"
        timestamp="2 mins ago"
      />
      <MetricCard
        type="co2"
        value={420}
        unit="ppm"
        status="optimal"
        timestamp="5 mins ago"
      />
      <MetricCard
        type="light"
        value={850}
        unit="lux"
        trend={5.1}
        status="optimal"
        timestamp="1 min ago"
      />
    </div>
  );
}
