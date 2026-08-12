# Hướng dẫn test API + đối chiếu DB (Status)

> **BE:** `http://localhost:5010/swagger`  
> **File test chính (body + login từng bước):** [`API-TEST-NHAP-LIEU.md`](./API-TEST-NHAP-LIEU.md)

## ⚠️ Bắt buộc trước mọi API

1. **Authorize → xóa token cũ**
2. **`POST /api/auth/login`** đúng role (không gửi Authorization)
3. **Authorize** token mới → mới gọi API

Đổi role (admin → mangaka → board…) = **login lại từ bước 1**. Chi tiết + body mẫu: xem **`API-TEST-NHAP-LIEU.md`**.

---

| User | UserId | Role | Dùng test |
|------|--------|------|-----------|
| admin | 1 | System Admin | Admin, wallet withdraw duyệt, contracts, reconciliation |
| editor1 | 2 | Tantou Editor | Reviews series/chapter |
| board1, board2, board3 | 3, 7, 8 | Editorial Board | Vote series |
| mangaka1 | 4 | Mangaka | Series, task, wallet, team |
| assistant1 | 5 | Assistant | Task, profile, portfolio |
| assistant_pending | 6 | Assistant Pending | **Không login được** |

### Dữ liệu seed có sẵn

| Entity | Id | Status | Ghi chú |
|--------|-----|--------|---------|
| Series | 4 | Pending_Approval | Editor submit-to-board |
| Series | 5 | Pending_Board_Vote | Board vote |
| Series | 2, 3 | Fund_Pending | Tạo HĐ + accept-fund |
| Task | 3 | Submitted | Mangaka approve/reject |
| Task | 6 | Disputed | Editor resolve |

**Test tự động:** `node D:\code_du_an_swp\test-all-endpoints.js`

### SQL nhanh — xem status

```sql
-- Series
SELECT Id, Title, Status, ApprovedProductionBudget, UpdateAt
FROM Series ORDER BY Id DESC;

-- Task
SELECT Id, Status, ExtensionStatus, AssistantId, PaymentAmount
FROM Tasks ORDER BY Id DESC;

-- Board vote
SELECT SeriesId, BoardMemberId, VoteType, RecommendedBudget
FROM BoardVote ORDER BY SeriesId, BoardMemberId;

-- User
SELECT UserId, UserName, RoleId, Status FROM [User];

-- Wallet
SELECT UserId, SetupFundBalance, WithdrawableBalance, LockedFund
FROM Wallet WHERE UserId IS NOT NULL;

-- Notification (mới nhất)
SELECT TOP 20 UserId, Type, IsRead, LEFT(Content,80) Content, CreateAt
FROM Notification ORDER BY CreateAt DESC;
```

---

## 1. Auth

| API | Role | DB thay đổi |
|-----|------|-------------|
| POST `/api/auth/login` | Public | Không đổi status; tạo `RefreshToken` |
| POST `/api/auth/register` | Public | `[User].Status = Pending` (Assistant) |
| POST `/api/auth/logout` | Login | Revoke refresh token |

**Test:** `assistant_pending` login → lỗi chờ duyệt.  
Admin `POST /api/admin/users/6/approve` → `[User].Status = Active`.

---

## 2. Series + Reviews + BoardVotes (luồng quan trọng nhất)

### Sơ đồ status `Series.Status`

```
Draft
  → POST /api/series/{id}/submit-review (mangaka1)
  → Pending_Approval

Pending_Approval
  → POST /api/reviews/series/{id}/submit-to-board (editor1)
  → Pending_Board_Vote
  → POST /api/reviews/series/{id}/require-revision (editor1)
  → Draft

Pending_Board_Vote
  → POST /api/series/{id}/vote (board1,2,3…)
  → Fund_Pending (đủ Approve) HOẶC Rejected (đủ Reject)

Fund_Pending
  → Admin POST /api/admin/contracts (có HĐ)
  → POST /api/series/{id}/accept-fund (mangaka1)
  → Active (+ cộng tiền SetupFundBalance)
  → POST /api/series/{id}/decline-fund
  → Draft (từ chối nhận vốn)
```

### Từng bước test

| # | API | Login | Trước | Sau (DB) |
|---|-----|-------|-------|----------|
| 1 | `POST /api/series` | mangaka1 | — | `Series.Status = Draft` |
| 2 | `POST /api/series/{id}/submit-review` | mangaka1 | Draft | **`Pending_Approval`** |
| 3 | `GET /api/reviews/series/pending` | editor1 | — | Chỉ thấy `Pending_Approval` |
| 4 | `POST /api/reviews/series/{id}/submit-to-board` | editor1 | Pending_Approval | **`Pending_Board_Vote`**; xóa `BoardVote` cũ nếu `clearVotesOnResubmit=true` |
| 5 | `GET /api/votes/pending` | board1 | — | Thấy series `Pending_Board_Vote` |
| 6 | `POST /api/series/{id}/vote` | board1,2,3 | Pending_Board_Vote | Thêm row `BoardVote`; khi đủ ngưỡng → **`Fund_Pending`** hoặc **`Rejected`** |
| 7 | `POST /api/admin/contracts` | admin | Fund_Pending | `Contract.Status = Active` |
| 8 | `POST /api/series/{id}/accept-fund` | mangaka1 | Fund_Pending + có HĐ | **`Active`**; `Wallet.SetupFundBalance` tăng |

**SQL sau vote:**

```sql
SELECT Id, Title, Status, ApprovedProductionBudget FROM Series WHERE Id = @seriesId;
SELECT * FROM BoardVote WHERE SeriesId = @seriesId;
```

**Body vote board:**

```json
POST /api/series/{id}/vote
{ "voteChoice": "Approve", "recommendedBudget": 100000000, "comment": "ok" }
```

**Body submit-to-board:**

```json
POST /api/reviews/series/{id}/submit-to-board
{ "editorRecommendedBudget": 100000000, "notes": "dat" }
```

> **Lưu ý:** 2 API Admin `/escalated` và `/resolve` đã comment — không test.

---

## 3. Tasks

### Sơ đồ `Tasks.Status`

```
(Draft nội bộ ngắn) → Pending
  → POST /api/tasks/{id}/accept (assistant1)
  → In_Progress
  → POST /api/tasks/{id}/submit
  → Submitted
  → POST /api/tasks/{id}/approve (mangaka1)
  → Approved (+ chuyển escrow → ví Assistant)
  → POST /api/tasks/{id}/reject
  → Revision (escrow vẫn khóa)
  → POST /api/tasks/{id}/emergency-cancel
  → Cancelled (+ hoàn escrow)
```

### `Tasks.ExtensionStatus`

| API | Sau |
|-----|-----|
| POST `/api/tasks/{id}/request-extension` | `ExtensionStatus = Pending` |
| POST `/api/tasks/{id}/extension-approval` approve | `ExtensionStatus = Approved`, deadline tăng |
| POST `/api/tasks/{id}/extension-approval` reject | `ExtensionStatus = Rejected` |

### Test + SQL

| API | Login | DB |
|-----|-------|-----|
| POST `/api/tasks` | mangaka1 | `Status=Pending`, `Wallet.LockedFund` tăng |
| POST `/api/tasks/{id}/accept` | assistant1 | **`In_Progress`**, `Page.Status` có thể `InProgress` |
| POST `/api/tasks/{id}/submit` | assistant1 | **`Submitted`**, thêm `TaskVersion` |
| POST `/api/tasks/{id}/approve` | mangaka1 | **`Approved`**, Assistant wallet tăng |
| POST `/api/tasks/{id}/reject` | mangaka1 | **`Revision`** |

```sql
SELECT Id, Status, ExtensionStatus, AssistantId, PaymentAmount, Deadline
FROM Tasks WHERE Id = @taskId;
SELECT TaskId, VersionNumber, Status FROM TaskVersion WHERE TaskId = @taskId;
```

---

## 4. Wallets

| API | Login | DB |
|-----|-------|-----|
| GET `/api/wallets/me` | mangaka1 / assistant1 | Đọc `Wallet` |
| POST `/api/wallets/deposit` | mangaka1 | `Transaction.Status = Pending` → VNPay → `Success`; `WithdrawableBalance` tăng |
| POST `/api/wallets/withdraw` | mangaka1 | `Transaction.Status = Pending`; tiền khóa `LockedWithdrawable` |
| GET `/api/wallets/withdraw/pending` | admin | Danh sách chờ duyệt |
| POST `/api/wallets/withdraw/{id}/approve` | admin | **`Transaction.Status = Success`**; trừ ví |

```sql
SELECT * FROM [Transaction] WHERE UserId = @userId ORDER BY CreateAt DESC;
SELECT * FROM Wallet WHERE UserId = @userId;
```

---

## 5. Disputes

| API | Login | DB |
|-----|-------|-----|
| GET `/api/disputes` | Editor/Admin | Đọc `DisputeLog` |
| GET `/api/disputes/{taskId}` | — | Chi tiết tranh chấp task |
| POST `/api/disputes/{taskId}/resolve` | Editor | Chia % escrow; cập nhật dispute + wallet |

```sql
SELECT * FROM DisputeLog WHERE TaskId = @taskId;
```

---

## 6. Reconciliation

| API | Login | DB |
|-----|-------|-----|
| GET `/api/admin/reconciliation` | admin | Báo cáo đối soát |
| POST `/api/admin/reconciliation/import-csv` | admin | So khớp `Transaction` với CSV VNPay |

*(Route trùng prefix admin — test qua Swagger port 5010.)*

---

## 7. Reviews (Chapter)

| API | Login | Trước → Sau `Chapter.Status` |
|-----|-------|------------------------------|
| POST `/api/chapters/{id}/submit-for-review` | mangaka1 | Draft/In Production → **`Pending_Review`** |
| GET `/api/reviews/chapters` | editor1 | List chapter chờ duyệt |
| POST `/api/reviews/chapters/{id}/approve` | editor1 | → **`Approved`** (+ Genkouryo payout) |
| POST `/api/reviews/chapters/{id}/revision` | editor1 | → **`Revision`** |
| POST `/api/reviews/chapters/{id}/reject` | editor1 | → **`Rejected`** |

```sql
SELECT Id, SeriesId, ChapterNumber, Status, ValidPageCount FROM Chapter WHERE Id = @chapterId;
```

---

## 8. Pages + Publishing

| API | Login | DB |
|-----|-------|-----|
| GET `/api/pages/{id}/layers` | mangaka/assistant/editor | Đọc layers |
| GET `/api/pages/{pageId}/regions` | mangaka/assistant/editor | Đọc `Region` |
| POST `/api/pages/{id}/mark-ready` | mangaka1 | `Page.Status` → **`Composited`** (khi đủ layer) |
| POST `/api/pages/{id}/replace-image` | mangaka1 | Đổi URL ảnh page |
| GET `/api/publishing/schedule` | Public/login | Lịch xuất bản |
| PUT `/api/publishing/schedule/{id}` | Admin/Editor | Cập nhật lịch |
| POST `/api/publishing/schedule/{id}/publish` | — | `Chapter.Status` → **`Published`** |

---

## 9. SeriesTeam

| API | Login | DB `Series_Assistant.Status` |
|-----|-------|--------------------------------|
| GET `/api/series/{id}/team` | any login | Đọc team |
| POST `/api/series/{id}/team/invite` | mangaka1 | **`Pending`** |
| POST `/api/series/{id}/team/respond` accept | assistant1 | **`Active`** |
| POST `/api/series/{id}/team/respond` decline | assistant1 | **`Removed`** |
| DELETE `/api/series/{id}/team/{assistantId}` | mangaka1 | **`Removed`** |

```sql
SELECT * FROM Series_Assistant WHERE SeriesId = @seriesId;
```

---

## 10. Notifications

| API | DB |
|-----|-----|
| GET `/api/notifications` | Đọc theo UserId login |
| GET `/api/notifications/unread-count` | Count `IsRead=0` |
| PATCH `/api/notifications/{id}/read` | **`IsRead = 1`** |
| POST `/api/notifications/mark-all-read` | Tất cả user → `IsRead=1` |

**Sau mỗi luồng lớn** (submit series, vote, task approve…) kiểm tra thêm bảng `Notification`.

---

## 11. Rankings

| API | Login | DB |
|-----|-------|-----|
| POST `/api/rankings` | Admin/Editor | Thêm `RankingRecord` |
| GET `/api/rankings` | — | Đọc bảng xếp hạng |
| POST `/api/ranking/votes` | board | Nhập phiếu độc giả kỳ xếp hạng |

```sql
SELECT * FROM RankingRecord ORDER BY Period DESC;
```

---

## 12. Assistants / Portfolio / Profile

| API | Login | DB |
|-----|-------|-----|
| GET `/api/Assistants` | Public/list | `[User]` role Assistant |
| GET `/api/assistant/profile` | assistant1 | `AssistantProfile` |
| PUT `/api/assistant/profile` | assistant1 | Cập nhật profile |
| GET/POST/PUT/DELETE `/api/assistant/portfolio/samples` | assistant1 | `PortfolioSample` |
| GET `/api/assistant/portfolio/stats` | assistant/mangaka | Thống kê portfolio |

---

## 13. Contracts (Admin + Mangaka flow)

| API | Login | DB |
|-----|-------|-----|
| POST `/api/admin/contracts` | admin | `Contract.Status = Active` |
| PUT `/api/admin/contracts/{id}` | admin | Tạo `ContractAddendum` (đổi giá genkouryo) |
| GET `/api/contracts` | admin | List HĐ |

---

## 14. Thứ tự test gợi ý (1 lần chạy end-to-end)

1. **Auth** — login từng role  
2. **Series mới** — mangaka tạo → submit → editor submit-to-board  
3. **Vote** — 3 board vote → check `Fund_Pending`  
4. **Contract + accept-fund** — admin tạo HĐ → mangaka accept → **`Active`**  
5. **Team** — invite assistant → accept  
6. **Task** — tạo → accept → submit → approve  
7. **Chapter** — tạo chapter/pages → submit-for-review → editor approve  
8. **Wallet** — GET me; (tuỳ chọn deposit/withdraw)  
9. **Notifications** — GET sau mỗi bước  
10. **Rankings** — POST + GET  

---

## 15. Bảng tra status nhanh

| Bảng | Cột Status | Các giá trị hay gặp |
|------|------------|---------------------|
| Series | Status | Draft, Pending_Approval, Pending_Board_Vote, Fund_Pending, Rejected, Active, Cancelled |
| Tasks | Status | Pending, In_Progress, Submitted, Approved, Revision, Cancelled |
| Tasks | ExtensionStatus | None, Pending, Approved, Rejected |
| Chapter | Status | Draft, Pending_Review, Approved, Revision, Rejected, Published |
| Page | Status | Pending, InProgress, Composited |
| [User] | Status | Pending, Active, Rejected, Locked |
| Series_Assistant | Status | Pending, Active, Removed |
| [Transaction] | Status | Pending, Success, Failed |
| Contract | Status | Active |

---

*Tài liệu test nội bộ — cập nhật khi đổi API.*
