import { assertFails, assertSucceeds, initializeTestEnvironment, RulesTestEnvironment } from "@firebase/rules-unit-testing";
import * as fs from "fs";
import * as path from "path";

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
    testEnv = await initializeTestEnvironment({
        projectId: "demo-weighing-machine",
        firestore: {
            rules: fs.readFileSync(path.resolve(__dirname, "../firestore.rules"), "utf8"),
            host: "127.0.0.1",
            port: 8080
        },
    });
});

afterAll(async () => {
    await testEnv.cleanup();
});

beforeEach(async () => {
    await testEnv.clearFirestore();
});

describe("Firestore Security Rules", () => {
    const setupDb = async () => {
        await testEnv.withSecurityRulesDisabled(async (context) => {
            const db = context.firestore();
            await db.collection("users").doc("admin1").set({ active: true, role: "SUPER_ADMIN", branchIds: ["B1", "B2"] });
            await db.collection("users").doc("sbAdmin1").set({ active: true, role: "BRANCH_ADMIN", branchIds: ["B1"] });
            await db.collection("users").doc("sales1").set({ active: true, role: "SALES", branchIds: ["B1"] });
            await db.collection("users").doc("service1").set({ active: true, role: "SERVICE", branchIds: ["B1"] });
            await db.collection("users").doc("viewer1").set({ active: true, role: "VIEWER", branchIds: ["B1"] });

            await db.collection("stampings").doc("st1").set({ branchId: "B1", itemCategory: "OTHER" });
            await db.collection("stampings").doc("st2").set({ branchId: "B2", itemCategory: "OTHER" });
            await db.collection("sales").doc("sa1").set({ branchId: "B1", itemCategory: "OTHER" });
            await db.collection("sales").doc("sa2").set({ branchId: "B2", itemCategory: "OTHER" });
            await db.collection("customers").doc("c1").set({ branchId: "B1", customerName: "Test" });
            await db.collection("customers").doc("c2").set({ branchId: "B2", customerName: "Test2" });
        });
    };

    it("VIEWER is read-only", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("viewer1").firestore();

        // Can read B1 docs
        await assertSucceeds(db.collection("customers").doc("c1").get());

        // Cannot write
        await assertFails(db.collection("customers").doc("c_new").set({ branchId: "B1", customerName: "New" }));
    });

    it("SALES cannot write stampings", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("sales1").firestore();

        // Sales can write sales
        await assertSucceeds(db.collection("sales").doc("sa_new").set({ branchId: "B1", itemCategory: "OTHER", itemName: "XYZ", pricePaid: 100 }));

        // Sales cannot write stampings
        await assertFails(db.collection("stampings").doc("st_new").set({ branchId: "B1", stampingNumber: "123", itemCategory: "OTHER" }));
    });

    it("SERVICE cannot write sales", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("service1").firestore();

        // Service can write stampings
        await assertSucceeds(db.collection("stampings").doc("st_new").set({ branchId: "B1", stampingNumber: "123", itemCategory: "OTHER" }));

        // Service cannot write sales
        await assertFails(db.collection("sales").doc("sa_new").set({ branchId: "B1", itemName: "XYZ", itemCategory: "OTHER", pricePaid: 100 }));
    });

    it("Branch isolation: B1 user cannot read or write B2 documents", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("sales1").firestore(); // Only has B1

        // Attempt read B2 doc
        await assertFails(db.collection("stampings").doc("st2").get());

        // Attempt write B2 doc
        await assertFails(db.collection("customers").doc("c_new_b2").set({ branchId: "B2", customerName: "Test" }));
    });

    it("Client cannot write computed fields", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("service1").firestore(); // Has write access to stampings in B1

        // Valid write without computed fields
        await assertSucceeds(db.collection("stampings").doc("st_valid").set({ branchId: "B1", stampingNumber: "123", itemCategory: "OTHER" }));

        // Invalid write attempting to forge duplicateInYear (computed field)
        await assertFails(db.collection("stampings").doc("st_forgery").set({
            branchId: "B1",
            stampingNumber: "123",
            itemCategory: "OTHER",
            duplicateInYear: false // Denied!
        }));
    });

    it("SUPER_ADMIN can manage users across branches", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("admin1").firestore();

        await assertSucceeds(db.collection("users").doc("newUser").set({
            role: "SALES",
            branchIds: ["B3"],
            active: true
        }));
    });

    it("BRANCH_ADMIN cannot elevate privileges to SUPER_ADMIN", async () => {
        await setupDb();
        const db = testEnv.authenticatedContext("sbAdmin1").firestore();

        await assertFails(db.collection("users").doc("newUser2").set({
            role: "SUPER_ADMIN", // Elevation denied
            branchIds: ["B1"],
            active: true
        }));

        await assertFails(db.collection("users").doc("newUser3").set({
            role: "SALES",
            branchIds: ["B1", "B2"], // Out of branch scope denied
            active: true
        }));
    });
});
