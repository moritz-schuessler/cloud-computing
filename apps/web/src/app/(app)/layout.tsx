import AppShell from "./_components/app-shell";

const AppLayout = ({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) => {
  return <AppShell>{children}</AppShell>;
};

export default AppLayout;
