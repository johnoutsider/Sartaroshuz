import * as admin from 'firebase-admin';
import { UserDoc } from './types';

export async function sendPushToUser(uid: string, title: string, body: string): Promise<void> {
  const db = admin.firestore();
  const snap = await db.doc(`users/${uid}`).get();
  const user = snap.data() as UserDoc | undefined;
  const tokens = user?.fcmTokens ?? [];
  if (tokens.length === 0) return;

  const response = await admin.messaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
  });

  const invalidTokens = response.responses
    .map((r, i) => (r.success ? null : tokens[i]))
    .filter((t): t is string => t !== null);

  if (invalidTokens.length > 0) {
    await db.doc(`users/${uid}`).update({
      fcmTokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens),
    });
  }
}
