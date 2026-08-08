import { getApps, initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import {
  onDocumentCreated,
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";

if (getApps().length === 0) {
  initializeApp();
}

const db = getFirestore();

export const notifyOnAssignmentCreated = onDocumentCreated(
  "assignments/{assignmentId}",
  async (event) => {
    const assignment = event.data?.data();
    if (!assignment) return;

    const explicitStudentIds = Array.isArray(assignment.studentIds)
      ? assignment.studentIds.filter((id): id is string => typeof id === "string")
      : [];
    const studentIds = explicitStudentIds.length > 0
      ? explicitStudentIds
      : (await db.collection("users").where("role", "==", "student").get())
          .docs.map((doc) => doc.id);

    const batch = db.batch();
    for (const studentId of studentIds) {
      const ref = db.collection(`users/${studentId}/notifications`).doc();
      batch.set(ref, {
        title: "New assignment posted",
        message: `${assignment.title ?? "A new assignment"} is now available.`,
        type: "assignment_created",
        assignmentId: event.params.assignmentId,
        createdAt: FieldValue.serverTimestamp(),
        isRead: false,
      });
    }
    if (studentIds.length > 0) await batch.commit();
  },
);

export const notifyOnSubmissionCreated = onDocumentCreated(
  "submissions/{submissionId}",
  async (event) => {
    const submission = event.data?.data();
    const teacherId = submission?.teacherId;
    if (!submission || typeof teacherId !== "string" || teacherId.length === 0) return;

    await db.collection(`users/${teacherId}/notifications`).add({
      title: "Assignment submitted",
      message: `${submission.studentName ?? "A student"} submitted ${submission.assignmentTitle ?? "an assignment"}.`,
      type: "assignment_submitted",
      submissionId: event.params.submissionId,
      assignmentId: submission.assignmentId ?? null,
      createdAt: FieldValue.serverTimestamp(),
      isRead: false,
    });
  },
);

export const notifyOnSubmissionGraded = onDocumentUpdated(
  "submissions/{submissionId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after || before.status === "graded" || after.status !== "graded") return;
    const studentId = after.studentId;
    if (typeof studentId !== "string" || studentId.length === 0) return;

    await db.collection(`users/${studentId}/notifications`).add({
      title: "Grade published",
      message: `${after.assignmentTitle ?? "Your assignment"} has been graded.`,
      type: "assignment_graded",
      submissionId: event.params.submissionId,
      assignmentId: after.assignmentId ?? null,
      createdAt: FieldValue.serverTimestamp(),
      isRead: false,
    });
  },
);

export const deliverNotificationPush = onDocumentCreated(
  "users/{userId}/notifications/{notificationId}",
  async (event) => {
    const notification = event.data?.data();
    if (!notification) return;

    const tokenSnapshot = await db
      .collection(`users/${event.params.userId}/notification_tokens`)
      .get();
    const tokens = tokenSnapshot.docs
      .map((doc) => doc.data().token)
      .filter((token): token is string => typeof token === "string" && token.length > 0);
    if (tokens.length === 0) return;

    const result = await getMessaging().sendEachForMulticast({
      tokens,
      notification: {
        title: String(notification.title ?? "College update"),
        body: String(notification.message ?? "You have a new notification."),
      },
      data: {
        type: String(notification.type ?? "general"),
        notificationId: event.params.notificationId,
        assignmentId: String(notification.assignmentId ?? ""),
        submissionId: String(notification.submissionId ?? ""),
      },
      android: { priority: "high" },
      apns: { payload: { aps: { sound: "default" } } },
    });

    const cleanup = db.batch();
    result.responses.forEach((response, index) => {
      if (!response.success && response.error?.code === "messaging/registration-token-not-registered") {
        cleanup.delete(tokenSnapshot.docs[index].ref);
      }
    });
    await cleanup.commit();
  },
);
