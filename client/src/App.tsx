import { Switch, Route } from "wouter";
import { queryClient } from "./lib/queryClient";
import { QueryClientProvider } from "@tanstack/react-query";
import { Toaster } from "@/components/ui/toaster";
import { TooltipProvider } from "@/components/ui/tooltip";
import { ThemeProvider } from "@/components/ThemeProvider";
import Login from "@/components/Login";
import MobileLayout from "@/components/MobileLayout";
import Dashboard from "@/components/Dashboard";
import DataEntryForm from "@/components/DataEntryForm";
import AlertsList from "@/components/AlertsList";
import HistoricalData from "@/components/HistoricalData";
import ProfileSettings from "@/components/ProfileSettings";
import NotFound from "@/pages/not-found";
import { useState } from "react";

function Router() {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [activeTab, setActiveTab] = useState("dashboard");

  const handleLogin = (email: string, password: string) => {
    console.log("User logged in:", email);
    setIsAuthenticated(true);
  };

  const handleBiometricLogin = () => {
    console.log("Biometric login successful");
    setIsAuthenticated(true);
  };

  const renderContent = () => {
    switch (activeTab) {
      case "dashboard":
        return <Dashboard />;
      case "history":
        return <HistoricalData />;
      case "add":
        return <DataEntryForm />;
      case "alerts":
        return <AlertsList />;
      case "profile":
        return <ProfileSettings />;
      default:
        return <Dashboard />;
    }
  };

  return (
    <Switch>
      <Route path="/">
        {!isAuthenticated ? (
          <Login onLogin={handleLogin} onBiometricLogin={handleBiometricLogin} />
        ) : (
          <MobileLayout activeTab={activeTab} onTabChange={setActiveTab}>
            {renderContent()}
          </MobileLayout>
        )}
      </Route>
      <Route component={NotFound} />
    </Switch>
  );
}

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <ThemeProvider>
        <TooltipProvider>
          <Toaster />
          <Router />
        </TooltipProvider>
      </ThemeProvider>
    </QueryClientProvider>
  );
}

export default App;
