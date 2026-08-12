# Software Requirements Specification
## for
## MCWPMS — Hệ thống Quản lý Quy trình Sáng tác & Xuất bản Truyện tranh (Inku)

**Version 1.0 approved**

**Prepared by:** Nhóm SWP391 — Lê Trung Kiên và các thành viên  
**Organization:** FPT University / Nhóm dự án SWP391  
**Date created:** 16/07/2026

---

## Revision History

| Name | Date | Reason For Changes | Version |
|------|------|-------------------|---------|
| Nhóm SWP391 | 16/07/2026 | Khởi tạo SRS từ tài liệu nghiệp vụ `SRS.md` | 1.0 |

---

## 1. Introduction

Tài liệu này mô tả các yêu cầu phần mềm (Software Requirements Specification — SRS) cho hệ thống **MCWPMS** (Manga Creation Workflow & Publishing Management System), thương mại hóa dưới tên **Inku**. Tài liệu được tổ chức theo template SRS chuẩn, dùng làm căn cứ thiết kế, phát triển, kiểm thử và nghiệm thu.

### 1.1 Purpose

Mục đích của SRS:
- Xác định đầy đủ yêu cầu chức năng và phi chức năng của hệ thống MCWPMS.
- Làm tài liệu tham chiếu cho Developer, Tester, PM và hội đồng nghiệm thu.
- Mô tả 5 vai trò người dùng, 7 luồng nghiệp vụ chính và quy tắc nghiệp vụ bắt buộc.

**Đối tượng đọc:** Lập trình viên Backend/Frontend, QA, Product Owner, giảng viên hướng dẫn, hội đồng bảo vệ đồ án.

**Sản phẩm phần mềm:** Web application gồm Frontend (React), API Gateway (Ocelot), Backend (.NET 8), AI Vision Service (Python FastAPI), cơ sở dữ liệu SQL Server.

### 1.2 Document Conventions

- **Mã yêu cầu chức năng:** `F{x}.{y}` (ví dụ F5.3 = Admin nhập đơn giá trang gốc).
- **Mã quy tắc nghiệp vụ:** `Axx` (Account), `Fxx` (Funding), `Txx` (Task), `Gxx` (Genkouryo).
- **Trạng thái:** Viết theo enum trong hệ thống (ví dụ `Pending`, `Active`, `Fund_Pending`).
- **API:** Route Presentation `http://host:5010/api/...`; qua Gateway `http://host:5000/api/v1/...`.
- **Response chuẩn:** `ApiResponse<T>` với `success`, `statusCode`, `message`, `data`, `errors`.
- **Ưu tiên:** High / Medium / Low (ghi trong từng System Feature).

### 1.3 Project Scope

MCWPMS hỗ trợ toàn bộ vòng đời sản xuất truyện tranh số:
1. Onboarding tài khoản (Admin tạo Mangaka/Editor/Board; Assistant tự đăng ký).
2. Mangaka tạo series, nộp duyệt, nhận ngân sách sản xuất.
3. Thuê Assistant qua Task + ký quỹ (Escrow).
4. Biên tập QC chương, thanh toán nhuận bút (Genkouryo).
5. Hội đồng biểu quyết, xếp hạng, hủy truyện (Axing).
6. Ví điện tử nội bộ + VNPay Sandbox (nạp/rút/đối soát).
7. Tích hợp AI (phân vùng khung, tô màu, gợi ý thể loại).

**Phạm vi ngoài (Out of scope):** Thanh toán VNPay production thật; ứng dụng đọc truyện cho độc giả cuối (chỉ mô phỏng xuất bản); quản lý in ấn vật lý.

### 1.4 References

| Tài liệu | Vị trí |
|----------|--------|
| SRS nghiệp vụ chi tiết (AI/Dev) | `BE-SWP391/SRS.md` |
| Hướng dẫn API test | `BE-SWP391/Docs/API-TEST-NHAP-LIEU.md` |
| README kỹ thuật | `BE-SWP391/README.md` |
| GEMINI / quy tắc code | `BE-SWP391/GEMINI.md` |
| Gateway routes | `BE-SWP391/GatewayAPI/ocelot.json` |

---

## 2. Overall Description

### 2.1 Product Perspective

MCWPMS là hệ thống web quản lý quy trình nội bộ của nhà xuất bản truyện tranh. Kiến trúc microservice nhẹ:

```
[Browser/FE] → [Gateway :5000] → [Manga API :5010] → [SQL Server]
                                      ↓
                              [AI Vision :8000]
                                      ↓
                              [VNPay Sandbox / SMTP]
```

Hệ thống tích hợp SignalR cho thông báo realtime; static file phục vụ ảnh upload/composite.

### 2.2 User Classes and Characteristics

| Vai trò | Mô tả | Đăng ký |
|---------|-------|---------|
| **System Admin** | Quản trị user, hợp đồng, đối soát, dashboard | Admin tạo |
| **Tantou Editor** | QC bản thảo, duyệt chương, giải quyết tranh chấp | Admin tạo |
| **Editorial Board** | Biểu quyết series, xếp hạng, hủy truyện | Admin tạo |
| **Mangaka** | Tác giả chính; tạo series, giao task, ví | Admin tạo (offline MOU) |
| **Assistant** | Trợ lý vẽ; nhận task, nộp PNG | **Tự đăng ký** → Admin duyệt |

Phân quyền **RBAC** qua JWT claim `Role`.

### 2.3 Operating Environment

| Thành phần | Yêu cầu |
|------------|---------|
| Server | Windows/Linux; Docker Desktop (tùy chọn cho AI) |
| Backend | .NET 8, Kestrel port 5010 |
| Gateway | .NET 8, port 5000 |
| Database | SQL Server (local hoặc Azure VM) |
| AI Service | Python 3.10+, FastAPI/Uvicorn port 8000 |
| Frontend | Node.js, Vite dev :5173 |
| Triển khai demo | `http://4.216.217.194` (nginx + BE + AI) |

### 2.4 Design and Implementation Constraints

- Kiến trúc 4 tầng: Presentation → Application → Domain → Infrastructure.
- DTO: **1 class = 1 file**; Validator FluentValidation.
- Controller mỏng; logic nghiệp vụ trong Service; Repository qua `IUnitOfWork`.
- Phân trang: `PagedRequest` + `PagedResult<T>` (max pageSize 50).
- Message API **tiếng Việt**.
- **Không** có entity Team/Group trong DB (quy tắc A02).
- Giao dịch tài chính bọc trong DB Transaction (ACID).
- Route mới phải thêm vào `ocelot.json` và `ocelot.Development.json`.

### 2.5 Assumptions and Dependencies

- VNPay Sandbox hoạt động cho Deposit/Withdraw.
- SMTP (Gmail App Password) cấu hình qua `EmailSettings` để gửi mail kích hoạt/OTP.
- AI Docker chạy port 8000; BE cấu hình `AiVision:BaseUrl`.
- Ảnh task bắt buộc PNG nền trong suốt.
- Mangaka đã ký MOU offline trước khi Admin tạo tài khoản.

---

## 3. System Features

### 3.1 System Feature: Quản lý tài khoản & Onboarding (F5.1, F5.2, Luồng 1)

**Priority:** High

**Description:** Admin tạo tài khoản Editor/Board/Mangaka; Assistant tự đăng ký và chờ duyệt; gửi email thông tin đăng nhập.

**Stimulus/Response Sequences:**
1. Admin đăng nhập → mở Quản lý người dùng → Tạo người dùng → nhập role, email, penName (Mangaka) → Hệ thống tạo Active + gửi email mk tạm.
2. Assistant Register → nhận OTP email → xác nhận → status Pending → Admin approve → Active → login.

**Functional Requirements:**
- FR-3.1.1: `POST /api/admin/users` — Admin tạo user roleId 2/3/4.
- FR-3.1.2: `GET /api/admin/users` — lọc theo role, status, search, phân trang.
- FR-3.1.3: `GET /api/admin/users/pending` — danh sách Assistant chờ duyệt.
- FR-3.1.4: `POST /api/admin/users/{id}/approve` — duyệt Assistant.
- FR-3.1.5: `POST /api/admin/users/{id}/reject` — từ chối.
- FR-3.1.6: `POST /api/admin/users/{id}/lock` / `unlock` — khóa/mở khóa (F5.2).
- FR-3.1.7: `POST /api/auth/register` — Assistant đăng ký + OTP.
- FR-3.1.8: `POST /api/auth/login` — chỉ user Active mới login.
- FR-3.1.9: Chỉ Assistant được tự đăng ký (quy tắc A01).

**Acceptance Criteria:** Tài khoản lưu đúng status; email/OTP gửi (hoặc log DEBUG khi SMTP chưa cấu hình); JWT chứa đúng Role.

**Gateway:** `/api/v1/admin/users/{everything}` → `/api/admin/users/{everything}`

---

### 3.2 System Feature: Dashboard thống kê Admin (F5.7)

**Priority:** High

**Description:** Bảng điều khiển tổng quan: số user theo role, series, giao dịch, hoạt động gần đây.

**Stimulus/Response Sequences:**
1. Admin login → mở Bảng tin/Dashboard → hệ thống trả stats realtime.

**Functional Requirements:**
- FR-3.2.1: `GET /api/dashboard/admin` — Admin dashboard (F5.7).
- FR-3.2.2: `GET /api/dashboard/stats` — stats theo role (Admin/Board/Editor/Mangaka).
- FR-3.2.3: Hiển thị: tổng user, pending approvals, series, transactions.

**Acceptance Criteria:** Số liệu khớp DB; cập nhật khi có thay đổi dữ liệu.

**Gateway:** `/api/v1/dashboard/{everything}` → `/api/dashboard/{everything}`

---

### 3.3 System Feature: Quản lý hợp đồng & BaseGenkouryoPrice (F5.3, F5.5)

**Priority:** High

**Description:** Admin tạo hợp đồng sau khi Board duyệt series; lưu đơn giá trang gốc; cập nhật giá qua phụ lục (không sửa ngược giá gốc).

**Stimulus/Response Sequences:**
1. Series ở `Fund_Pending` → Admin mở Hợp đồng → chọn series → nhập `baseGenkouryoPrice` → tạo HĐ.
2. Cần đổi giá → Admin tạo ContractAddendum → giá mới chỉ áp dụng chương tạo sau mốc hiệu lực.

**Functional Requirements:**
- FR-3.3.1: `GET /api/admin/contracts/series` — series chờ/đã có HĐ.
- FR-3.3.2: `POST /api/admin/contracts` — tạo HĐ + `BaseGenkouryoPrice` (F5.3).
- FR-3.3.3: `PUT /api/admin/contracts/{contractId}` — tạo `ContractAddendum` (F5.5).
- FR-3.3.4: Validator kiểm tra seriesId, giá > 0.
- FR-3.3.5: Không cho sửa trực tiếp giá gốc khi đã có addendum (SRS F5.5).

**Acceptance Criteria:** Giá gốc lưu trên `Contract`; addendum lưu `NewGenkouryoPrice` + `EffectiveDate`; Genkouryo payout dùng giá đúng mốc thời gian.

**Gateway:** `/api/v1/admin/contracts/{everything}` → `/api/admin/contracts/{everything}`

---

### 3.4 System Feature: Đối soát VNPay Deposit/Withdraw (F5.6)

**Priority:** High

**Description:** Admin đối chiếu giao dịch nạp/rút trên hệ thống với dữ liệu VNPay qua `ReferenceCode`.

**Stimulus/Response Sequences:**
1. Admin mở Đối soát giao dịch → chọn khoảng ngày / mã tham chiếu → hệ thống trả danh sách Matched/Mismatch/Missing/Pending.

**Functional Requirements:**
- FR-3.4.1: `GET /api/admin/reconciliation` — query `from`, `to`, `status`, `referenceCode`.
- FR-3.4.2: So khớp `Transaction.ReferenceCode` với bản ghi VNPay.
- FR-3.4.3: Phân loại: Matched, Mismatch, Missing, Pending.
- FR-3.4.4: Lọc type Deposit, Withdrawal, Production_Funding, Platform_TopUp.

**Acceptance Criteria:** Phát hiện giao dịch lệch trạng thái; summary đúng số lượng từng loại.

**Gateway:** `/api/v1/admin/reconciliation/{everything}` → `/api/admin/reconciliation/{everything}`

---

### 3.5 System Feature: Phê duyệt Series & Cấp ngân sách (F1.1–F1.3, F4.1–F4.2, F5.4, Luồng 2)

**Priority:** High

**Description:** Mangaka tạo series Draft → submit → Editor đánh giá → Board biểu quyết → Fund_Pending → Admin tạo HĐ → Mangaka Accept Fund → cấp tiền vào `SetupFundBalance`.

**Functional Requirements:**
- FR-3.5.1: Mangaka `POST` tạo series (Draft).
- FR-3.5.2: `Submit for review` → `Pending_Approval`.
- FR-3.5.3: Board vote Approve/Reject/Abstain + ngưỡng % + Tie Policy + AutoResolve 48h.
- FR-3.5.4: `POST /api/series/{id}/accept-fund` — Mangaka xác nhận → `In Production` + Funding (F5.4).

**Acceptance Criteria:** Trạng thái series chuyển đúng; ngân sách = trung bình phiếu Approve; tiền vào ví SetupFundBalance.

---

### 3.6 System Feature: Task, Escrow & Thuê Assistant (F2.1–F2.5, Luồng 3)

**Priority:** High

**Description:** Mangaka upload trang, khoanh vùng Canvas, giao task; khóa tiền escrow; Assistant nộp PNG; duyệt/tranh chấp.

**Functional Requirements:**
- FR-3.6.1: Tạo task chỉ khi đủ số dư (T01).
- FR-3.6.2: Lock tiền ưu tiên SetupFundBalance rồi WithdrawableBalance (F03).
- FR-3.6.3: Assistant upload PNG transparent (F2.8).
- FR-3.6.4: Auto-approve sau 3 ngày (T04); auto-refund trễ 3 ngày (T03a).
- FR-3.6.5: Dispute — Editor phân chia % escrow (F3.7, T06).

**Acceptance Criteria:** Không overdraft ví; escrow unlock/transfer đúng; TaskVersion lưu lịch sử (T07).

---

### 3.7 System Feature: Biên tập, Genkouryo & Xuất bản (F3.1–F3.6, G02–G03, Luồng 4)

**Priority:** High

**Description:** Editor QC chương, annotation lỗi, duyệt ValidPageCount, tự động trả nhuận bút.

**Functional Requirements:**
- FR-3.7.1: Nhuận bút = Đơn giá trang × ValidPageCount (G02).
- FR-3.7.2: Editor override ValidPageCount trên QC Checklist.
- FR-3.7.3: Tự động cộng WithdrawableBalance khi duyệt chương (G03).

---

### 3.8 System Feature: Xếp hạng & Axing (F4.4–F4.6, Luồng 5)

**Priority:** Medium

**Functional Requirements:**
- FR-3.8.1: Board nhập vote data / ranking.
- FR-3.8.2: Axing → `Cancelled` + cleanup task (T05).

---

### 3.9 System Feature: Ví & VNPay (F1.7–F1.9, Luồng 6)

**Priority:** High

**Functional Requirements:**
- FR-3.9.1: Deposit/Withdraw qua VNPay Sandbox + ReferenceCode (F04).
- FR-3.9.2: Hai số dư: SetupFundBalance (không rút) và WithdrawableBalance.

---

### 3.10 System Feature: Tích hợp AI (Luồng 7)

**Priority:** Medium

**Functional Requirements:**
- FR-3.10.1: `POST /api/ai/segment` — YOLO phân vùng khung.
- FR-3.10.2: `POST /api/ai/colorize` — U-Net tô màu.
- FR-3.10.3: `POST /api/ai/suggest-tags` — Gemini gợi ý thể loại.

**Dependency:** AiVisionService port 8000; `AiVision:BaseUrl` trên BE.

---

## 4. Data Requirements

### 4.1 Logical Data Model (tóm tắt)

Thực thể chính: `User`, `Role`, `Series`, `Chapter`, `Page`, `Tasks`, `TaskVersion`, `Wallet`, `Transaction`, `Contract`, `ContractAddendum`, `BoardVote`, `RankingRecord`, `Annotation`, `Notification`, `AssistantProfile`.

Quan hệ: Mangaka 1-N Series; Series 1-N Chapter; Chapter 1-N Page; Mangaka 1-N Tasks; Task 1-N TaskVersion; User 1-1 Wallet; Contract 1-N ContractAddendum.

### 4.2 Data Dictionary (trích yếu)

| Entity | Field quan trọng | Ý nghĩa |
|--------|------------------|---------|
| User | Status | Pending / Active / Rejected / Locked |
| Series | Status | Draft → Pending_Approval → Pending_Board_Vote → Fund_Pending → In Production → Active / Rejected / Cancelled |
| Contract | BaseGenkouryoPrice | Đơn giá trang gốc (VND) |
| ContractAddendum | NewGenkouryoPrice | Giá mới từ mốc EffectiveDate |
| Transaction | ReferenceCode | Mã đối soát VNPay |
| Wallet | SetupFundBalance | Vốn sản xuất (không rút) |
| Wallet | WithdrawableBalance | Số dư được rút |

### 4.3 Reports

- Dashboard Admin: thống kê user/series/transaction.
- Reconciliation: báo cáo Matched/Mismatch.
- Ranking board: bảng xếp hạng theo kỳ.

### 4.4 Data Acquisition, Integrity, Retention, and Disposal

- Upload ảnh lưu `wwwroot/uploads` hoặc cloud storage (Minio/Firebase tùy cấu hình).
- Giao dịch ví dùng transaction DB; không xóa cứng lịch sử Transaction.
- TaskVersion giữ toàn bộ phiên bản nộp bài.

---

## 5. External Interface Requirements

### 5.1 User Interfaces

- Web SPA Inku: Admin, Editor, Board, Mangaka, Assistant dashboards.
- Canvas Viewer (Fabric.js): khoanh vùng, annotation QC.
- Swagger UI: `http://host:5010/swagger` (test API).

### 5.2 Software Interfaces

| Hệ thống | Giao thức | Mục đích |
|----------|-----------|----------|
| SQL Server | EF Core | Persistence |
| VNPay Sandbox | HTTP redirect/IPN | Deposit/Withdraw |
| AiVisionService | REST `api/v1/vision/*` | Segment/Colorize |
| Google Gemini | REST API | Suggest tags |
| SMTP (FluentEmail) | SMTP 587 | OTP, tài khoản mới |
| SignalR | WebSocket `/hubs/notification` | Thông báo realtime |

### 5.3 Hardware Interfaces

Không có yêu cầu phần cứng đặc biệt ngoài server chuẩn và trình duyệt hiện đại.

### 5.4 Communications Interfaces

- HTTPS/HTTP REST JSON.
- JWT Bearer authentication.
- CORS dynamic với `AllowCredentials` cho SignalR.
- Gateway Ocelot reverse proxy `/api/v1/*`.

---

## 6. Quality Attributes

### 6.1 Usability

- Giao diện tiếng Việt; message lỗi rõ ràng.
- Form validation phía client + FluentValidation server.

### 6.2 Performance

- Phân trang API max 50 bản ghi/trang.
- Eager loading cho Manga Viewer tránh N+1 query.
- AI segment timeout tối đa 5 phút.

### 6.3 Security

- RBAC JWT; mật khẩu BCrypt hash.
- Chỉ Active login; Locked/Rejected/Pending bị chặn.
- User secrets / env cho connection string, SMTP, VNPay.

### 6.4 Safety

Không áp dụng hệ thống an toàn vật lý.

### 6.5 Reliability & Maintainability

- Clean Architecture 4 tầng; feature folder.
- Husky pre-commit build.
- Health check: `/health`, AI `/healthcheck`.

---

## 7. Internationalization and Localization Requirements

- Ngôn ngữ giao diện và API message: **Tiếng Việt** (chính).
- Tiền tệ: **VND**.
- Múi giờ: UTC lưu DB; hiển thị theo client (+7).

---

## 8. Other Requirements

- Tuân thủ quy tắc Git: không `git add .`; không commit script secrets.
- Migration EF khi thêm cột (ví dụ AcceptanceCriteria trên Task).
- Triển khai Docker Compose: gateway, manga-api, ai-service, frontend.

---

## Appendix A: Glossary

| Thuật ngữ | Định nghĩa |
|-----------|------------|
| MCWPMS | Manga Creation Workflow & Publishing Management System |
| Mangaka | Tác giả truyện tranh chính |
| Assistant | Trợ lý vẽ thuê theo task |
| Genkouryo / Genkōūryō | Nhuận bút trang truyện |
| Escrow | Ký quỹ tiền task |
| Axing | Hủy xuất bản series xếp hạng thấp |
| MOU | Memorandum of Understanding — hợp đồng khung offline |
| SRS | Software Requirements Specification |

---

## Appendix B: Analysis Models

**Luồng nghiệp vụ chính (tham chiếu SRS.md mục 3):**
1. Onboarding & Account Creation  
2. Series Review & Production Funding  
3. Production & Hiring Assistants  
4. Editing, Genkouryou & Publishing  
5. Ranking & Axing  
6. Wallet & Payment Management  
7. AI Integration  

**Biểu quyết Hội đồng:** Two-gate (Editor → Board); BoardVotingConfig (ngưỡng %, Tie Policy, AutoResolveHours).

---

*Tài liệu này map nội dung từ `BE-SWP391/SRS.md` sang template `Software Requirements Specification Template (2).docx`. Copy từng mục vào Word tương ứng.*
