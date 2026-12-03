-- Employees can now have several approving managers (many-to-many).
PRAGMA defer_foreign_keys=ON;
PRAGMA foreign_keys=OFF;

-- CreateTable
CREATE TABLE "ManagerAssignment" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "employeeId" INTEGER NOT NULL,
    "managerId" INTEGER NOT NULL,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ManagerAssignment_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES "User" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "ManagerAssignment_managerId_fkey" FOREIGN KEY ("managerId") REFERENCES "User" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- Keep the existing single assignment as the first row of the new table.
INSERT INTO "ManagerAssignment" ("employeeId", "managerId", "createdAt")
SELECT "id", "managerId", CURRENT_TIMESTAMP FROM "User" WHERE "managerId" IS NOT NULL;

-- CreateIndex
CREATE UNIQUE INDEX "ManagerAssignment_employeeId_managerId_key" ON "ManagerAssignment"("employeeId", "managerId");
CREATE INDEX "ManagerAssignment_managerId_idx" ON "ManagerAssignment"("managerId");

-- RedefineTable: drop User.managerId
CREATE TABLE "new_User" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "username" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "fullName" TEXT NOT NULL,
    "role" TEXT NOT NULL,
    "employeeCode" TEXT,
    "departmentId" INTEGER,
    "jobTitle" TEXT,
    "phone" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "mustChangePassword" BOOLEAN NOT NULL DEFAULT true,
    "failedLoginCount" INTEGER NOT NULL DEFAULT 0,
    "lockedUntil" DATETIME,
    "lastLoginAt" DATETIME,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "User_departmentId_fkey" FOREIGN KEY ("departmentId") REFERENCES "Department" ("id") ON DELETE SET NULL ON UPDATE CASCADE
);
INSERT INTO "new_User" ("id", "username", "passwordHash", "fullName", "role", "employeeCode", "departmentId", "jobTitle", "phone", "isActive", "mustChangePassword", "failedLoginCount", "lockedUntil", "lastLoginAt", "createdAt", "updatedAt")
SELECT "id", "username", "passwordHash", "fullName", "role", "employeeCode", "departmentId", "jobTitle", "phone", "isActive", "mustChangePassword", "failedLoginCount", "lockedUntil", "lastLoginAt", "createdAt", "updatedAt" FROM "User";
DROP TABLE "User";
ALTER TABLE "new_User" RENAME TO "User";
CREATE UNIQUE INDEX "User_username_key" ON "User"("username");
CREATE UNIQUE INDEX "User_employeeCode_key" ON "User"("employeeCode");
CREATE INDEX "User_role_isActive_idx" ON "User"("role", "isActive");
CREATE INDEX "User_departmentId_idx" ON "User"("departmentId");

PRAGMA foreign_key_check;
PRAGMA foreign_keys=ON;
PRAGMA defer_foreign_keys=OFF;
