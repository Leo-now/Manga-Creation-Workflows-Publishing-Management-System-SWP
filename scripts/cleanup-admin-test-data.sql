-- Chay trong SSMS, DB: MangaPublishing
-- Xoa data demo Admin test (series, hop dong, assistant demo, giao dich demo)
-- CHI chay local — KHONG commit neu team khong cho

USE MangaPublishing;
GO

BEGIN TRANSACTION;

DECLARE @DemoSeries TABLE (SeriesId INT PRIMARY KEY);
INSERT INTO @DemoSeries (SeriesId)
SELECT SeriesId
FROM dbo.Series
WHERE Title LIKE N'Demo Series Admin Test%';

-- 1) Phu luc hop dong (neu co)
DELETE ca
FROM dbo.ContractAddendum ca
INNER JOIN dbo.Contract c ON c.ContractId = ca.ContractId
INNER JOIN @DemoSeries ds ON ds.SeriesId = c.SeriesId;

-- 2) Hop dong gan voi series demo
DELETE c
FROM dbo.Contract c
INNER JOIN @DemoSeries ds ON ds.SeriesId = c.SeriesId;

-- 3) Series demo (Chapter, BoardVote, RankingRecord tu CASCADE)
DELETE s
FROM dbo.Series s
INNER JOIN @DemoSeries ds ON ds.SeriesId = s.SeriesId;

-- 4) Assistant demo (test approve)
DELETE ap
FROM dbo.AssistantProfile ap
INNER JOIN dbo.[User] u ON u.UserId = ap.AssistantId
WHERE u.UserName = N'assistant_demo01';

DELETE w
FROM dbo.Wallet w
INNER JOIN dbo.[User] u ON u.UserId = w.UserId
WHERE u.UserName = N'assistant_demo01';

DELETE FROM dbo.[User]
WHERE UserName = N'assistant_demo01';

-- 5) Mangaka tao boi script test (username bat dau bang mangaka_)
DELETE w
FROM dbo.Wallet w
INNER JOIN dbo.[User] u ON u.UserId = w.UserId
WHERE u.UserName LIKE N'mangaka[_]%'
  AND u.Email LIKE N'mangaka.%@gmail.com';

DELETE FROM dbo.[User]
WHERE UserName LIKE N'mangaka[_]%'
  AND Email LIKE N'mangaka.%@gmail.com';

-- 6) Giao dich demo reconciliation
DELETE FROM dbo.[Transaction]
WHERE ReferenceCode = N'VNP-DEMO-001';

COMMIT TRANSACTION;
GO

-- Kiem tra sau khi xoa
SELECT SeriesId, Title, Status
FROM dbo.Series
WHERE Title LIKE N'Demo Series Admin Test%';

SELECT UserId, UserName, Status
FROM dbo.[User]
WHERE UserName = N'assistant_demo01'
   OR (UserName LIKE N'mangaka[_]%' AND Email LIKE N'mangaka.%@gmail.com');

SELECT ContractId, SeriesId, BaseGenkouryoPrice, Status
FROM dbo.Contract
ORDER BY ContractId DESC;

PRINT N'Da xoa xong data demo Admin test.';
