-- Dong bo DB local voi code moi (giu data, chi them cot/bang thieu)
USE MangaPublishing;
GO

IF COL_LENGTH('dbo.Transaction', 'BankName') IS NULL
    ALTER TABLE dbo.[Transaction] ADD BankName NVARCHAR(100) NULL;
GO
IF COL_LENGTH('dbo.Transaction', 'BankAccountNumber') IS NULL
    ALTER TABLE dbo.[Transaction] ADD BankAccountNumber VARCHAR(50) NULL;
GO
IF COL_LENGTH('dbo.Transaction', 'BankAccountName') IS NULL
    ALTER TABLE dbo.[Transaction] ADD BankAccountName NVARCHAR(200) NULL;
GO
IF COL_LENGTH('dbo.Transaction', 'AdminNote') IS NULL
    ALTER TABLE dbo.[Transaction] ADD AdminNote NVARCHAR(500) NULL;
GO

IF COL_LENGTH('dbo.[User]', 'IsOnLeave') IS NULL
    ALTER TABLE dbo.[User] ADD IsOnLeave BIT NOT NULL CONSTRAINT DF_User_IsOnLeave DEFAULT 0;
GO

IF COL_LENGTH('dbo.Series', 'EditorNote') IS NULL
    ALTER TABLE dbo.Series ADD EditorNote NVARCHAR(MAX) NULL;
GO
IF COL_LENGTH('dbo.Series', 'MangakaSubmissionNote') IS NULL
    ALTER TABLE dbo.Series ADD MangakaSubmissionNote NVARCHAR(MAX) NULL;
GO

IF COL_LENGTH('dbo.Series', 'EditorRecommendedBudget') IS NULL
    ALTER TABLE dbo.Series
        ADD EditorRecommendedBudget DECIMAL(18,2) NOT NULL
            CONSTRAINT DF_Series_EditorRecBudget DEFAULT 0.00;
GO

IF COL_LENGTH('dbo.Wallet', 'Kind') IS NULL
    ALTER TABLE dbo.Wallet ADD Kind NVARCHAR(32) NOT NULL CONSTRAINT DF_Wallet_Kind DEFAULT N'User';
GO

IF COL_LENGTH('dbo.Wallet', 'Kind') IS NOT NULL
    UPDATE dbo.Wallet SET Kind = N'User' WHERE Kind IS NULL OR Kind = N'';
GO

IF EXISTS (
    SELECT 1 FROM sys.columns c
    JOIN sys.tables t ON c.object_id = t.object_id
    WHERE t.name = N'Wallet' AND c.name = N'UserId' AND c.is_nullable = 0
)
    ALTER TABLE dbo.Wallet ALTER COLUMN UserId INT NULL;
GO

IF COL_LENGTH('dbo.Wallet', 'Kind') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.Wallet WHERE Kind = N'PlatformTreasury')
BEGIN
    INSERT INTO dbo.Wallet (UserId, Kind, SetupFundBalance, WithdrawableBalance, LockedFund, LockedWithdrawable, CreateAt)
    VALUES (NULL, N'PlatformTreasury', 0, 500000000, 0, 0, GETUTCDATE());
END
GO

IF COL_LENGTH('dbo.Wallet', 'Kind') IS NOT NULL
   AND NOT EXISTS (
       SELECT 1 FROM sys.indexes WHERE name = N'UQ_Wallet_PlatformTreasury' AND object_id = OBJECT_ID(N'dbo.Wallet')
   )
BEGIN
    SET QUOTED_IDENTIFIER ON;
    CREATE UNIQUE NONCLUSTERED INDEX UQ_Wallet_PlatformTreasury
        ON dbo.Wallet (Kind) WHERE Kind = N'PlatformTreasury';
END
GO

IF COL_LENGTH('dbo.BoardVotingConfig', 'AutoResolveMinutes') IS NULL
    ALTER TABLE dbo.BoardVotingConfig
        ADD AutoResolveMinutes INT NOT NULL CONSTRAINT DF_BoardVotingConfig_AutoResolveMinutes DEFAULT 2880;
GO

IF COL_LENGTH('dbo.BoardVotingConfig', 'AutoResolveMinutes') IS NOT NULL
    UPDATE dbo.BoardVotingConfig
    SET AutoResolveMinutes = AutoResolveHours * 60
    WHERE AutoResolveMinutes IS NULL OR AutoResolveMinutes = 0;
GO

IF OBJECT_ID(N'dbo.BoardVotingConfig', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BoardVotingConfig (
        ConfigId INT IDENTITY(1,1) NOT NULL,
        AutoResolveHours INT NOT NULL CONSTRAINT DF_BoardVotingConfig_AutoResolveHours DEFAULT 48,
        AutoResolveMinutes INT NOT NULL CONSTRAINT DF_BoardVotingConfig_AutoResolveMinutes DEFAULT 2880,
        ApprovalThresholdPercent INT NOT NULL CONSTRAINT DF_BoardVotingConfig_ApprovalPct DEFAULT 66,
        RejectionThresholdPercent INT NOT NULL CONSTRAINT DF_BoardVotingConfig_RejectionPct DEFAULT 66,
        TiePolicy NVARCHAR(32) NOT NULL CONSTRAINT DF_BoardVotingConfig_TiePolicy DEFAULT N'Escalate',
        ClearVotesOnResubmit BIT NOT NULL CONSTRAINT DF_BoardVotingConfig_ClearVotes DEFAULT 1,
        RequireOddBoardSize BIT NOT NULL CONSTRAINT DF_BoardVotingConfig_OddSize DEFAULT 1,
        BoardRoleId INT NOT NULL CONSTRAINT DF_BoardVotingConfig_RoleId DEFAULT 3,
        ChairUserId INT NULL,
        CreateAt DATETIME2 NOT NULL CONSTRAINT DF_BoardVotingConfig_CreateAt DEFAULT GETUTCDATE(),
        UpdateAt DATETIME2 NULL,
        CONSTRAINT PK_BoardVotingConfig PRIMARY KEY CLUSTERED (ConfigId),
        CONSTRAINT FK_BoardVotingConfig_Chair FOREIGN KEY (ChairUserId) REFERENCES dbo.[User] (UserId) ON DELETE SET NULL
    );
END
GO

IF OBJECT_ID(N'dbo.BoardVotingConfig', N'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.BoardVotingConfig)
BEGIN
    SET IDENTITY_INSERT dbo.BoardVotingConfig ON;
    INSERT INTO dbo.BoardVotingConfig
        (ConfigId, AutoResolveHours, AutoResolveMinutes, ApprovalThresholdPercent, RejectionThresholdPercent, TiePolicy, ClearVotesOnResubmit, RequireOddBoardSize, BoardRoleId, ChairUserId, CreateAt)
    VALUES (1, 48, 2880, 66, 66, N'Escalate', 1, 1, 3, NULL, GETUTCDATE());
    SET IDENTITY_INSERT dbo.BoardVotingConfig OFF;
END
GO

PRINT 'DB local sync OK.';
GO
