"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.resetPasswordWithOtp = exports.otpLogin = exports.onTaskCompleted = exports.verifyCHW = exports.onTaskAssigned = exports.onHelpRequestCreated = exports.onNewScan = void 0;
const admin = require("firebase-admin");
const functions = require("firebase-functions");
admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();
// ─── Helper: send FCM to a single user ───────────────────────────────────────
async function sendPushToUser(userId, title, body, data) {
    var _a;
    const userDoc = await db.collection("users").doc(userId).get();
    const token = (_a = userDoc.data()) === null || _a === void 0 ? void 0 : _a.fcm_token;
    if (!token)
        return;
    await messaging.send({
        token,
        notification: { title, body },
        data: data !== null && data !== void 0 ? data : {},
        android: {
            priority: "high",
            notification: { channelId: "pushtipath_reminders", sound: "default" },
        },
        apns: {
            payload: { aps: { sound: "default", badge: 1 } },
        },
    });
}
// ─── Helper: save in-app notification to Firestore ───────────────────────────
async function saveInAppNotification(userId, type, titleBn, bodyBn) {
    await db.collection("notifications").add({
        user_id: userId,
        type,
        title_bn: titleBn,
        title_en: titleBn,
        body_bn: bodyBn,
        body_en: bodyBn,
        is_read: false,
        created_at: admin.firestore.FieldValue.serverTimestamp(),
    });
}
// ─── Function 1: onNewScan ────────────────────────────────────────────────────
// Triggered when a new scan document is created under children/{childId}/scans/{scanId}
// If risk is red/yellow, notify the assigned CHW.
exports.onNewScan = functions.firestore
    .document("children/{childId}/scans/{scanId}")
    .onCreate(async (snap, context) => {
    var _a, _b, _c, _d, _e, _f;
    const scan = snap.data();
    const { childId } = context.params;
    const riskStatus = (_b = (_a = scan.risk_status) !== null && _a !== void 0 ? _a : scan.nutritionStatus) !== null && _b !== void 0 ? _b : "";
    if (!["red", "yellow"].includes(riskStatus))
        return;
    // Get child document to find the assigned CHW
    const childDoc = await db.collection("children").doc(childId).get();
    const child = childDoc.data();
    if (!child)
        return;
    const chwId = (_d = (_c = child.assigned_chw_id) !== null && _c !== void 0 ? _c : child.chw_id) !== null && _d !== void 0 ? _d : "";
    const motherId = (_e = child.mother_id) !== null && _e !== void 0 ? _e : "";
    const childName = (_f = child.name) !== null && _f !== void 0 ? _f : "শিশু";
    const isHighRisk = riskStatus === "red";
    const titleBn = isHighRisk ? "⚠️ উচ্চ ঝুঁকি শনাক্ত!" : "সতর্কতা: মাঝারি ঝুঁকি";
    const bodyBn = `${childName}-এর স্ক্যান ফলাফলে ${isHighRisk ? "উচ্চ" : "মাঝারি"} অপুষ্টি ঝুঁকি দেখা গেছে। দ্রুত পদক্ষেপ নিন।`;
    const notifType = isHighRisk ? "scan_high_risk" : "scan_moderate_risk";
    // Notify CHW
    if (chwId) {
        await sendPushToUser(chwId, titleBn, bodyBn, {
            type: notifType,
            child_id: childId,
        });
        await saveInAppNotification(chwId, notifType, titleBn, bodyBn);
    }
    // Notify guardian (mother)
    if (motherId) {
        const guardianTitle = isHighRisk ? "⚠️ আপনার শিশুর স্বাস্থ্য সংক্রান্ত সতর্কতা" : "শিশুর স্বাস্থ্য পর্যবেক্ষণ";
        const guardianBody = `${childName}-এর সর্বশেষ স্ক্যানে ${isHighRisk ? "উচ্চ" : "মাঝারি"} ঝুঁকি পাওয়া গেছে। আপনার CHW-এর সাথে যোগাযোগ করুন।`;
        await sendPushToUser(motherId, guardianTitle, guardianBody, {
            type: notifType,
            child_id: childId,
        });
        await saveInAppNotification(motherId, notifType, guardianTitle, guardianBody);
    }
});
// ─── Function 2: onHelpRequestCreated ────────────────────────────────────────
// Triggered when a guardian submits a help request.
// Notifies the assigned CHW immediately.
exports.onHelpRequestCreated = functions.firestore
    .document("help_requests/{requestId}")
    .onCreate(async (snap, context) => {
    var _a, _b, _c, _d, _e, _f, _g;
    const request = snap.data();
    const requestId = context.params.requestId;
    const requesterId = (_a = request.user_id) !== null && _a !== void 0 ? _a : "";
    const urgency = (_b = request.urgency) !== null && _b !== void 0 ? _b : "medium";
    const requestType = (_c = request.type) !== null && _c !== void 0 ? _c : "general";
    if (!requesterId)
        return;
    // Find the CHW assigned to this guardian
    const userDoc = await db.collection("users").doc(requesterId).get();
    const userData = userDoc.data();
    const chwId = (_e = (_d = userData === null || userData === void 0 ? void 0 : userData.assigned_chw_id) !== null && _d !== void 0 ? _d : userData === null || userData === void 0 ? void 0 : userData.chw_id) !== null && _e !== void 0 ? _e : "";
    const requesterName = (_g = (_f = userData === null || userData === void 0 ? void 0 : userData.first_name) !== null && _f !== void 0 ? _f : userData === null || userData === void 0 ? void 0 : userData.firstName) !== null && _g !== void 0 ? _g : "মা";
    if (!chwId)
        return;
    const isEmergency = urgency === "emergency" || urgency === "high";
    const titleBn = isEmergency ? "🚨 জরুরি সাহায্যের অনুরোধ!" : "নতুন সাহায্যের অনুরোধ";
    const bodyBn = `${requesterName} ${isEmergency ? "জরুরি" : ""} সাহায্য চেয়েছেন। অনুরোধ: ${_requestTypeLabel(requestType)}`;
    await sendPushToUser(chwId, titleBn, bodyBn, {
        type: "help_request",
        request_id: requestId,
        urgency,
    });
    await saveInAppNotification(chwId, "help_request", titleBn, bodyBn);
});
// ─── Function 3: onTaskAssigned ──────────────────────────────────────────────
// Triggered when a new task document is created.
// Notifies each assigned volunteer.
exports.onTaskAssigned = functions.firestore
    .document("tasks/{taskId}")
    .onCreate(async (snap, context) => {
    var _a, _b, _c, _d;
    const task = snap.data();
    const taskId = context.params.taskId;
    const assignedVolunteers = (_b = (_a = task.assignedVolunteers) !== null && _a !== void 0 ? _a : task.assigned_volunteers) !== null && _b !== void 0 ? _b : [];
    const taskTitle = (_c = task.title) !== null && _c !== void 0 ? _c : "নতুন কাজ";
    const dueDate = (_d = task.dueDate) !== null && _d !== void 0 ? _d : task.due_date;
    const dueDateStr = dueDate
        ? dueDate.toDate().toLocaleDateString("bn-BD")
        : "শীঘ্রই";
    const titleBn = "নতুন কাজ নির্ধারিত হয়েছে";
    const bodyBn = `"${taskTitle}" কাজটি আপনাকে দেওয়া হয়েছে। সময়সীমা: ${dueDateStr}`;
    for (const volunteerId of assignedVolunteers) {
        await sendPushToUser(volunteerId, titleBn, bodyBn, {
            type: "task_assigned",
            task_id: taskId,
        });
        await saveInAppNotification(volunteerId, "task_assigned", titleBn, bodyBn);
    }
});
// ─── Function 4: onCHWVerification (callable) ────────────────────────────────
// Called by an admin to approve or reject a CHW account.
exports.verifyCHW = functions.https.onCall(async (request) => {
    var _a, _b;
    const data = request.data;
    const auth = request.auth;
    if (!auth)
        throw new functions.https.HttpsError("unauthenticated", "Login required");
    // Only super_admin or health_admin can call this
    const callerDoc = await db.collection("users").doc(auth.uid).get();
    const callerRole = (_b = (_a = callerDoc.data()) === null || _a === void 0 ? void 0 : _a.role) !== null && _b !== void 0 ? _b : "";
    if (!["super_admin", "health_admin"].includes(callerRole)) {
        throw new functions.https.HttpsError("permission-denied", "Insufficient permissions");
    }
    const { chwId, approved, reason } = data;
    if (!chwId)
        throw new functions.https.HttpsError("invalid-argument", "chwId required");
    const newStatus = approved ? "verified" : "rejected";
    await db.collection("users").doc(chwId).update(Object.assign({ verification_status: newStatus, verified_by: auth.uid, verified_at: admin.firestore.FieldValue.serverTimestamp() }, (reason ? { rejection_reason: reason } : {})));
    const titleBn = approved ? "✅ আপনার অ্যাকাউন্ট যাচাই হয়েছে!" : "❌ অ্যাকাউন্ট যাচাই প্রত্যাখ্যাত";
    const bodyBn = approved
        ? "অভিনন্দন! আপনি এখন PustiPath CHW হিসেবে কাজ শুরু করতে পারবেন।"
        : `দুঃখিত, আপনার অ্যাকাউন্ট যাচাই হয়নি।${reason ? ` কারণ: ${reason}` : ""}`;
    await sendPushToUser(chwId, titleBn, bodyBn, {
        type: approved ? "chw_verified" : "chw_rejected",
    });
    await saveInAppNotification(chwId, approved ? "chw_verified" : "chw_rejected", titleBn, bodyBn);
    return { success: true, status: newStatus };
});
// ─── Function 5: onTaskCompleted ─────────────────────────────────────────────
// When a volunteer marks a task complete, notify the CHW.
exports.onTaskCompleted = functions.firestore
    .document("tasks/{taskId}")
    .onUpdate(async (change, context) => {
    var _a, _b, _c, _d, _e, _f, _g, _h, _j;
    const before = change.before.data();
    const after = change.after.data();
    const taskId = context.params.taskId;
    // Only fire when status transitions to completed
    if (before.status === after.status || after.status !== "completed")
        return;
    const chwId = (_b = (_a = after.createdBy) !== null && _a !== void 0 ? _a : after.created_by) !== null && _b !== void 0 ? _b : "";
    const taskTitle = (_c = after.title) !== null && _c !== void 0 ? _c : "কাজ";
    const completedBy = (_e = (_d = after.completedBy) !== null && _d !== void 0 ? _d : after.completed_by) !== null && _e !== void 0 ? _e : "";
    if (!chwId)
        return;
    // Get volunteer name
    let volunteerName = "স্বেচ্ছাসেবী";
    if (completedBy) {
        const volDoc = await db.collection("users").doc(completedBy).get();
        volunteerName = (_j = (_g = (_f = volDoc.data()) === null || _f === void 0 ? void 0 : _f.first_name) !== null && _g !== void 0 ? _g : (_h = volDoc.data()) === null || _h === void 0 ? void 0 : _h.firstName) !== null && _j !== void 0 ? _j : "স্বেচ্ছাসেবী";
    }
    const titleBn = "✅ কাজ সম্পন্ন হয়েছে";
    const bodyBn = `"${taskTitle}" কাজটি ${volunteerName} সম্পন্ন করেছেন।`;
    await sendPushToUser(chwId, titleBn, bodyBn, {
        type: "task_completed",
        task_id: taskId,
    });
    await saveInAppNotification(chwId, "task_completed", titleBn, bodyBn);
});
// ─── Function 6: otpLogin (callable) ─────────────────────────────────────────
// Phone-OTP sign-in for accounts that are keyed by the synthetic email
// `{phone}@pushtipath.app`. The client first signs in with Firebase Phone Auth
// (real SMS OTP); that proves phone ownership and makes `request.auth` a
// phone-verified identity. This function then finds the matching email/password
// account and mints a custom token so the client can sign in AS that account.
exports.otpLogin = functions.https.onCall(async (request) => {
    const auth = request.auth;
    if (!auth) {
        throw new functions.https.HttpsError("unauthenticated", "Phone verification required.");
    }
    const phone = auth.token.phone_number;
    if (!phone) {
        throw new functions.https.HttpsError("failed-precondition", "Caller is not phone-verified.");
    }
    const authEmail = `${phone.replace(/\+/g, "")}@pushtipath.app`;
    let userRecord;
    try {
        userRecord = await admin.auth().getUserByEmail(authEmail);
    }
    catch (_a) {
        throw new functions.https.HttpsError("not-found", "No account is registered with this phone number.");
    }
    const customToken = await admin.auth().createCustomToken(userRecord.uid);
    // Best-effort: remove the throwaway phone-auth identity so phone-only
    // accounts don't accumulate alongside the real email/password account.
    if (auth.uid !== userRecord.uid) {
        try {
            await admin.auth().deleteUser(auth.uid);
        }
        catch (_b) {
            // ignore — orphan cleanup is non-critical
        }
    }
    return { token: customToken };
});
// ─── Function 7: resetPasswordWithOtp (callable) ─────────────────────────────
// Phone-verified password reset. The client signs in with Firebase Phone Auth
// (real SMS OTP) to prove ownership, then calls this with the new password.
// The Admin SDK sets the password on the matching email/password account.
exports.resetPasswordWithOtp = functions.https.onCall(async (request) => {
    const auth = request.auth;
    if (!auth) {
        throw new functions.https.HttpsError("unauthenticated", "Phone verification required.");
    }
    const phone = auth.token.phone_number;
    if (!phone) {
        throw new functions.https.HttpsError("failed-precondition", "Caller is not phone-verified.");
    }
    const { newPassword } = request.data;
    if (!newPassword || newPassword.length < 6) {
        throw new functions.https.HttpsError("invalid-argument", "Password must be at least 6 characters.");
    }
    const authEmail = `${phone.replace(/\+/g, "")}@pushtipath.app`;
    let userRecord;
    try {
        userRecord = await admin.auth().getUserByEmail(authEmail);
    }
    catch (_a) {
        throw new functions.https.HttpsError("not-found", "No account is registered with this phone number.");
    }
    await admin.auth().updateUser(userRecord.uid, { password: newPassword });
    // Best-effort cleanup of the throwaway phone-auth identity.
    if (auth.uid !== userRecord.uid) {
        try {
            await admin.auth().deleteUser(auth.uid);
        }
        catch (_b) {
            // ignore — orphan cleanup is non-critical
        }
    }
    return { success: true };
});
// ─── Private helpers ──────────────────────────────────────────────────────────
function _requestTypeLabel(type) {
    var _a;
    const labels = {
        medical_emergency: "চিকিৎসা জরুরি",
        food_support: "খাদ্য সহায়তা",
        counseling: "পরামর্শ",
        general_help: "সাধারণ সাহায্য",
    };
    return (_a = labels[type]) !== null && _a !== void 0 ? _a : type;
}
//# sourceMappingURL=index.js.map