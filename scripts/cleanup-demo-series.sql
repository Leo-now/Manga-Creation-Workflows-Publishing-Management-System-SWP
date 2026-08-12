-- Chay trong SSMS bat cu luc nao muon don data demo series
-- SELECT khong xoa du lieu — chi DELETE moi xoa

USE MangaPublishing;
GO

-- 1) Xem truoc khi xoa
SELECT SeriesId, Title, Status
FROM dbo.Series
WHERE Title LIKE N'Demo Series Admin Test%';
GO

-- 2) Xoa phu luc hop dong (neu da tao contract)
DELETE ca
FROM dbo.ContractAddendum ca
INNER JOIN dbo.Contract c ON c.ContractId = ca.ContractId
INNER JOIN dbo.Series s ON s.SeriesId = c.SeriesId
WHERE s.Title LIKE N'Demo Series Admin Test%';
GO

-- 3) Xoa hop dong gan voi series demo
DELETE c
FROM dbo.Contract c
INNER JOIN dbo.Series s ON s.SeriesId = c.SeriesId
WHERE s.Title LIKE N'Demo Series Admin Test%';
GO

-- 4) Xoa series demo
DELETE FROM dbo.Series
WHERE Title LIKE N'Demo Series Admin Test%';
GO

-- 5) Kiem tra sau khi xoa (phai trong)
SELECT SeriesId, Title, Status
FROM dbo.Series
WHERE Title LIKE N'Demo Series Admin Test%';
GO
