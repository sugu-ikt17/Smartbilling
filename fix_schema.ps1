$content = @"
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

enum Role {
  OWNER
  ADMIN
  MEMBER
}

enum InvoiceStatus {
  DRAFT
  PENDING
  PAID
  OVERDUE
  VOID
}

enum PaymentStatus {
  PENDING
  SUCCEEDED
  FAILED
  REFUNDED
}

enum PaymentProvider {
  STRIPE
  RAZORPAY
  MANUAL
}

enum ExpenseStatus {
  PAID
  PENDING
  OVERDUE
}

model User {
  id            String    @id @default(cuid())
  name          String?
  email         String    @unique
  emailVerified DateTime?
  passwordHash  String?
  image         String?
  role          Role      @default(OWNER)
  createdAt     DateTime  @default(now())
  updatedAt     DateTime  @updatedAt

  businesses BusinessMember[]
  accounts   Account[]
  sessions   Session[]
}

model Business {
  id           String   @id @default(cuid())
  name         String
  gstVatNumber String?
  region       String
  currency     String
  createdAt    DateTime @default(now())
  updatedAt    DateTime @updatedAt

  members      BusinessMember[]
  clients      Client[]
  invoices     Invoice[]
  payments     Payment[]
  expenses     Expense[]
  taxRules     TaxRule[]
  counters     Counter[]
  reminderLogs ReminderLog[]
}

model BusinessMember {
  id         String @id @default(cuid())
  businessId String
  userId     String
  role       Role   @default(MEMBER)

  business Business @relation(fields: [businessId], references: [id])
  user     User     @relation(fields: [userId], references: [id])

  @@unique([businessId, userId])
}

model Client {
  id         String   @id @default(cuid())
  businessId String
  name       String
  email      String?
  phone      String?
  address    String?
  createdAt  DateTime @default(now())

  business Business  @relation(fields: [businessId], references: [id])
  invoices Invoice[]
}

model Invoice {
  id         String        @id @default(cuid())
  businessId String
  clientId   String
  number     String
  status     InvoiceStatus @default(DRAFT)

  issueDate DateTime @default(now())
  dueDate   DateTime
  notes     String?

  subtotal Decimal @db.Decimal(12, 2)
  taxTotal Decimal @db.Decimal(12, 2)
  total    Decimal @db.Decimal(12, 2)

  currency String
  region   String

  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  business     Business      @relation(fields: [businessId], references: [id])
  client       Client        @relation(fields: [clientId], references: [id])
  items        InvoiceItem[]
  payments     Payment[]
  reminderLogs ReminderLog[]

  @@unique([businessId, number])
  @@index([businessId, status, dueDate])
}

model InvoiceItem {
  id          String  @id @default(cuid())
  invoiceId   String
  description String
  quantity    Int
  unitPrice   Decimal @db.Decimal(12, 2)
  taxRate     Decimal @db.Decimal(5, 2)
  lineTotal   Decimal @db.Decimal(12, 2)

  invoice Invoice @relation(fields: [invoiceId], references: [id])
}

model Payment {
  id          String          @id @default(cuid())
  businessId  String
  invoiceId   String?
  provider    PaymentProvider
  status      PaymentStatus   @default(PENDING)
  amount      Decimal         @db.Decimal(12, 2)
  currency    String
  providerRef String?
  paidAt      DateTime?
  createdAt   DateTime        @default(now())

  business Business @relation(fields: [businessId], references: [id])
  invoice  Invoice? @relation(fields: [invoiceId], references: [id])

  @@index([businessId, status, createdAt])
}

model Expense {
  id          String        @id @default(cuid())
  businessId  String
  vendor      String
  category    String
  amount      Decimal       @db.Decimal(12, 2)
  currency    String
  status      ExpenseStatus @default(PAID)
  expenseDate DateTime
  receiptUrl  String?
  notes       String?
  createdAt   DateTime      @default(now())

  business Business @relation(fields: [businessId], references: [id])
}

model TaxRule {
  id         String  @id @default(cuid())
  businessId String
  region     String
  name       String
  rate       Decimal @db.Decimal(5, 2)
  active     Boolean @default(true)

  business Business @relation(fields: [businessId], references: [id])

  @@index([businessId, region, active])
}

model Counter {
  id         String @id @default(cuid())
  businessId String
  key        String
  value      Int    @default(0)

  business Business @relation(fields: [businessId], references: [id])

  @@unique([businessId, key])
}

model ReminderLog {
  id         String   @id @default(cuid())
  businessId String
  invoiceId  String
  stage      String
  channel    String
  sentTo     String
  sentAt     DateTime @default(now())

  business Business @relation(fields: [businessId], references: [id], onDelete: Cascade)
  invoice  Invoice  @relation(fields: [invoiceId], references: [id], onDelete: Cascade)

  @@unique([invoiceId, stage, channel])
  @@index([businessId, invoiceId, sentAt])
}

model Account {
  id                String  @id @default(cuid())
  userId            String
  type              String
  provider          String
  providerAccountId String
  refresh_token     String?
  access_token      String?
  expires_at        Int?
  token_type        String?
  scope             String?
  id_token          String?
  session_state     String?

  user User @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([provider, providerAccountId])
}

model Session {
  id           String   @id @default(cuid())
  sessionToken String   @unique
  userId       String
  expires      DateTime

  user User @relation(fields: [userId], references: [id], onDelete: Cascade)
}

model VerificationToken {
  identifier String
  token      String   @unique
  expires    DateTime

  @@unique([identifier, token])
}
"@
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText("c:\Users\sugantharajan\OneDrive\Desktop\billing\prisma\schema.prisma", $content, $utf8NoBom)
