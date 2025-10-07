import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Leaf, Fingerprint, Eye, EyeOff } from "lucide-react";
import { Card } from "@/components/ui/card";

interface LoginProps {
  onLogin?: (email: string, password: string) => void;
  onBiometricLogin?: () => void;
}

export default function Login({ onLogin, onBiometricLogin }: LoginProps) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    console.log("Login attempt:", { email, password: "***" });
    
    // Simulate login
    setTimeout(() => {
      setIsLoading(false);
      onLogin?.(email, password);
    }, 1000);
  };

  const handleBiometric = () => {
    console.log("Biometric authentication requested");
    onBiometricLogin?.();
  };

  return (
    <div className="min-h-screen bg-background flex flex-col">
      <div className="flex-1 flex flex-col justify-center px-6 py-12">
        <div className="mb-8 text-center">
          <div className="inline-flex items-center justify-center w-16 h-16 rounded-2xl bg-primary/10 mb-4">
            <Leaf className="w-8 h-8 text-primary" />
          </div>
          <h1 className="text-3xl font-bold mb-2" data-testid="text-app-title">
            EnviroMonitor
          </h1>
          <p className="text-muted-foreground">
            Environmental monitoring on-the-go
          </p>
        </div>

        <Card className="p-6">
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="email">Email</Label>
              <Input
                id="email"
                type="email"
                placeholder="your.email@company.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="h-12"
                required
                autoComplete="email"
                data-testid="input-email"
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="password">Password</Label>
              <div className="relative">
                <Input
                  id="password"
                  type={showPassword ? "text" : "password"}
                  placeholder="Enter your password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="h-12 pr-12"
                  required
                  autoComplete="current-password"
                  data-testid="input-password"
                />
                <Button
                  type="button"
                  variant="ghost"
                  size="icon"
                  className="absolute right-1 top-1 h-10 w-10"
                  onClick={() => setShowPassword(!showPassword)}
                  data-testid="button-toggle-password"
                >
                  {showPassword ? (
                    <EyeOff className="w-5 h-5" />
                  ) : (
                    <Eye className="w-5 h-5" />
                  )}
                </Button>
              </div>
            </div>

            <Button
              type="submit"
              className="w-full h-12"
              disabled={isLoading || !email || !password}
              data-testid="button-login"
            >
              {isLoading ? "Signing in..." : "Sign In"}
            </Button>
          </form>

          <div className="relative my-6">
            <div className="absolute inset-0 flex items-center">
              <div className="w-full border-t border-border"></div>
            </div>
            <div className="relative flex justify-center text-sm">
              <span className="bg-card px-2 text-muted-foreground">
                Or continue with
              </span>
            </div>
          </div>

          <Button
            type="button"
            variant="outline"
            className="w-full h-12"
            onClick={handleBiometric}
            data-testid="button-biometric"
          >
            <Fingerprint className="w-5 h-5 mr-2" />
            Face ID / Fingerprint
          </Button>
        </Card>

        <div className="mt-6 text-center">
          <button
            type="button"
            className="text-sm text-primary hover-elevate px-3 py-2 rounded-md"
            onClick={() => console.log("Forgot password")}
            data-testid="button-forgot-password"
          >
            Forgot your password?
          </button>
        </div>
      </div>

      <div className="p-6 text-center text-sm text-muted-foreground">
        <p>By signing in, you agree to our Terms of Service</p>
      </div>
    </div>
  );
}
