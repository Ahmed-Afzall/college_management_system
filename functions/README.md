# Firebase Cloud Functions

These functions provide the trusted server-side part of FCM. The Flutter app
never sends FCM messages directly and never contains an Admin SDK credential.

From this directory, install dependencies and build before deploying:

```text
npm install
npm run build
firebase deploy --only functions
```

The functions expect these Firestore paths:

- `assignments/{assignmentId}`
- `submissions/{submissionId}`
- `users/{userId}/notifications/{notificationId}`
- `users/{userId}/notification_tokens/{tokenId}`

For best targeting, assignments may include a `studentIds` array. If omitted,
the assignment-created trigger targets users whose role is `student`.
