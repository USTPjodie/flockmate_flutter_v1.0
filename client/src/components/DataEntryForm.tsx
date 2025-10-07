import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Camera, MapPin, QrCode, X } from "lucide-react";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

export default function DataEntryForm() {
  const [metricType, setMetricType] = useState("");
  const [value, setValue] = useState("");
  const [notes, setNotes] = useState("");
  const [hasLocation, setHasLocation] = useState(false);
  const [hasPhoto, setHasPhoto] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    console.log("Submitting:", { metricType, value, notes, hasLocation, hasPhoto });
  };

  const capturePhoto = () => {
    setHasPhoto(true);
    console.log("Camera opened");
  };

  const getLocation = () => {
    setHasLocation(true);
    console.log("GPS location captured");
  };

  const scanCode = () => {
    console.log("Barcode scanner opened");
  };

  return (
    <div className="min-h-screen bg-background">
      <header className="sticky top-0 z-10 bg-card border-b border-card-border px-4 py-3">
        <div className="flex items-center justify-between">
          <h1 className="text-2xl font-bold" data-testid="text-page-title">New Reading</h1>
          <Button variant="ghost" size="icon" data-testid="button-close">
            <X className="w-5 h-5" />
          </Button>
        </div>
      </header>

      <form onSubmit={handleSubmit} className="p-4 space-y-6">
        <div className="space-y-2">
          <Label htmlFor="metric-type">Metric Type</Label>
          <Select value={metricType} onValueChange={setMetricType}>
            <SelectTrigger id="metric-type" data-testid="select-metric-type">
              <SelectValue placeholder="Select metric type" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="temperature">Temperature</SelectItem>
              <SelectItem value="humidity">Humidity</SelectItem>
              <SelectItem value="co2">CO2 Concentration</SelectItem>
              <SelectItem value="light">Light Intensity</SelectItem>
              <SelectItem value="air_quality">Air Quality</SelectItem>
            </SelectContent>
          </Select>
        </div>

        <div className="space-y-2">
          <Label htmlFor="value">Value</Label>
          <Input
            id="value"
            type="number"
            step="0.01"
            placeholder="Enter measurement"
            value={value}
            onChange={(e) => setValue(e.target.value)}
            className="text-lg h-14"
            data-testid="input-value"
          />
          <p className="text-sm text-muted-foreground">
            {metricType === "temperature" && "Unit: °C"}
            {metricType === "humidity" && "Unit: %"}
            {metricType === "co2" && "Unit: ppm"}
            {metricType === "light" && "Unit: lux"}
            {metricType === "air_quality" && "Unit: AQI"}
          </p>
        </div>

        <div className="space-y-2">
          <Label htmlFor="notes">Notes (Optional)</Label>
          <Textarea
            id="notes"
            placeholder="Add any observations..."
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            rows={3}
            data-testid="input-notes"
          />
        </div>

        <div className="grid grid-cols-3 gap-3">
          <Button
            type="button"
            variant="outline"
            className="flex flex-col h-20 gap-1"
            onClick={capturePhoto}
            data-testid="button-camera"
          >
            <Camera className="w-5 h-5" />
            <span className="text-xs">
              {hasPhoto ? "Photo Added" : "Photo"}
            </span>
          </Button>
          <Button
            type="button"
            variant="outline"
            className="flex flex-col h-20 gap-1"
            onClick={getLocation}
            data-testid="button-location"
          >
            <MapPin className={`w-5 h-5 ${hasLocation ? "text-success" : ""}`} />
            <span className="text-xs">
              {hasLocation ? "Located" : "Location"}
            </span>
          </Button>
          <Button
            type="button"
            variant="outline"
            className="flex flex-col h-20 gap-1"
            onClick={scanCode}
            data-testid="button-scan"
          >
            <QrCode className="w-5 h-5" />
            <span className="text-xs">Scan</span>
          </Button>
        </div>

        <div className="fixed bottom-16 left-0 right-0 p-4 bg-background border-t border-border">
          <div className="flex gap-3">
            <Button
              type="button"
              variant="outline"
              className="flex-1 h-14"
              data-testid="button-cancel"
            >
              Cancel
            </Button>
            <Button
              type="submit"
              className="flex-1 h-14"
              disabled={!metricType || !value}
              data-testid="button-submit"
            >
              Save Reading
            </Button>
          </div>
        </div>
      </form>
    </div>
  );
}
