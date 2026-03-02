import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

// 1. customers: whatsappDigits, customerNameLower, companyNameLower
export const onCustomerWrite = functions.firestore
    .document("customers/{customerId}")
    .onWrite(async (change, context) => {
        if (!change.after.exists) return null; // Document deleted
        const data = change.after.data();
        if (!data) return null;

        const updates: any = {};
        let needsUpdate = false;

        const digits = (data.whatsappNumberRaw || "").replace(/\D/g, "");
        if (data.whatsappDigits !== digits) {
            updates.whatsappDigits = digits;
            needsUpdate = true;
        }

        const nameLower = (data.customerName || "").toLowerCase();
        if (data.customerNameLower !== nameLower) {
            updates.customerNameLower = nameLower;
            needsUpdate = true;
        }

        const compLower = (data.companyName || "").toLowerCase();
        if (data.companyNameLower !== compLower) {
            updates.companyNameLower = compLower;
            needsUpdate = true;
        }

        if (needsUpdate) {
            return change.after.ref.update(updates);
        }
        return null;
    });

// 2. sales: warrantyEndDate
export const onSaleWrite = functions.firestore
    .document("sales/{saleId}")
    .onWrite(async (change, context) => {
        if (!change.after.exists) return null; // Document deleted
        const data = change.after.data();
        if (!data) return null;

        const startDateRaw = data.warrantyStartDate || data.saleDate;
        if (!startDateRaw) return null;

        let startDate: Date;
        if (startDateRaw.toDate) startDate = startDateRaw.toDate();
        else if (typeof startDateRaw === 'string') startDate = new Date(startDateRaw);
        else return null;

        const warrantyMonths = data.warrantyMonths ?? 12;
        const endDate = new Date(startDate);
        endDate.setMonth(endDate.getMonth() + warrantyMonths);
        const endDateTs = admin.firestore.Timestamp.fromDate(endDate);

        if (!data.warrantyEndDate || Math.abs(data.warrantyEndDate.toMillis() - endDateTs.toMillis()) > 1000) {
            return change.after.ref.update({ warrantyEndDate: endDateTs });
        }
        return null;
    });

// 3. stampings: validUntil, stampingYear, stampingNumberNorm, duplicateInYear
export const onStampingWrite = functions.firestore
    .document("stampings/{stampingId}")
    .onWrite(async (change, context) => {
        const before = change.before.data();
        const after = change.after.data();

        const groupsToCheck = new Set<string>();
        let computedYearForAfter: number | undefined;

        // A) Process single document updates for the newly written doc
        if (after) {
            let needsUpdate = false;
            const updates: any = {};

            const norm = (after.stampingNumber || "").toString().trim().toLowerCase();
            if (after.stampingNumberNorm !== norm) {
                updates.stampingNumberNorm = norm;
                needsUpdate = true;
            }

            let date: Date | null = null;
            if (after.stampingDate?.toDate) date = after.stampingDate.toDate();
            else if (typeof after.stampingDate === 'string') date = new Date(after.stampingDate);

            if (date) {
                computedYearForAfter = date.getFullYear();
                if (after.stampingYear !== computedYearForAfter) {
                    updates.stampingYear = computedYearForAfter;
                    needsUpdate = true;
                }

                const validityMonths = after.validityMonths ?? (after.itemCategory === 'CI_WEIGHT' ? 24 : 12);
                const validUntilDate = new Date(date);
                validUntilDate.setMonth(validUntilDate.getMonth() + validityMonths);
                const validUntilTs = admin.firestore.Timestamp.fromDate(validUntilDate);

                const currentTsMillis = after.validUntil?.toMillis ? after.validUntil.toMillis() : null;
                if (currentTsMillis === null || Math.abs(currentTsMillis - validUntilTs.toMillis()) > 1000) {
                    updates.validUntil = validUntilTs;
                    needsUpdate = true;
                }
            }

            if (needsUpdate) {
                // Wait for single-doc update before continuing to duplicate checks
                await change.after.ref.update(updates);
            }
        }

        // B) Collect groups (combinations of branchId + year + stampingNumber) affected by this write
        if (before && before.stampingYear) {
            const g = `${before.branchId}_${before.stampingYear}_${(before.stampingNumber || "").toString().trim()}`;
            groupsToCheck.add(g);
        }
        if (after && computedYearForAfter !== undefined) {
            const g = `${after.branchId}_${computedYearForAfter}_${(after.stampingNumber || "").toString().trim()}`;
            groupsToCheck.add(g);
        }

        if (groupsToCheck.size === 0) return null;

        // C) Recompute duplicateInYear for all affected groups
        for (const group of groupsToCheck) {
            const firstUnderscore = group.indexOf("_");
            const secondUnderscore = group.indexOf("_", firstUnderscore + 1);
            if (firstUnderscore === -1 || secondUnderscore === -1) continue;

            const branchId = group.substring(0, firstUnderscore);
            const yearStr = group.substring(firstUnderscore + 1, secondUnderscore);
            const stampingNumber = group.substring(secondUnderscore + 1);
            const year = parseInt(yearStr);

            const qs = await db.collection("stampings")
                .where("branchId", "==", branchId)
                .where("stampingYear", "==", year)
                .where("stampingNumber", "==", stampingNumber)
                .get();

            const isDuplicate = qs.size > 1;
            const batch = db.batch();
            let hasBatchChanges = false;

            for (const doc of qs.docs) {
                if (doc.data().duplicateInYear !== isDuplicate) {
                    batch.update(doc.ref, { duplicateInYear: isDuplicate });
                    hasBatchChanges = true;
                }
            }

            if (hasBatchChanges) {
                await batch.commit();
            }
        }

        return null;
    });
