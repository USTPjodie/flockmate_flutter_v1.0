import MobileLayout from "../MobileLayout";

export default function MobileLayoutExample() {
  return (
    <MobileLayout>
      <div className="p-4">
        <h1 className="text-2xl font-bold">Content Area</h1>
        <p className="text-muted-foreground mt-2">This is where page content goes</p>
      </div>
    </MobileLayout>
  );
}
