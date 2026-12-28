# Epic Wedplanner frontend notification integration

The backend stores every notification in PostgreSQL and also emits new items in real time with Socket.IO. REST is the source of truth; Socket.IO makes the UI update immediately.

## 1. Install the client

```bash
npm install socket.io-client
```

Set the API origin (without `/api/v1`) in the frontend environment:

```env
VITE_API_ORIGIN=http://localhost:4000
VITE_API_BASE_URL=http://localhost:4000/api/v1
```

## 2. Connect after login

Use the short-lived access token, not the refresh token. Disconnect on logout. Reconnect with the new access token after token refresh.

```js
import { io } from 'socket.io-client';

let notificationSocket;

export function connectNotifications(accessToken, onNotification) {
  notificationSocket?.disconnect();
  notificationSocket = io(import.meta.env.VITE_API_ORIGIN, {
    auth: { token: accessToken },
    transports: ['websocket', 'polling'],
    reconnection: true,
  });

  notificationSocket.on('notification:new', onNotification);
  notificationSocket.on('connect_error', (error) => {
    console.error('Notification socket failed:', error.message);
  });
  return notificationSocket;
}

export function disconnectNotifications() {
  notificationSocket?.disconnect();
  notificationSocket = undefined;
}
```

The server derives the user ID from the signed JWT and automatically joins `user:<userId>`. Never send or construct room names from the browser.

## 3. Load notifications with REST

All requests need `Authorization: Bearer <accessToken>`.

```text
GET    /api/v1/notifications?take=20&skip=0
GET    /api/v1/notifications?unreadOnly=true&type=KYC_APPROVED
GET    /api/v1/notifications/unread-count
PATCH  /api/v1/notifications/:notificationId/read
PATCH  /api/v1/notifications/read-all
DELETE /api/v1/notifications/:notificationId
```

List response data:

```json
{
  "items": [{
    "id": "...",
    "type": "KYC_APPROVED",
    "title": "KYC approved",
    "message": "Your business verification was approved.",
    "actionUrl": "/vendor/dashboard",
    "metadata": { "vendorId": "VEND-123456" },
    "readAt": null,
    "createdAt": "2026-12-21T10:00:00.000Z"
  }],
  "total": 1,
  "unreadCount": 1,
  "take": 20,
  "skip": 0
}
```

## 4. Recommended state flow

1. After login, fetch the first page and unread count.
2. Open the socket and prepend each `notification:new` payload to the list.
3. Deduplicate by `notification.id`, because reconnecting and REST refetches may overlap.
4. Increment the badge only when the received item has `readAt: null`.
5. Mark an item read when the user opens it, then update that item locally.
6. Use `actionUrl` only as an internal application path. Validate it before navigation.
7. On reconnect, refetch REST data to recover events missed while offline.

## 5. React hook example

```js
useEffect(() => {
  if (!accessToken) return;
  const socket = connectNotifications(accessToken, (incoming) => {
    setNotifications((current) =>
      current.some((item) => item.id === incoming.id) ? current : [incoming, ...current]
    );
    setUnreadCount((count) => count + (incoming.readAt ? 0 : 1));
  });
  return () => socket.disconnect();
}, [accessToken]);
```

Socket errors `AUTHENTICATION_REQUIRED` and `INVALID_ACCESS_TOKEN` mean the client should refresh/login and reconnect with a valid access token.
