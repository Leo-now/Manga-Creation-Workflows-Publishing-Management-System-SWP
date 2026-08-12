# Software Requirements Specification

**FPT UNIVERSITY — HO CHI MINH CITY CAMPUS**

## Manga Creation Workflows & Publishing Management System (MCWPMS / Inku)

**Document type:** Software Requirements Specification (SRS)  
**Product name:** MCWPMS (Inku)  
**Prepared by:** SWP391 Group — Lê Trung Kiên and teammates  
**Organization:** FPT University  
**Date:** July 2026  
**Class:** SWT301-SE1923 / SWP391  
**Version:** 1.0

---

## Table of Contents

1. Project Context  
   1.1 Manga Industry Background  
   1.2 Problems  
   1.3 Systems Objectives  
   1.4 Core Platform Nature  
   1.5 Access Boundaries & User Group  
   1.6 Definitions, Acronyms, and Abbreviations  
2. Scope  
   2.1 In-Scope  
   2.2 Out of Scope  
3. Context Diagram  
4. Actors & Features  
   4.1 Mangaka  
   4.2 Assistant  
   4.3 Tantou Editor  
   4.4 Editorial Board  
   4.5 System Admin  
5. Main Flows  
   5.1 Create Mangaka Account  
   5.2 Register & Approval Assistant Account  
   5.3 Submit & Review a New Series  
   5.4 Task Assignment and Lock/Transfer Payment Processing  
   5.5 Edit Chapter & Disburse Royalties  
   5.6 Ranking & Maintaining Publication  
   5.7 Top-up, Withdrawal, and View Wallet Dashboard  
6. Business Rules  
   6.1 Account & Permission Rules  
   6.2 Review & Funding Rules  
   6.3 Task Management & Sub-Contract Rules  
   6.4 Review Genkōūryō Rules  
7. Technologies  
8. Data Model  
   8.1 Conceptual ERD  
   8.2 Logical ERD  
9. User Guide  
   9.1 System Overview  
   9.2 System Specification  
   9.3 Wallet & Payment Management  

---

# 1. Project Context

## 1.1 Manga Industry Background

The Japanese and global manga industries operate on a highly structured, collaborative production pipeline. Getting a manga from an artist's drawing board to final publication requires a strict sequential workflow involving several key stakeholders.

Within traditional publishing houses (such as Shueisha, Kodansha, etc.), this process follows these stages:

- **Creation & Delegation:** The lead Mangaka drafts the initial layouts (storyboards) and delegates tedious sub-tasks (drawing backgrounds, applying screen tones, adding special effects, basic color-filling) to a team of assistants.
- **Editorial Audit:** The assigned Tantou Editor supervises the Mangaka, reviewing page drafts for plot consistency, pacing, and visual quality.
- **Evaluation & Approval:** New series proposals must be formally reviewed and voted upon by the Editorial Board before getting approved for serialization.
- **Publication & Feedback:** Approved chapters are published in physical or digital magazines (Weekly/Monthly). Reader feedback and voting cards are compiled to track rankings.
- **Continuation Decision:** Series that consistently place low on reader ranking lists over several weeks face cancellation (axing).

## 1.2 Problems

Currently, manga production workflows rely heavily on legacy or fragmented communication tools, causing several operational inefficiencies:

- **Fragmented Collaboration Tools:** Mangakas and Assistants coordinate using unrelated platforms (Email, LINE chat, Dropbox, Google Drive), resulting in lost assets and severe communication gaps. Affected stakeholders: Mangaka, Assistant.
- **Lack of Progress Control:** Lead artists cannot easily monitor what percentage of a page an assistant has completed or identify which drawing pages are delayed. Affected stakeholders: Mangaka, Assistant.
- **Absence of Visual Review Tools:** Tantou Editors must print pages physically or write textual descriptions on flat PDFs to note mistakes, making it difficult to convey precise correction coordinates. Affected stakeholders: Tantou Editor.
- **Manual Evaluation Workflows:** The Editorial Board conducts offline meetings and uses paper ballots to vote on proposals. There is no centralized digital registry to log historical decision records. Affected stakeholders: Editorial Board.
- **Fragmented Reader Ranking Data:** Readers' physical vote cards are input manually by staff, leading to long data aggregation times and delayed decision-making. Affected stakeholders: Editorial Board.

**Consequence:** Frame partitioning (segmentation) and basic background color filling consume a substantial amount of an artist's creative time. The entire production chain lacks a centralized Single Source of Truth to track real-time progress and automate financial transactions.

## 1.3 Systems Objectives

- **Centralized Digital Workspace:** Build a unified web application that digitizes the entire manga pipeline from initial drafting, task delegation, and editorial reviews to voting and final publication.
- **Deep Learning Automation (AI):** Deploy artificial intelligence services to automate page-panel segmentation and assist in colorization, speeding up drawing times and optimizing artists' efforts.
- **Escrow Wallet Automation:** Automate Lock / Transfer / Unlock payment flows between Mangakas and Assistants, and automate Genkōūryō (manuscript fee) payouts after editorial approval.
- **Governance & Ranking:** Digitize Editorial Board voting, production funding decisions, ranking aggregation, and series cancellation (axing) workflows.

## 1.4 Core Platform Nature

- **B2B Workspace:** MCWPMS is NOT a public, mass-market manga reader website (B2C).
- **Digital Publishing Workspace:** It is a B2B Collaborative Workspace & Publishing Management Platform operating as the digital workspace for a publishing house. It coordinates remotely contracted Mangakas and enables those creators to safely hire and manage freelance Assistants.
- **Commercial name:** The product is also known as **Inku**.

## 1.5 Access Boundaries & User Group

The system strictly separates users into two distinct operational environments:

**1. Internal Group (Accounts created strictly by Admins)**

1. **System Admin:** Manages system parameters, assigns editors to Mangakas, configures core master catalogs, creates system credentials, manages contracts, and reconciles payments.
2. **Tantou Editor:** Direct employees of the publisher. Oversees specific authors, reviews manuscripts, tracks progress, and sets chapter deadlines.
3. **Editorial Board:** High-level executives of the publisher who vote on series approvals and monitor overall performance rankings.

**2. External Group (Interact via the platform)**

1. **Mangaka:** Lead artists signed under contract with the publisher. Accounts are created and activated by System Admins after offline MOU signing.
2. **Assistant:** Freelance graphic artists. This is the only role allowed to self-register (Signup) on the platform's landing page to apply for active drawing tasks and receive wages.

## 1.6 Definitions, Acronyms, and Abbreviations

| Acronym / Term | Definition |
| --- | --- |
| MCWPMS | Manga Creation Workflows & Publishing Management System |
| Inku | Commercial product name of MCWPMS |
| SAM | Segment Anything Model (used for smart canvas region selection) |
| Z-Index | Layer depth coordinate determining graphic placement order on canvas |
| Genkōūryō / Genkouryo | Standard page-rate fee paid to authors for manuscript submissions |
| RBAC | Role-Based Access Control |
| Escrow (Lock/Transfer/Unlock) | Temporary hold of task payment until approval, payout, or refund |
| SetupFundBalance | Non-withdrawable production budget pocket credited after contract signing |
| WithdrawableBalance | Withdrawable wallet pocket for Genkouryo and personal deposits |
| VNPay Sandbox | Simulated payment gateway used for deposit/withdraw demos |
| MOU | Memorandum of Understanding (offline contract baseline) |
| CCCD / CitizenId | National ID information required before contract generation |
| QC | Quality Control (Technical / Art / Content taxonomy) |

---

# 2. Scope

## 2.1 In-Scope

- **Account Management:** Profile setup, dashboard tracking, and Role-Based Access Control (RBAC) separating Internal and External roles.
- **Series & Manuscript Management:** Uploading and tracking draft chapters and manuscript packages.
- **Task & Assistant Management:** Canvas-based panel region selection, task division, escrow locking, and assistant verification.
- **Editing & Review:** Interactive visual canvas annotation, progress tracking, and deadline controls.
- **Editorial Board & Publishing:** Series defense voting, automated rankings, and publication calendar.
- **Wallet & Internal Payment:** Transactional Lock / Transfer / Unlock flows, Genkōūryō payouts, and VNPay Sandbox banking simulator.
- **AI Integration:** Deep learning microservice for auto-segmenting panels, auto-compositing layer submissions based on Z-indices, colorization assistance, and genre/tag suggestions.
- **Contracts & Reconciliation:** Contract templates, BaseGenkouryoPrice storage, ContractAddendum updates, and VNPay CSV reconciliation by ReferenceCode.
- **Notifications:** Real-time SignalR notifications for tasks, approvals, deadlines, rankings, and wallet events.

## 2.2 Out of Scope

- **B2C Reader Distribution Platform:** The platform is strictly an internal back-office collaborative workspace. It does not provide a public mass-market B2C web reader or mobile reading application for end-consumers.
- **Native Mobile Applications:** The system is built as a responsive web platform accessible via mobile browsers. Developing independent native iOS or Android mobile applications is out of scope.
- **Royalty Revenue Sharing (% of sales):** Tracking and calculating book sales or digital subscription royalty percentages is handled by external retail marketplaces and is not calculated inside this system's wallet logic.
- **Production Payment Gateway:** Real financial transaction processing over commercial credit cards or real bank accounts is out of scope. The internal wallet relies on a simulated VNPay Sandbox API strictly for demonstration of deposit and withdrawal workflows.
- **Offline Drawing Tools:** The system does not provide interactive painting, sketching, or canvas creation tools. Artists draw offline on local applications (e.g., Photoshop, Clip Studio Paint) and upload their raster graphic results.
- **Physical Print Production:** Offset printing, logistics, and warehouse management are outside system scope.

---

# 3. Context Diagram

The Context Diagram defines the system boundary, showing the external actors that interact with the system and the major data flows between them.

## 3.1 Textual Context Diagram Description

**System at the center:** MCWPMS (Inku)

**External human actors:**

| Actor | Primary interactions with MCWPMS |
| --- | --- |
| System Admin | Create/approve accounts; manage RBAC; create contracts & BaseGenkouryoPrice; create ContractAddendum; disburse/view funding logs; VNPay reconciliation; system dashboard |
| Tantou Editor | QC annotations; progress & deadline monitoring; submit series to Board; approve chapters (ValidPageCount); resolve disputes |
| Editorial Board | Vote on series; set/adjust publication schedule; input ranking vote data; view ranking board; cancel series (axing) |
| Mangaka | Upload manuscripts; create series & tasks; approve/reject assistant work; manage wallet (deposit/withdraw); track ranking |
| Assistant | Self-register; accept tasks; download resources; submit transparent PNG; request deadline extension; receive payment; withdraw earnings |

**External / supporting systems:**

| System | Direction | Data exchanged |
| --- | --- | --- |
| VNPay Sandbox | Bidirectional | Deposit/withdraw payment requests, callbacks, ReferenceCode, settlement CSV for reconciliation |
| AI Vision Service (YOLO / U-Net / Gemini) | Bidirectional | Panel segmentation coordinates, colorization previews, suggested genre tags |
| SMTP Email | Outbound | OTP, temporary passwords, account activation, contract/signing notifications |
| Cloud Storage (Firebase / MinIO) | Bidirectional | Manuscript pages, PNG layers, composite images, contract PDFs, resource folders |
| SQL Server | Internal supporting store | Persistent entities, ledger balances, audit history (inside system boundary as primary RDBMS) |

## 3.2 Sample Data Flows (Actors ↔ System)

- **Mangaka ↔ MCWPMS:** upload manuscripts; create tasks; approve work; view wallet; deposit/withdraw; accept/reject contracts.
- **Assistant ↔ MCWPMS:** register; accept tasks; submit PNG; receive payment; withdraw earnings; update specialty tags.
- **Tantou Editor ↔ MCWPMS:** QC annotations; approve chapters; resolve disputes; compile series evaluation profiles for the Board.
- **Editorial Board ↔ MCWPMS:** vote series; input ranking data; cancel series; modify publication schedule.
- **System Admin ↔ MCWPMS:** create accounts; contracts; reconciliation; dashboard; lock/unlock users.
- **MCWPMS ↔ VNPay:** deposit/withdraw initiation and status confirmation via ReferenceCode.
- **MCWPMS ↔ AI Vision:** segment panels; colorize; suggest tags.
- **MCWPMS ↔ SMTP:** send OTP and account information emails.
- **MCWPMS ↔ Cloud Storage:** store and retrieve images, PDFs, and resources.

## 3.3 Mermaid Context Diagram (paste/draw later)

```mermaid
flowchart LR
  Admin[System Admin]
  Editor[Tantou Editor]
  Board[Editorial Board]
  Mangaka[Mangaka]
  Assistant[Assistant]

  subgraph EXT[External Systems]
    VNPay[VNPay Sandbox]
    AI[AI Vision YOLO/U-Net/Gemini]
    SMTP[SMTP Email]
    Storage[Cloud Storage Firebase/MinIO]
  end

  subgraph SYS[MCWPMS / Inku]
    Core[Workflow + Wallet + RBAC]
    DB[(SQL Server)]
  end

  Admin -->|accounts, contracts, reconcile, dashboard| Core
  Editor -->|QC annotations, approve chapter, disputes| Core
  Board -->|vote series, ranking, cancel| Core
  Mangaka -->|manuscripts, tasks, approve work, wallet| Core
  Assistant -->|register, accept tasks, submit PNG, withdraw| Core

  Core <-->|deposit/withdraw + ReferenceCode| VNPay
  Core <-->|segment / colorize / tags| AI
  Core -->|OTP, credentials, notices| SMTP
  Core <-->|pages, PNG layers, PDFs| Storage
  Core <--> DB
```

**ASCII overview:**

```
                 System Admin
                      |
  Tantou Editor ----+ | +---- Editorial Board
                    | | |
                    v v v
  Mangaka -----> [ MCWPMS / Inku ] <----- Assistant
                    |  |  |  |
        +-----------+  |  |  +-----------+
        |              |  |              |
     VNPay          AI Vision         SMTP
   Sandbox        YOLO/U-Net/         Email
                      Gemini
                       |
                 Cloud Storage
                (Firebase/MinIO)
                       |
                   SQL Server
```

---

# 4. Actors & Features

## 4.1 Mangaka

Mangaka is the contracted lead author. The account is created by Admin after offline MOU signing. The Mangaka owns series, hires Assistants via escrow tasks, and receives Genkouryo after chapter approval.

| ID | Feature Name | Module | Description | Acceptance Criteria |
| --- | --- | --- | --- | --- |
| F1.1 | Create Series Profiles | Series | Enter name, genre, synopsis, upload sample artwork, and input Chapter 1 Production Budget (VND). | Series is saved with status Draft. |
| F1.2 | Submit Draft Manuscript | Series | Upload draft page images/PDF of the sample chapter. | Manuscript files are securely saved on Cloud Storage. |
| F1.3 | Submit for Review | Series | Transition Series status from Draft to Pending_Approval. | Assigned Editor receives a system Notification. |
| F1.4 | View Series Status | Series | Track review progress: Pending / Approved / Rejected / Fund_Pending / In Production / Cancelled. | Correct status updates display in real time. |
| F2.1 | Upload Manga Pages | Task Management | Upload individual drawing pages of a new chapter. | Page files render smoothly on the Canvas Viewer. |
| F2.2 | Canvas Region Selection | Task Management | Use the Region Selection Tool to highlight specific panel/drawing coordinates on a page. | Selected region coordinates are saved in JSON format. |
| F2.3 | Assign Tasks to Assistants | Task Management | Delegate the selected page region to an Assistant, configuring pay rate, Deadline, and Z-Index. | System locks the task fee in escrow (Lock) and notifies Assistants. |
| F2.4 | View Composited Canvas | Task Management | Preview the compiled manga page after Assistants submit completed artwork layers. | Composite image renders with correct layering and alignment. |
| F2.5 | Approve/Reject | Task Management | Approve assistant work, or Reject with a visual Canvas Annotation describing required corrections. | On Approve, locked funds Transfer to Assistant wallet; on Reject, funds remain Locked. |
| F1.5 | Track Series Ranking | Ranking | View series rank position on the periodic ranking board. | Charts/tables display correct, up-to-date data. |
| F1.6 | Receive Alert Notifications | Notification | Receive warning alerts when ranking falls low (axing risk). | System delivers push notifications in real time. |
| F1.7 | View Wallet Dashboard | Wallet | Monitor SetupFundBalance & WithdrawableBalance and transaction history. | Financial dashboard displays accurate, real-time ledger data. |
| F1.8 | Withdraw Funds | Wallet | Request payout from WithdrawableBalance to a bank account via VNPay Sandbox. | After successful sandbox transaction, withdrawable balance updates instantly. |
| F1.9 | Deposit Funds | Wallet | Deposit personal funds via VNPay Sandbox when additional capital is needed to hire assistants. | After successful sandbox payment, wallet balance is credited instantly. |
| F1.10 | Approve Deadline Extension | Task Management | Approve or Reject a task deadline extension request from an Assistant. | If approved: New Deadline = Original Deadline + Requested Days. |
| F2.13 | Manual Composite Tuning | Task Management | Drag and drop layers, rearranging Z-Index before saving the final manuscript page. | UI shows clear layer separation and adjusts without lag. |
| F2.14 | Set Absence Status | Task Management | Toggle user state to On_Leave (Absence/Emergency leave). | System freezes Auto-Approve countdown for active tasks to protect escrow funds. |

## 4.2 Assistant

Assistant is a freelance drawing helper. This is the only role allowed to self-register. Accounts start as Pending and become operational only after Admin approval.

| ID | Feature Name | Module | Description | Acceptance Criteria |
| --- | --- | --- | --- | --- |
| F2.6 | View Task Queue | Task Management | View assigned tasks; filter by Status; sort by Deadline/Priority. | Displays the user's correct workflow queue accurately. |
| F2.7 | Download Files & Resources | Task Management | Download original manuscript page (BaseLayer) and resource folder (brushes, style guides). | Files download intact without corruption. |
| F2.8 | Upload Drawing Submission | Task Management | Upload completed drawing file for the assigned region. | File must be transparent PNG; notification sent to Mangaka. |
| F2.9 | Track Completed Tasks | Income | View list and total number of Approved tasks grouped monthly. | Reporting dashboard displays accurate counts. |
| F2.10 | Track Income Statistics | Income | Monitor total earnings (sum of Payment_Amount) calculated monthly. | Income statistics chart displays data visually and accurately. |
| F2.11 | Manage Wallet | Wallet | View wallet balance, payment history, and request withdrawals via VNPay Sandbox. | Displayed balance matches ledger; sandbox withdrawals succeed. |
| F2.12 | Request Deadline Extension | Task Management | Submit a formal request for additional days to complete the assigned task. | Reason is mandatory; option active only when task is not Overdue. |
| F2.15 | Update Profile | Profile | Update SpecialtyTags and view historical performance metrics. | Specialty tags stored in AssistantProfile (JSON). |

## 4.3 Tantou Editor

Tantou Editor is the publisher staff member assigned to supervise specific Mangakas.

| ID | Feature Name | Module | Description | Acceptance Criteria |
| --- | --- | --- | --- | --- |
| F3.1 | Manga Viewer | Review | View the completed chapter; flip pages like a real reading experience. | Smooth render with Pan/Zoom. |
| F3.2 | Annotation QC Tool | Review | Mark error regions; classify by QC taxonomy: Technical, Art, Content. | Displays error coordinates and type; pages with errors flagged Invalid. |
| F3.3 | Manage Series Profile | Series | Compile series metrics to defend the project before the Editorial Board. | Generates evaluation report with Ranking and Engagement metrics. |
| F3.4 | Progress Dashboard | Review | Monitor production progress: Done, In-progress, Pending pages. | Progress dashboard updates in real time. |
| F3.5 | Deadline Tracking | Review | Monitor print-submission deadlines and warn lagging Mangakas. | Alert when remaining time is 2 days or less. |
| F3.6 | Approve Chapter | Review | Validate QC Checklist and finalize ValidPageCount / PageValidCount. | Chapter becomes Approved; Genkōūryō payout is triggered automatically. |
| F3.7 | Dispute Resolution | Task Management | Review version history and comments; decide 100% Assistant / 100% Mangaka / partial split. | Escrow Unlock/Transfer executes according to Editor split ratio. |

## 4.4 Editorial Board

Editorial Board members approve new series funding and monitor publication performance.

| ID | Feature Name | Module | Description | Acceptance Criteria |
| --- | --- | --- | --- | --- |
| F4.1 | View Pending Series | Publishing | Access series in Pending_Approval / Pending_Board_Vote with Editor evaluation profiles. | List view supports filter and search. |
| F4.2 | Cast Vote | Publishing | Vote Approve or Reject; when Approving, input proposed production budget (within 50%–150% of Mangaka estimate) and schedule comments. | One vote per member per series; budgets outside 50%–150% rejected. |
| F4.3 | Release Schedule Decision | Publishing | Assign Weekly, Bi-weekly, or Monthly publication schedule for approved series. | Schedule is permanently stored. |
| F4.4 | Input Vote Data | Ranking | Manually input or import reader voting card data from external channels. | Strict validation; records save successfully. |
| F4.5 | View Ranking Board | Ranking | View aggregated ranking dashboard after each voting cycle. | Ranking charts refresh immediately on data updates. |
| F4.6 | Cancel Series | Publishing | Vote to cancel serialization for consistently low-ranking series. | Series status becomes Cancelled; active-task cleanup and notifications run. |
| F4.7 | Modify Publication Status | Publishing | Change release schedule frequency or publication format (Weekly ⇔ Monthly). | Updates take effect instantly across the system. |

## 4.5 System Admin

System Admin manages platform configuration, onboarding, contracts, and financial reconciliation.

| ID | Feature Name | Module | Description | Acceptance Criteria |
| --- | --- | --- | --- | --- |
| F5.1 | Approve Accounts | User Management | Review Assistant portfolios and set account status to Active (or Rejected). | Users may log in only after status is Active. |
| F5.2 | Manage Permissions (RBAC) | User Management | Set role boundaries and access levels for Mangaka, Assistant, Editor, Board; lock/unlock users. | Users can only execute APIs mapped to JWT role claims. |
| F5.3 | Input Base Page Rate | User Management / Contracts | Save BaseGenkouryoPrice from MOU into Contract during contract setup. | Baseline price is saved and used for automated payout calculations. |
| F5.4 | Disburse Production Budget | Wallet | After Mangaka signs the contract, system credits approved startup budget into SetupFundBalance from Platform Treasury. | Funding transaction log is complete; Treasury balance deducted. |
| F5.5 | Update Contract Addendum | User Management | Record revised page rate in ContractAddendum. | New rate applies only to chapters created after modification timestamp (non-retroactive). |
| F5.6 | VNPay Reconciliation | Wallet | Cross-reference platform deposit/withdraw records with VNPay settlement CSV by ReferenceCode. | Flags mismatched transaction statuses for manual review. |
| F5.7 | View System Dashboard | Dashboard | View totals for users by role, series counts, wallet activity, and recent operations. | Statistics match database and refresh with new activity. |

---

# 5. Main Flows

## 5.1 Main Flow 1: Create Mangaka Account

**Purpose:** Onboard a contracted Mangaka after offline selection and MOU signing.

**Actors:** Scout (offline), System Admin, Mangaka, SMTP Email.

**Preconditions:** Offline evaluation completed; MOU signed with BaseGenkouryoPrice; CitizenId (CCCD) data available.

**Step-by-step:**

1. Author contacts publisher via Landing Page; Scout evaluates coachability, speed, teamwork, cultural fit, and commercial potential offline.
2. Parties sign an offline MOU fixing BaseGenkouryoPrice (VND/page).
3. Scout hands profile (including CCCD number, issue date, issue place) to System Admin.
4. Admin creates Mangaka account (F5.1, F5.2), assigns an Active Tantou Editor, and stores identity fields required for later contracts.
5. System generates a temporary password and sends login credentials via SMTP.
6. Mangaka logs in, changes password, optionally updates profile (phone, avatar, pen name), and begins using the platform.

**Postconditions:** Mangaka status = Active; AssignedEditorId is set; Mangaka can create Draft series but cannot submit for review without draft files (A03).

**Exceptions:** Missing CCCD blocks later contract creation (F05). Invalid Editor assignment is rejected (only Active Tantou Editor allowed).

## 5.2 Main Flow 2: Register & Approval Assistant Account

**Purpose:** Allow freelancers to self-register and become eligible for tasks after Admin review.

**Actors:** Assistant, System Admin, SMTP Email.

**Step-by-step:**

1. Assistant opens Landing Page and clicks Register (only role allowed to self-register — A01).
2. Assistant enters name, email, portfolio URL, and SpecialtyTags; completes OTP verification via SMTP if configured.
3. System stores account with Status = Pending (login blocked).
4. Admin reviews portfolio in Pending queue (F5.1).
5. Admin Approves → Status = Active and activation email is sent; or Rejects → Status = Rejected.
6. Approved Assistant logs in, updates profile/skills (F2.15), and can accept tasks.

**Postconditions:** Only Active Assistants can log in and appear in task matching.

**Exceptions:** Pending/Rejected/Locked accounts cannot authenticate. Admin may Lock an Active account later (F5.2).

## 5.3 Main Flow 3: Submit & Review a New Series

**Purpose:** Two-gate review — Editor gate then Board vote — followed by contract and production funding.

**Actors:** Mangaka, Tantou Editor, Editorial Board, System Admin, Cloud Storage.

**Step-by-step:**

1. Mangaka creates series profile (F1.1): title, genre, synopsis, artwork, Chapter 1 Production Budget.
2. Mangaka uploads draft manuscript/storyboard (F1.2) and submits for review (F1.3) → Status = Pending_Approval. System assigns Series.EditorId from Mangaka.AssignedEditorId.
3. **Gate 1 — Editor:** Editor reviews with Annotation QC (F3.1, F3.2). Reject returns to Mangaka for revision; Approve compiles evaluation profile and submits to Board (F3.3) → Pending_Board_Vote.
4. **Gate 2 — Board:** Members vote Approve/Reject (F4.1, F4.2). Approve votes include proposed budget within 50%–150% of estimate and preferred schedule. System aggregates votes using configured thresholds / chair weighting; may auto-resolve after AutoResolveHours (default 48h).
5. On Board approval → Status = Fund_Pending; schedule saved (F4.3). On rejection → Rejected (Mangaka may revise and resubmit).
6. Admin creates Contract from the single Active Contract Template, filling UserId, SeriesId, BaseGenkouryoPrice; system renders PDF to Cloud Storage with expiration (e.g., 7 days) (F5.3).
7. Mangaka reviews PDF and Signs or Rejects. On Sign: Contract = Active, Series = In Production; system auto-disburses approved budget into SetupFundBalance (F5.4).
8. If Mangaka rejects/expires contract and ContractRejectionCount reaches 3, Series becomes permanently Cancelled (F06).

**Postconditions:** Funded series is In Production with SetupFundBalance credited; Genkouryo baseline stored on Contract.

## 5.4 Main Flow 4: Task Assignment and Lock/Transfer Payment Processing

**Purpose:** Mangaka hires Assistants with escrow-protected payments.

**Actors:** Mangaka, Assistant, System (Wallet/Escrow), AI Vision (optional segmentation), Tantou Editor (disputes).

**Step-by-step:**

1. Mangaka uploads chapter pages (F2.1). Optionally AI Vision suggests panel regions (YOLO).
2. Mangaka selects regions on Fabric.js canvas (F2.2) and publishes tasks with description, PaymentAmount, Deadline, Z-Index (F2.3).
3. Wallet check (T01, F03): prioritize Lock from SetupFundBalance; if insufficient, Lock remainder from WithdrawableBalance. Overdraft prohibited. Insufficient balance → require Deposit (F1.9).
4. Task status = Pending; matching Assistants notified.
5. Assistant accepts task (F2.6), downloads BaseLayer/resources (F2.7). If no download within 24h, Mangaka may Emergency Cancel (T03b).
6. Assistant submits transparent PNG (F2.8). Optional deadline extension request (F2.12) → Mangaka Approve/Reject (F1.10); max 1 extension per task (T08).
7. When all regions complete, system auto-composites by Z-Index (G01). Mangaka may manually tune layers (F2.13).
8. Mangaka decision (F2.5):
   - **Approve:** Transfer escrow to Assistant wallet.
   - **Revision:** funds remain Locked; new TaskVersion saved (T07); deadline extended +24h/+48h (T02).
   - **Cancel:** Unlock escrow back to correct Setup/Withdrawable pockets (T10).
9. Background rules: Auto-Refund if overdue > 3 days without submission (T03a); Auto-Approve if Mangaka silent > 3 days (T04), frozen when On_Leave (F2.14).
10. Disputes escalate to Editor split resolution (F3.7 / T06).

**Postconditions:** Task ends in Approved / Cancelled / Closed; AssistantProfile metrics recalculated (T09).

## 5.5 Main Flow 5: Edit Chapter & Disburse Royalties

**Purpose:** Editorial QC of a completed chapter and automatic Genkouryo payout.

**Actors:** Mangaka, Tantou Editor, Wallet Service, Contract component.

**Step-by-step:**

1. After pages are approved/composited, Mangaka clicks Submit Chapter → chapter status Pending_Review / EditorReview.
2. Editor opens Manga Viewer (F3.1) and annotates issues by Technical / Art / Content (F3.2).
3. If QC fails: reject with annotations; Mangaka revises and resubmits. Automatic royalty is not paid.
4. If QC passes: Editor completes Final QC Checklist, confirms or overrides ValidPageCount with mandatory reason, and clicks Approve Chapter (F3.6).
5. System sets chapter = Approved; loads latest page rate from ContractAddendum if effective, else BaseGenkouryoPrice (F5.5 / G02).
6. Royalty = Page Rate × ValidPageCount; amount credited to Mangaka WithdrawableBalance (G03).
7. Chapter is scheduled for publication per Board schedule (Weekly/Bi-weekly/Monthly).
8. Unique transaction ID / ReferenceCode is recorded for audit.

**Postconditions:** One successful Genkouryo payout per approved chapter; Mangaka notified in real time.

**Exceptions:** Missing contract rate → payout Pending_Resolution and Admin alerted.

## 5.6 Main Flow 6: Ranking & Maintaining Publication

**Purpose:** Maintain or cancel serialized series based on reader ranking.

**Actors:** Editorial Board, Mangaka, System.

**Step-by-step:**

1. After each publishing period, Board inputs/imports reader vote cards (F4.4).
2. Ranking dashboard refreshes (F4.5); Mangaka tracks position (F1.5).
3. High/stable ranking: continue production (Flows 4–5); Board may adjust schedule (F4.7).
4. Persistently low ranking: Board votes Cancel Series (F4.6) → Series = Cancelled; Mangaka receives alert (F1.6).
5. Cleanup (T05): Pending tasks cancelled and escrow unlocked; In-Progress tasks get 24-hour Grace Period for partial submission; Mangaka pays completed portion; remainder unlocked to Mangaka.

**Postconditions:** Cancelled series cannot create new tasks; Assistants notified of termination.

## 5.7 Main Flow 7: Top-up, Withdrawal, and View Wallet Dashboard

**Purpose:** Manage internal wallet balances and sandbox banking operations.

**Actors:** Mangaka, Assistant, System Admin, VNPay Sandbox.

**Step-by-step:**

1. User opens Wallet Dashboard (F1.7 / F2.11) showing SetupFundBalance, WithdrawableBalance, LockedFund, and ledger history.
2. **Deposit (Mangaka):** Initiate VNPay Sandbox top-up (F1.9). On success callback, credit WithdrawableBalance with ReferenceCode (F04).
3. **Withdrawal (Mangaka/Assistant):** Request withdraw from WithdrawableBalance (F1.8 / F2.11). System records ReferenceCode; balance updates per sandbox/Admin approval rules.
4. **Automatic credits:** Production Funding → SetupFundBalance after contract sign; Genkouryo → WithdrawableBalance after chapter approve; Task Transfer → Assistant wallet on approve.
5. **Admin Reconciliation (F5.6):** Import VNPay settlement CSV; system matches ReferenceCode and flags Failed/Success mismatches for manual review.
6. Dashboard (F5.7) aggregates platform wallet activity for Admin oversight.

**Postconditions:** All financial movements are ACID-transactional and auditable by ReferenceCode / transaction ID.

---

# 6. Business Rules

## 6.1 Account & Permission Rules

| ID | Description |
| --- | --- |
| A01 | Assistant is the only role permitted to self-register from the landing page. Account is operational (Status = Active) only after System Admin approval. |
| A02 | No group/team/workspace entities shall be designed in the database. Each Mangaka directly manages tasks and transactions with Assistants (1 Mangaka – N Assistants). |
| A03 | A Mangaka cannot submit a series for review unless (1) a Tantou Editor has been assigned by Admin, and (2) at least one draft/storyboard file (ResourceFolderUrl) has been uploaded. |
| A04 | An Editor cannot submit a series to the Editorial Board unless there are at least 3 Active Board Members in the system. Editor assignment to Mangaka must reference an Active Tantou Editor account. |
| A05 | Profile updates are role-scoped: Mangaka/Admin/Board/Editor may update FullName/PenName; Assistant may also update PortfolioUrl, Skills, and SpecialtyTags. |

**Account statuses:** Pending (no login), Active (login allowed), Rejected (no login), Locked (no login).

## 6.2 Review & Funding Rules

| ID | Description |
| --- | --- |
| F01 | Chapter 1 production budget is not auto-approved from the Mangaka proposal. Final budget cap is decided by the Editorial Board. |
| F02 | System credits approved budget to SetupFundBalance after the Mangaka signs the contract (funding confirmation), not merely after expressing agreement with the amount. |
| F03 | When creating a task, lock funds from SetupFundBalance first; if exhausted, lock remaining from WithdrawableBalance. Overdraft / cash advance is strictly prohibited. |
| F04 | Every deposit or withdrawal must contain a valid ReferenceCode. Admin periodically imports VNPay settlement CSV for automatic reconciliation and discrepancy flagging. |
| F05 | Admin can create a contract only for Series in Fund_Pending or Approved status. Mangaka CitizenId (number, issue date, issue place) must be complete before contract generation. |
| F06 | When Mangaka rejects a contract (ContractRejectionCount < 3), negotiation may continue (series remains fundable). When ContractRejectionCount reaches 3, series is permanently Cancelled. |

## 6.3 Task Management & Sub-Contract Rules

| ID | Description |
| --- | --- |
| T01 | Mangaka may create a task only if wallet available balance ≥ task fee. Fee is immediately locked in escrow and cannot be withdrawn. |
| T02 | On revision request, escrow remains locked. Mangaka must choose extension duration (+24h / +48h) added to the new deadline. |
| T03a | If overdue more than 3 days without submission, system auto-cancels task and unlocks escrow to Mangaka. |
| T03b | If Assistant accepts but fails to download template/source within 24 hours, Mangaka may Emergency Cancel and retrieve escrow. |
| T04 | If Assistant submits and Mangaka does not respond within 3 days, system auto-approves and transfers funds. Warning on day 2. Exception: On_Leave freezes the timer. |
| T05 | On Series Cancelled: cancel Pending tasks and unlock escrow; In-Progress tasks get 24h Grace Period; then pay completed portion and unlock remainder. |
| T06 | On dispute settlement, Editor configures payout ratio; system Transfers % to Assistant and Unlocks % to Mangaka. |
| T07 | Assistant revisions must not overwrite history; each upload is an independent TaskVersion. |
| T08 | Extension requests allowed only before overdue; max 1 extension per task; New Deadline = Original + Requested Days if approved. |
| T09 | On final task state (Approved/Closed/Cancelled), background job recalculates AssistantProfile performance metrics. |
| T10 | On cancel/unlock, system must reverse SetupFundAmount and WithdrawableAmount into the correct original wallet pockets using the lock transaction ReferenceId. |

## 6.4 Review Genkōūryō Rules

| ID | Description |
| --- | --- |
| G01 | Image compositing runs automatically in the background once all panel regions of a page are completed/approved. |
| G02 | Genkouryo Payout = Contract Page Rate × ValidPageCount. ValidPageCount is derived from approved pages but may be overridden on the Editor QC Checklist (Technical/Art/Content). Checklist-confirmed count is the legal payment basis. Latest effective ContractAddendum page rate overrides BaseGenkouryoPrice for chapters after EffectiveDate. |
| G03 | System automatically disburses calculated Genkōūryō into Mangaka WithdrawableBalance immediately after Editor successfully approves the chapter. |

---

# 7. Technologies

## Frontend

| Technology | Version | Purpose | Rationale |
| --- | --- | --- | --- |
| React | 18+ | UI Framework | Component-based architecture, rich ecosystem, scalable |
| TypeScript | 5+ | Type safety | Minimizes runtime bugs; improves DX |
| Vite | 5+ | Build tool | Fast HMR; simple configuration |
| React Router | 6+ | Routing | Role-based routing and nested layouts |
| Fabric.js | 6+ | Canvas manipulation | Region selection and annotation overlays |
| Zustand / Redux | N/A | State management | Global app state (task queue, notifications) |
| Axios | N/A | HTTP Client | JWT interceptors and refresh-token flows |
| React Query | 5+ | Server state | Caching, optimistic UI, sync |

## Backend

| Technology | Version | Purpose | Rationale |
| --- | --- | --- | --- |
| ASP.NET Core | 8+ | Web API Framework | High performance, DI, strong typing |
| EF Core | 8+ | ORM | Migrations, LINQ, entity mapping |
| SignalR | N/A | Real-time Communication | Live notifications and progress |
| JWT Bearer | N/A | Authentication | Stateless role claims |
| AutoMapper | N/A | DTO Mapping | Isolate entities from API models |
| FluentValidation | N/A | Input Validation | Decoupled, testable rules |
| ImageSharp | N/A | Image Processing | Server-side alpha-blend composite by Z-Index |
| VNPay SDK/API | N/A | Payment Gateway | Sandbox deposits and withdrawals |
| Ocelot Gateway | N/A | API Gateway | Route aggregation and proxying |

## Database & Storage

| Technology | Purpose | Rationale |
| --- | --- | --- |
| SQL Server | Primary RDBMS | Reliability and .NET compatibility |
| Redis | Cache & Session | Ranking and dashboard metric acceleration |
| Firebase Storage | Cloud File Storage | High-resolution pages and assets |
| MinIO (local) | S3-compatible storage | Local cloud emulation without cloud accounts |

## AI Service

| Technology | Purpose | Details |
| --- | --- | --- |
| Python 3.10+ | AI language | ML/DL ecosystem |
| FastAPI | API Framework | Async OpenAPI/Swagger |
| PyTorch | Deep Learning | Flexible training/inference |
| YOLOv8 | Object Detection | Panel and speech-bubble detection |
| U-Net / SAM | Segmentation | Layout segmentation; zero-shot via SAM |
| OpenCV | Image processing | Pre/post-processing pipelines |
| Google Gemini | LLM assistance | Synopsis-based genre/tag suggestions |

## DevOps & Tooling

| Technology | Purpose |
| --- | --- |
| Docker / Compose | Containerization across Dev/Staging/Prod |
| GitHub Actions | CI/CD build and test automation |
| Swagger / OpenAPI | Interactive API documentation |
| Serilog | Structured logging for audits and reconciliation |
| xUnit / Jest | Backend and Frontend unit testing |

---

# 8. Data Model

## 8.1 Conceptual ERD

The conceptual model shows core entities and semantic relationships (no physical types/keys).

**Core entity groups:**

1. **Identity & Access:** User, Role, AssistantProfile — one User has one Role; Assistant users have one AssistantProfile.
2. **Publishing catalog:** Series, Chapter, Page, Annotation — Series owned by Mangaka, supervised by Editor; Chapter belongs to Series; Page belongs to Chapter; Annotation belongs to Page/Chapter review.
3. **Production work:** TaskRegion / Task, TaskVersion — Task belongs to a Page region, assigned to Assistant; TaskVersion stores historical submissions.
4. **Governance:** BoardVote, RankingEntry, PublicationSchedule — BoardVote targets Series; RankingEntry aggregates reader votes per period.
5. **Commercial & finance:** Contract, ContractAddendum, ContractTemplate, Wallet, WalletTransaction — Contract links Mangaka + Series; Addendum revises page rate; Wallet holds SetupFundBalance / WithdrawableBalance / LockedFund; WalletTransaction records Lock/Transfer/Unlock/Deposit/Withdraw/Funding/Genkouryo with ReferenceCode.
6. **Supporting:** Notification, FileAsset (Cloud Storage references).

**Key conceptual relationships:**

- User (Mangaka) **owns** Series (1–N)
- User (Editor) **supervises** Mangaka / Series (1–N)
- Series **contains** Chapters (1–N); Chapter **contains** Pages (1–N)
- Page **has** Tasks (1–N); Task **has** TaskVersions (1–N)
- Series **has** BoardVotes (1–N) and optional Contract (1–1 active)
- Contract **has** ContractAddenda (0–N)
- User **has** Wallet (1–1); Wallet **has** WalletTransactions (1–N)
- Task payment links WalletTransaction escrow records via ReferenceId

**Conceptual Mermaid ER (high level):**

```mermaid
erDiagram
  USER ||--o{ SERIES : owns
  USER ||--o{ SERIES : edits
  USER ||--|| WALLET : has
  USER ||--o| ASSISTANT_PROFILE : has
  SERIES ||--o{ CHAPTER : contains
  SERIES ||--o{ BOARD_VOTE : receives
  SERIES ||--o| CONTRACT : governed_by
  CHAPTER ||--o{ PAGE : contains
  PAGE ||--o{ TASK : splits_into
  TASK ||--o{ TASK_VERSION : versions
  CONTRACT ||--o{ CONTRACT_ADDENDUM : amended_by
  WALLET ||--o{ WALLET_TRANSACTION : logs
  CHAPTER ||--o{ ANNOTATION : reviewed_with
```

## 8.2 Logical ERD

The logical model adds structural constraints required for implementation.

| Entity | Primary key | Important attributes | Foreign keys / notes |
| --- | --- | --- | --- |
| User | UserId | Email, PasswordHash, FullName, PenName, RoleId, Status, AssignedEditorId, CitizenId fields, OnLeave | RoleId → Role; AssignedEditorId → User |
| Role | RoleId | Name (Admin/Editor/Board/Mangaka/Assistant) | — |
| AssistantProfile | AssistantProfileId | SpecialtyTags (JSON), PortfolioUrl, OnTimeRate, DisputeCount | UserId → User (unique) |
| Series | SeriesId | Title, Genre, Synopsis, Status, Chapter1Budget, ApprovedBudget, Schedule, ContractRejectionCount, ResourceFolderUrl | MangakaId → User; EditorId → User |
| Chapter | ChapterId | Number, Status, ValidPageCount, SubmittedAt, ApprovedAt | SeriesId → Series |
| Page | PageId | PageNumber, BaseLayerUrl, CompositeUrl, IsApproved | ChapterId → Chapter |
| Annotation | AnnotationId | Type (Technical/Art/Content), Coordinates JSON, Comment, CreatedAt | PageId → Page; EditorId → User |
| Task | TaskId | Description, PaymentAmount, Deadline, ZIndex, Status, RegionJSON | PageId → Page; AssistantId → User; MangakaId → User |
| TaskVersion | TaskVersionId | FileUrl, VersionNo, SubmittedAt, Note | TaskId → Task |
| BoardVote | BoardVoteId | VoteType, ProposedBudget, Comment, VotedAt | SeriesId → Series; BoardMemberId → User |
| RankingEntry | RankingEntryId | Period, Score, RankPosition | SeriesId → Series |
| ContractTemplate | TemplateId | Content, IsActive (only one Active) | — |
| Contract | ContractId | BaseGenkouryoPrice, Status, PdfUrl, ExpirationDate, SignedAt | SeriesId → Series; MangakaId → User; TemplateId |
| ContractAddendum | AddendumId | NewGenkouryoPrice, EffectiveDate, Reason | ContractId → Contract |
| Wallet | WalletId | SetupFundBalance, WithdrawableBalance, LockedFund | UserId → User (unique) |
| WalletTransaction | TxnId | Type (Lock/Transfer/Unlock/Deposit/Withdraw/Funding/Genkouryo), Amount, ReferenceCode, SetupFundAmount, WithdrawableAmount, Status | WalletId → Wallet; optional TaskId/ChapterId |
| Notification | NotificationId | Type, Message, IsRead, CreatedAt | UserId → User |

**Integrity rules:**

- Financial operations run inside database transactions (ACID).
- Task lock transactions store split amounts for exact reverse unlock (T10).
- ContractAddendum never mutates historical BaseGenkouryoPrice; payout uses effective rate by chapter creation time (F5.5).
- No Team/Group tables (A02).

---

# 9. User Guide

## 9.1 System Overview

MCWPMS (Inku) is a Digital Workspace for manga publishers. It digitizes the workflow from creation → task assignment → review → publishing, connecting five main roles:

| Role | Description | Access Method |
| --- | --- | --- |
| System Admin | Publisher IT administrator | Internal account granted/created by Admin process |
| Tantou Editor | Publisher staff editor | Account created by Admin |
| Editorial Board | Publisher leadership voters | Account created by Admin |
| Mangaka | Contracted manga author | Account created by Admin after MOU signing |
| Assistant | Freelance drawing assistant | Self-registered via Landing Page; Admin approval required |

## 9.2 System Specification

### Flow 1 — Onboarding & Account Creation

**For Mangaka (offline selection):**

1. Author contacts publisher → Scout evaluates offline → MOU signed with BaseGenkouryoPrice.
2. Admin creates Mangaka account, assigns Tantou Editor, stores CCCD fields.
3. Mangaka receives login email → changes password → starts work.

**For Assistant (freelance registration):**

1. Register on Landing Page with portfolio and SpecialtyTags.
2. Admin reviews and Approves (Status = Active).
3. Assistant logs in and accepts tasks.

### Flow 2 — Series Review & Production Funding

1. Mangaka creates series + Chapter 1 budget + draft manuscript → Submit for review.
2. Editor annotates and either returns feedback or submits to Board.
3. Board votes budget/schedule → Fund_Pending on approval.
4. Admin creates Contract PDF → Mangaka signs → SetupFundBalance credited → In Production.

### Flow 3 — Production & Hiring Assistants

1. Upload pages → select regions → publish tasks with price/deadline/Z-Index.
2. System Locks escrow (SetupFund first, then Withdrawable).
3. Assistant accepts → downloads → draws offline → uploads transparent PNG.
4. System composites layers; Mangaka Approves (Transfer), Requests revision (remain Locked), or Cancels (Unlock).
5. Auto-Refund / Auto-Approve rules protect both parties.

### Flow 4 — Editing, Genkouryou & Publishing

1. Mangaka submits completed chapter to Editor.
2. Editor runs QC Checklist (Technical/Art/Content) and sets ValidPageCount.
3. On Approve: Genkouryo = Page Rate × ValidPageCount credited to WithdrawableBalance.
4. Chapter follows Board publication schedule.

### Flow 5 — Ranking & Publication Maintenance

1. Board inputs reader votes → ranking updates.
2. Maintain high-ranking series; vote to Cancel low-ranking series.
3. Cancellation cleans up tasks and unlocks remaining escrow per Grace Period rules.

## 9.3 Wallet & Payment Management

The system uses an Internal Wallet integrated with VNPay Sandbox for deposits and withdrawals.

| Action | Actor | Description | Auto? |
| --- | --- | --- | --- |
| Production Funding | System | Credits Chapter 1 funds to SetupFundBalance after contract signing | Auto |
| Genkouryou Payment | System | Pays Genkouryo into WithdrawableBalance when Editor approves chapter | Auto |
| Task Payment | System | Lock on task create → Transfer on approve / Unlock on cancel | Auto |
| Deposit | Mangaka | Top up wallet via VNPay Sandbox to fund hiring | Manual |
| Withdrawal | Mangaka / Assistant | Withdraw available WithdrawableBalance via VNPay Sandbox | Manual |
| Reconciliation | System Admin | Match ReferenceCode records against VNPay CSV | Manual + Auto flags |

**Important wallet notes:**

- SetupFundBalance is for production spending and is not directly withdrawable.
- WithdrawableBalance receives Genkouryo, deposits, and task earnings (for Assistants).
- Escrow locks prevent spending locked funds until Approve/Cancel/Dispute resolution.
- All external money movements require ReferenceCode for audit (F04 / F5.6).

---

**End of Software Requirements Specification (Sections 1–9)**  
**Product:** MCWPMS / Inku  
**Prepared by:** Lê Trung Kiên and SWP391 teammates — FPT University  
**Date:** July 2026
