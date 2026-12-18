import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";

admin.initializeApp({
  databaseURL:
    "https://mothermind1-7605b-default-rtdb.asia-southeast1.firebasedatabase.app",
});
const db = admin.firestore();
const rtdb = admin.database();

/**
 * Deletes all user health records across Firestore, Realtime Database,
 * and Firebase Authentication.
 */
export const deleteUserAccountData = onCall(
  { region: "asia-south1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Authentication required.");
    }

    const uid = request.auth.uid;
    const collections = [
      "assessments",
      "mood_logs",
      "recommendations",
      "activity_history",
      "user_feedback",
      "notifications",
    ];

    for (const col of collections) {
      try {
        const snap = await db.collection(col).where("userId", "==", uid).get();
        const batch = db.batch();
        snap.docs.forEach((doc) => batch.delete(doc.ref));
        if (!snap.empty) {
          await batch.commit();
        }
      } catch {
        // Ignore if Firestore is not enabled yet.
      }
    }

    await rtdb.ref(`users/${uid}`).remove().catch(() => {});
    await db.collection("user_preferences").doc(uid).delete().catch(() => {});
    await db.collection("users").doc(uid).delete().catch(() => {});
    await admin.auth().deleteUser(uid);

    return { deleted: true };
  }
);
