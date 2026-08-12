# Test API — nhập gì + đối chiếu DB

**Swagger:** `http://localhost:5010/swagger`

---

## ⚠️ QUY TẮC BẮT BUỘC (đọc trước, mọi API đều vậy)

### Mỗi lần đổi role → làm lại 3 bước

| Bước | Việc | Ghi chú |
|------|------|---------|
| **1** | Swagger → **Authorize** → **xóa token cũ** → Close | Đừng giữ token admin khi test mangaka/board |
| **2** | `POST /api/auth/login` — **không** gửi Authorization | Copy `data.token` + kiểm tra `data.userName` đúng role |
| **3** | **Authorize** → `Bearer {token vừa login}` | Rồi mới gọi API bên dưới |

> **Sai token = sai user.** Ví dụ: token **admin** + `change-password` với pass mangaka → 401 *"Mật khẩu hiện tại không chính xác"* (vì hệ thống so pass **admin**, không phải mangaka).

### Login mẫu (seed pass `12345`)

```http
POST /api/auth/login
Content-Type: application/json

{ "Identifier": "mangaka1", "Password": "12345" }
```

| Role | Identifier | Password |
|------|------------|----------|
| Admin | `admin` | `12345` |
| Editor | `editor1` | `12345` |
| Board | `board1` / `board2` / `board3` | `12345` |
| Mangaka | `mangaka1` | `12345` |
| Assistant | `assistant1` | `12345` |

**User Admin vừa tạo** (vd `mangaka9`): pass gửi email — chú ý **`|`** (pipe Shift+\\) và **`O`** (chữ O) **≠ `0`** (số không).

### Đổi mật khẩu (mọi user)

1. Login **đúng user** cần đổi → bước 1–3 ở trên  
2. `POST /api/auth/change-password`:

```json
{
  "currentPassword": "<pass đang dùng của user đó>",
  "newPassword": "Vungtau@123",
  "confirmNewPassword": "Vungtau@123"
}
```

3. Login lại bằng pass mới để kiểm tra

---

## Account + SELECT DB (dùng chung)

```sql
SELECT TOP 100 Id, Title, Status, ApprovedProductionBudget FROM Series ORDER BY Id DESC;
SELECT TOP 100 TaskId, Status, ExtensionStatus FROM Tasks ORDER BY TaskId DESC;
SELECT TOP 100 SeriesId, BoardMemberId, VoteType FROM BoardVote ORDER BY SeriesId DESC;
SELECT TOP 100 Id, Status FROM Chapter ORDER BY Id DESC;
SELECT TOP 100 UserId, UserName, Status FROM [User];
SELECT TOP 100 UserId, SetupFundBalance, WithdrawableBalance, LockedFund FROM Wallet WHERE UserId IS NOT NULL;
SELECT TOP 100 Id, Type, Amount, Status FROM [Transaction] ORDER BY Id DESC;
SELECT TOP 100 SeriesId, AssistantId, Status FROM Series_Assistant;
```

---

## Auth

| # | Login trước | API | Body | DB |
|---|-------------|-----|------|-----|
| 1 | — (public) | `POST /api/auth/login` | `{ "Identifier": "...", "Password": "..." }` | `RefreshToken` |
| 2 | — | `POST /api/auth/register` | assistant mới | `[User].Status` = **Pending** |
| 3 | user đó | `POST /api/auth/change-password` | xem mục trên | `PasswordHash` đổi |

---

## Admin Users

**Trước:** Login `admin` / `12345` → Authorize token admin

| # | API | Body | DB `[User].Status` |
|---|-----|------|---------------------|
| 1 | `POST /api/admin/users` | **A1** | **Active** (pass random gửi email) |
| 2 | `POST /api/admin/users/6/approve` | — | **Pending → Active** |
| 3 | `POST /api/admin/users/3/lock` | — | **Locked** |
| 4 | `POST /api/admin/users/3/unlock` | — | **Active** |

### A1 — Tạo Mangaka

```json
{
  "roleId": 4,
  "userName": "mangaka_test",
  "email": "test@mail.com",
  "fullName": "Nguyen Van A",
  "penName": "pen_a",
  "portfolioUrl": "",
  "skills": "",
  "assignedEditorId": 2
}
```

> `roleId`: 2=Editor, 3=Board, 4=Mangaka — **phải là số**, không ghi chữ.

---

## Series + Reviews + BoardVotes

**Luồng:** mỗi dòng đổi cột Login → **login lại + Authorize token mới** trước khi Execute

| # | Login | API | Body | DB Status sau |
|---|-------|-----|------|---------------|
| 1 | mangaka1 | `POST /api/series` | **M1** | **Draft** |
| 2 | mangaka1 | `POST /api/series/{id}/submit-review` | `{ "submissionNotes": "gui duyet" }` | **Pending_Approval** |
| 3 | editor1 | `POST /api/reviews/series/{id}/submit-to-board` | **M2** | **Pending_Board_Vote** |
| 4 | board1 | `POST /api/series/{id}/vote` | **M3 Approve** | thêm `BoardVote` |
| 5 | board2 | `POST /api/series/{id}/vote` | **M3 Approve** | **Fund_Pending** |
| 6 | board3 | `POST /api/series/{id}/vote` | **M3 Reject** | **Rejected** (nếu đủ reject) |
| 7 | admin | `POST /api/admin/contracts` | **M4** | `Contract` Active |
| 8 | mangaka1 | `POST /api/series/{id}/accept-fund` | — | **Active** |

**Editor trả sửa:** login `editor1` → `POST /api/reviews/series/{id}/require-revision` + **M5** → **Draft**

### M1 — Tạo series

```json
{
  "title": "Test Truyen A",
  "genre": "Action",
  "synopsis": "Tom tat ngan",
  "coverArtworkUrl": "http://localhost:5010/uploads/test-cover.jpg",
  "resourceFolderUrl": "http://localhost:5010/uploads/test-draft.pdf",
  "estimatedProductionBudget": 100000000
}
```

### M2 — Editor trình HĐ

```json
{
  "notes": "Dat yeu cau",
  "editorRecommendedBudget": 100000000
}
```

### M3 — Board vote

**Approve:**
```json
{ "voteChoice": "Approve", "comment": "dong y", "recommendedBudget": 100000000 }
```

**Reject:**
```json
{ "voteChoice": "Reject", "comment": "tu choi", "recommendedBudget": 0 }
```

### M4 — Admin tạo HĐ

```json
{ "seriesId": "10", "baseGenkouryoPrice": 150000 }
```

### M5 — Editor yêu cầu sửa

```json
{
  "comment": "Sua lai ban ve",
  "suggestedBudget": 80000000,
  "failedChecklistItems": ["Art", "Synopsis"]
}
```

**BoardVotes (chỉ xem):** login `board1` → `GET /api/votes/pending`, `GET /api/votes/rules`

---

## Tasks

| # | Login | API | Body | DB Status |
|---|-------|-----|------|-----------|
| 1 | mangaka1 | `POST /api/tasks` | **T1** | **Pending** |
| 2 | assistant1 | `POST /api/tasks/{id}/accept` | — | **In_Progress** |
| 3 | assistant1 | `POST /api/tasks/{id}/submit` | multipart PNG | **Submitted** |
| 4 | mangaka1 | `POST /api/tasks/{id}/approve` | `{ "rating": 5, "feedbackComment": "ok" }` | **Approved** |
| 5 | mangaka1 | `POST /api/tasks/{id}/reject` | `{ "feedbackComment": "sua lai" }` | **Revision** |

### T1

```json
{
  "regionId": 4,
  "assistantId": 5,
  "description": "Ve nen",
  "paymentAmount": 200000,
  "deadline": "2026-12-31T23:59:59",
  "zIndex_Order": 1
}
```

---

## Chapter + Reviews

| # | Login | API | Body | DB Status |
|---|-------|-----|------|-----------|
| 1 | mangaka1 | `POST /api/series/{id}/chapters` | multipart | **Draft** |
| 2 | mangaka1 | `POST /api/chapters/{id}/submit-for-review` | — | **Pending_Review** |
| 3 | editor1 | `POST /api/reviews/chapters/{id}/approve` | **C1** | **Approved** |
| 4 | editor1 | `POST /api/reviews/chapters/{id}/revision` | `{ "comment": "sua" }` | **Revision** |

### C1

```json
{
  "validPageCount": 4,
  "qcChecklistData": "{\"Art\":\"Pass\",\"Content\":\"Pass\"}"
}
```

---

## SeriesTeam

| # | Login | API | Body | DB Status |
|---|-------|-----|------|-----------|
| 1 | mangaka1 | `POST /api/series/{id}/team/invite` | `{ "assistantId": 5, "roleInTeam": "To mau" }` | **Pending** |
| 2 | assistant1 | `POST /api/series/{id}/team/respond` | `{ "accept": true }` | **Active** |

---

## Wallets

| # | Login | API | Body | DB |
|---|-------|-----|------|-----|
| 1 | mangaka1 | `GET /api/wallets/me` | — | `Wallet` |
| 2 | mangaka1 | `POST /api/wallets/deposit` | `{ "amount": 500000 }` | `Transaction` **Pending** |
| 3 | mangaka1 | `POST /api/wallets/withdraw` | **W1** | **Pending** |
| 4 | admin | `GET /api/wallets/withdraw/pending` | — | list chờ duyệt |
| 5 | admin | `POST /api/wallets/withdraw/{id}/approve` | — | **Success** |

### W1

```json
{
  "amount": 50000,
  "bankName": "VCB",
  "bankAccountNumber": "1234567890",
  "bankAccountName": "PHAN HOANG NAM"
}
```

---

## Notifications

**Login:** user bất kỳ (vd mangaka1) → Authorize

| # | API | Body | DB |
|---|-----|------|-----|
| 1 | `GET /api/notifications` | — | `Notification` |
| 2 | `GET /api/notifications/unread-count` | — | count |
| 3 | `PATCH /api/notifications/{id}/read` | — | **IsRead = 1** |
| 4 | `POST /api/notifications/mark-all-read` | — | all read |

---

## Rankings

**Login:** admin hoặc board → Authorize

| # | API | Body | DB |
|---|-----|------|-----|
| 1 | `POST /api/rankings` | `{ "records": [{ "seriesId": 1, "voteCount": 100 }], "recordedDate": "2026-07-04T00:00:00" }` | `RankingRecord` |
| 2 | `GET /api/rankings` | — | đọc bảng |
| 3 | `POST /api/ranking/votes` | `{ "seriesId": 3, "voteType": "Cancel", "comment": "..." }` | có thể **Cancelled** series |

---

## Disputes

**Login:** editor1 → Authorize

| # | API | Body | DB |
|---|-----|------|-----|
| 1 | `GET /api/disputes` | — | list |
| 2 | `GET /api/disputes/{taskId}` | — | chi tiết |
| 3 | `POST /api/disputes/{taskId}/resolve` | `{ "assistantRate": 0.7 }` | `Tasks`, `DisputeLog` |

---

## Pages / Publishing / Assistants

**Pages:** login mangaka1 → `GET /api/pages/{id}/layers`, `POST /api/pages/{id}/mark-ready` → `Page.Status` **Composited**

**Publishing:** login editor1 → `GET /api/publishing/schedule`, `POST /api/publishing/schedule/{id}/publish` → **Published**

**Assistant profile:** login assistant1 → `GET/PUT /api/assistant/profile`

**Portfolio:** login assistant1 → CRUD `/api/assistant/portfolio/samples`

**Assistants list:** `GET /api/Assistants` (public/list)

---

## Admin khác

**Login admin trước mọi API:**

| API | Body / ghi chú |
|-----|----------------|
| `GET /api/admin/board-voting/config` | — |
| `PUT /api/admin/board-voting/config` | cấu hình vote |
| `GET /api/admin/board-voting/rules` | — |
| `GET /api/admin/reconciliation` | — |
| `POST /api/admin/reconciliation/import-csv` | file CSV |
| `GET /api/admin/platform-wallet` | — |

---

## Thứ tự test 1 lần (nhớ login từng role)

1. **admin** → login → tạo user / config  
2. **mangaka1** → login → series → submit  
3. **editor1** → login → submit-to-board  
4. **board1,2,3** → login từng người → vote  
5. **admin** → login → contract  
6. **mangaka1** → login → accept-fund  
7. **mangaka1 / assistant1** → task flow  
8. **editor1** → chapter approve  
9. SELECT DB cuối mỗi bước
