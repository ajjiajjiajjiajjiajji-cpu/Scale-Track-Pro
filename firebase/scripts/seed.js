const admin = require("firebase-admin");

// Must set FIREBASE_AUTH_EMULATOR_HOST and FIRESTORE_EMULATOR_HOST before running
admin.initializeApp({
    projectId: "demo-weighing-machine",
});

const db = admin.firestore();
const auth = admin.auth();

async function seed() {
    console.log("Seeding started...");

    // 1. Branches
    const b1 = db.collection("branches").doc("B1");
    await b1.set({ name: "Downtown Branch", active: true, createdAt: new Date() });

    const b2 = db.collection("branches").doc("B2");
    await b2.set({ name: "Northside Branch", active: true, createdAt: new Date() });

    // 2. Users (Auth + Firestore)
    const users = [
        { email: "super@test.com", password: "password", role: "SUPER_ADMIN", branches: ["B1", "B2"] },
        { email: "admin@b1.com", password: "password", role: "BRANCH_ADMIN", branches: ["B1"] },
        { email: "sales@b1.com", password: "password", role: "SALES", branches: ["B1"] },
        { email: "service@b1.com", password: "password", role: "SERVICE", branches: ["B1"] },
        { email: "viewer@b2.com", password: "password", role: "VIEWER", branches: ["B2"] },
    ];

    for (const u of users) {
        try {
            const userRecord = await auth.createUser({
                email: u.email,
                password: u.password,
                displayName: u.role,
            });

            await db.collection("users").doc(userRecord.uid).set({
                email: u.email,
                displayName: u.role,
                role: u.role,
                branchIds: u.branches,
                active: true,
                createdAt: new Date(),
            });
            console.log(`Created user: ${u.email}`);
        } catch (e) {
            console.error(`Skipping ${u.email}: already exists or error. ${e.message}`);
        }
    }

    // 3. Customers
    const c1 = db.collection("customers").doc("C1");
    await c1.set({
        branchId: "B1",
        customerName: "Acme Corp",
        companyName: "Acme",
        whatsappNumberRaw: "+1 555 123 4567",
        createdBy: "seed",
        createdAt: new Date(),
    });

    const c2 = db.collection("customers").doc("C2");
    await c2.set({
        branchId: "B2",
        customerName: "Globex",
        whatsappNumberRaw: "9876543210",
        createdBy: "seed",
        createdAt: new Date(),
    });

    // 4. Sales
    await db.collection("sales").add({
        branchId: "B1",
        customerId: "C1",
        itemCategory: "COMMERCIAL_SCALE",
        itemName: "Digital Bench Scale 100kg",
        pricePaid: 450.00,
        warrantyMonths: 12,
        saleDate: new Date(),
        warrantyStartDate: new Date(),
        createdBy: "seed",
    });

    // 5. Stampings (including a duplicate scenario)
    const lastYear = new Date();
    lastYear.setFullYear(lastYear.getFullYear() - 1);

    await db.collection("stampings").add({
        branchId: "B1",
        customerId: "C1",
        itemCategory: "COMMERCIAL_SCALE",
        stampingNumber: "ST-2023-001",
        stampingDate: lastYear, // Trigger overdue in dashboard
        validityMonths: 12,
        createdBy: "seed",
    });

    await db.collection("stampings").add({
        branchId: "B1",
        customerId: "C1",
        itemCategory: "CI_WEIGHT",
        stampingNumber: "ST-2024-DUP",
        stampingDate: new Date(),
        validityMonths: 24,
        createdBy: "seed",
    });

    await db.collection("stampings").add({
        branchId: "B1",
        customerId: "C1",
        itemCategory: "OTHER",
        stampingNumber: "ST-2024-DUP", // This will trigger duplicate badge in B1/2024
        stampingDate: new Date(),
        validityMonths: 12,
        createdBy: "seed",
    });

    console.log("Seeding complete. Check Emulator UI.");
}

seed().catch(console.error);
