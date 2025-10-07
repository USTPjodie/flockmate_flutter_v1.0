import Login from "../Login";
import { ThemeProvider } from "../ThemeProvider";

export default function LoginExample() {
  return (
    <ThemeProvider>
      <Login 
        onLogin={(email, password) => console.log("Login:", email)}
        onBiometricLogin={() => console.log("Biometric login")}
      />
    </ThemeProvider>
  );
}
