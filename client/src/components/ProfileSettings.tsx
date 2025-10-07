import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Badge } from "@/components/ui/badge";
import { Switch } from "@/components/ui/switch";
import { Label } from "@/components/ui/label";
import {
  ChevronRight,
  User,
  Bell,
  Globe,
  Moon,
  Database,
  LogOut,
  Settings,
} from "lucide-react";
import { useState } from "react";
import { useTheme } from "./ThemeProvider";

export default function ProfileSettings() {
  const [pushEnabled, setPushEnabled] = useState(true);
  const [autoSync, setAutoSync] = useState(true);
  const { theme, setTheme } = useTheme();

  const toggleDarkMode = () => {
    setTheme(theme === "dark" ? "light" : "dark");
  };

  return (
    <div className="min-h-screen bg-background">
      <header className="sticky top-0 z-10 bg-card border-b border-card-border px-4 py-3">
        <h1 className="text-2xl font-bold" data-testid="text-page-title">Profile</h1>
      </header>

      <div className="p-4 space-y-6">
        <Card className="p-6">
          <div className="flex items-center gap-4">
            <Avatar className="w-16 h-16">
              <AvatarImage src="" />
              <AvatarFallback className="text-lg bg-primary text-primary-foreground">
                JD
              </AvatarFallback>
            </Avatar>
            <div className="flex-1">
              <h2 className="text-xl font-bold" data-testid="text-user-name">John Doe</h2>
              <p className="text-sm text-muted-foreground">john.doe@greenhouse.com</p>
              <Badge variant="secondary" className="mt-2">
                Technician
              </Badge>
            </div>
            <Button variant="ghost" size="icon" data-testid="button-edit-profile">
              <Settings className="w-5 h-5" />
            </Button>
          </div>
        </Card>

        <div className="space-y-2">
          <h3 className="text-sm font-semibold text-muted-foreground px-2">ACCOUNT</h3>
          <Card className="divide-y divide-border">
            <button className="flex items-center justify-between w-full p-4 hover-elevate" data-testid="button-personal-info">
              <div className="flex items-center gap-3">
                <User className="w-5 h-5 text-muted-foreground" />
                <span>Personal Information</span>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
            <button className="flex items-center justify-between w-full p-4 hover-elevate" data-testid="button-sites">
              <div className="flex items-center gap-3">
                <Globe className="w-5 h-5 text-muted-foreground" />
                <span>My Sites</span>
              </div>
              <ChevronRight className="w-5 h-5 text-muted-foreground" />
            </button>
          </Card>
        </div>

        <div className="space-y-2">
          <h3 className="text-sm font-semibold text-muted-foreground px-2">PREFERENCES</h3>
          <Card className="divide-y divide-border">
            <div className="flex items-center justify-between p-4">
              <div className="flex items-center gap-3">
                <Moon className="w-5 h-5 text-muted-foreground" />
                <Label htmlFor="dark-mode">Dark Mode</Label>
              </div>
              <Switch
                id="dark-mode"
                checked={theme === "dark"}
                onCheckedChange={toggleDarkMode}
                data-testid="switch-dark-mode"
              />
            </div>
            <div className="flex items-center justify-between p-4">
              <div className="flex items-center gap-3">
                <Bell className="w-5 h-5 text-muted-foreground" />
                <Label htmlFor="push-notifications">Push Notifications</Label>
              </div>
              <Switch
                id="push-notifications"
                checked={pushEnabled}
                onCheckedChange={setPushEnabled}
                data-testid="switch-notifications"
              />
            </div>
            <div className="flex items-center justify-between p-4">
              <div className="flex items-center gap-3">
                <Database className="w-5 h-5 text-muted-foreground" />
                <Label htmlFor="auto-sync">Auto Sync</Label>
              </div>
              <Switch
                id="auto-sync"
                checked={autoSync}
                onCheckedChange={setAutoSync}
                data-testid="switch-auto-sync"
              />
            </div>
          </Card>
        </div>

        <div className="space-y-2">
          <h3 className="text-sm font-semibold text-muted-foreground px-2">DATA</h3>
          <Card>
            <div className="p-4 space-y-3">
              <div className="flex justify-between text-sm">
                <span className="text-muted-foreground">Cached Data</span>
                <span className="font-semibold">2.4 MB</span>
              </div>
              <div className="flex justify-between text-sm">
                <span className="text-muted-foreground">Pending Sync</span>
                <span className="font-semibold">0 items</span>
              </div>
              <Button variant="outline" className="w-full" data-testid="button-clear-cache">
                Clear Cache
              </Button>
            </div>
          </Card>
        </div>

        <Button variant="destructive" className="w-full h-14" data-testid="button-logout">
          <LogOut className="w-5 h-5 mr-2" />
          Sign Out
        </Button>
      </div>
    </div>
  );
}
