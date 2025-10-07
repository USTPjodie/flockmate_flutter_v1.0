import { Switch, Route } from "wouter";
import { queryClient } from "./lib/queryClient";
import { QueryClientProvider } from "@tanstack/react-query";
import { Toaster } from "@/components/ui/toaster";
import { AuthProvider, useAuth } from "@/contexts/AuthContext";
import Login from "@/components/Login";
import Home from "@/pages/Home";
import Cycles from "@/pages/Cycles";
import CycleDetail from "@/pages/CycleDetail";
import Account from "@/pages/Account";
import BottomNav from "@/components/BottomNav";
import { Loader2 } from "lucide-react";

function AuthenticatedApp() {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-background">
        <Loader2 className="h-8 w-8 animate-spin text-primary" />
      </div>
    );
  }

  if (!user) {
    return <Login />;
  }

  return (
    <>
      <Switch>
        <Route path="/" component={Home} />
        <Route path="/cycles" component={Cycles} />
        <Route path="/cycles/:id" component={CycleDetail} />
        <Route path="/account" component={Account} />
      </Switch>
      <BottomNav />
    </>
  );
}

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <AuthenticatedApp />
        <Toaster />
      </AuthProvider>
    </QueryClientProvider>
  );
}
