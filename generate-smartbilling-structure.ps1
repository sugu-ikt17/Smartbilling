param(
  [switch]$Force
)

# Run from your project root (the folder that contains src/, prisma/, package.json)
$Root = (Get-Location).Path

$Files = @(
  "src/app/(marketing)/page.tsx",
  "src/app/(marketing)/layout.tsx",

  "src/app/(auth)/login/page.tsx",
  "src/app/(auth)/signup/page.tsx",

  "src/app/(app)/layout.tsx",
  "src/app/(app)/dashboard/page.tsx",
  "src/app/(app)/invoices/page.tsx",
  "src/app/(app)/invoices/new/page.tsx",
  "src/app/(app)/payments/page.tsx",
  "src/app/(app)/recovery/page.tsx",
  "src/app/(app)/expenses/page.tsx",
  "src/app/(app)/gst/page.tsx",
  "src/app/(app)/reports/page.tsx",

  "src/app/api/auth/[...nextauth]/route.ts",

  "src/app/api/v1/clients/route.ts",
  "src/app/api/v1/invoices/route.ts",
  "src/app/api/v1/invoices/[id]/route.ts",
  "src/app/api/v1/invoices/[id]/pdf/route.ts",
  "src/app/api/v1/payments/route.ts",
  "src/app/api/v1/expenses/route.ts",
  "src/app/api/v1/reports/route.ts",

  "src/app/api/cron/reminders/route.ts",

  "src/components/marketing/Navbar.tsx",
  "src/components/marketing/Footer.tsx",

  "src/components/ui/Button.tsx",
  "src/components/ui/Badge.tsx",
  "src/components/ui/Card.tsx",
  "src/components/ui/DataTable.tsx",

  "src/components/app/Sidebar.tsx",
  "src/components/app/Topbar.tsx",
  "src/components/app/StatCard.tsx",

  "src/components/charts/RevenueLine.tsx",
  "src/components/charts/InflowOutflowBars.tsx",

  "src/lib/auth.ts",
  "src/lib/prisma.ts",
  "src/lib/validators.ts",
  "src/lib/invoice-number.ts",
  "src/lib/tax.ts",
  "src/lib/pdf.ts",
  "src/lib/reminders.ts",
  "src/lib/mail.ts",

  "prisma/schema.prisma",
  "prisma/seed.ts"
)

function To-OsPath([string]$Rel) {
  return Join-Path $Root ($Rel -replace "/", "\")
}

function Ensure-Dir([string]$DirPath) {
  if (-not (Test-Path $DirPath)) {
    New-Item -ItemType Directory -Path $DirPath -Force | Out-Null
  }
}

function Get-Placeholder([string]$Rel) {
  if ($Rel -match "page\.tsx$") {
@"
export default function Page() {
  return (
    <div style={{ padding: 24 }}>
      <h1 style={{ fontWeight: 800 }}>Placeholder</h1>
      <p style={{ color: "#64748b" }}>${Rel}</p>
    </div>
  );
}
"@
  }
  elseif ($Rel -match "layout\.tsx$") {
@"
export default function Layout({ children }: { children: React.ReactNode }) {
  return <>{children}</>;
}
"@
  }
  elseif ($Rel -match "route\.ts$") {
@"
import { NextResponse } from "next/server";

export async function GET() {
  return NextResponse.json({ ok: true, route: "${Rel}" });
}

export async function POST() {
  return NextResponse.json({ ok: true, route: "${Rel}" });
}
"@
  }
  elseif ($Rel -match "^src/components/") {
@"
export default function Component() {
  return null;
}
"@
  }
  elseif ($Rel -match "^src/lib/") {
@"
// ${Rel}
// Placeholder module. Paste your real implementation here.
export {};
"@
  }
  elseif ($Rel -ieq "prisma/schema.prisma") {
@"
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Placeholder {
  id String @id @default(cuid())
}
"@
  }
  elseif ($Rel -ieq "prisma/seed.ts") {
@"
export {};
// Placeholder seed. Replace with your real prisma seed script.
"@
  }
  else {
@"
// ${Rel}
// Placeholder
"@
  }
}

Write-Host "Generating SmartBilling structure in: $Root"
Write-Host "Force overwrite: $Force"
Write-Host ""

foreach ($rel in $Files) {
  $path = To-OsPath $rel
  $dir  = Split-Path $path -Parent

  Ensure-Dir $dir

  $exists = Test-Path $path
  if ($exists -and -not $Force) {
    Write-Host "SKIP (exists): $rel"
    continue
  }

  $content = Get-Placeholder $rel
  Set-Content -Path $path -Value $content -Encoding UTF8
  Write-Host "CREATE: $rel"
}

Write-Host ""
Write-Host "Done."