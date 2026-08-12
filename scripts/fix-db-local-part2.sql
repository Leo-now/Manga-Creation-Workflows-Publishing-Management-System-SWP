SET QUOTED_IDENTIFIER ON;
GO
IF OBJECT_ID(N'dbo.BoardVotingConfig', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BoardVotingConfig (
        ConfigId INT IDENTITY(1,1) NOT NULL,
        AutoResolveHours INT NOT NULL CONSTRAINT DF_BoardVotingConfig_AutoResolveHours DEFAULT 48,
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
IF OBJECT_ID(N'dbo.BoardVotingConfig', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.BoardVotingConfig)
BEGIN
    SET IDENTITY_INSERT dbo.BoardVotingConfig ON;
    INSERT INTO dbo.BoardVotingConfig (ConfigId, AutoResolveHours, ApprovalThresholdPercent, RejectionThresholdPercent, TiePolicy, ClearVotesOnResubmit, RequireOddBoardSize, BoardRoleId, ChairUserId, CreateAt)
    VALUES (1, 48, 66, 66, N'Escalate', 1, 1, 3, NULL, GETUTCDATE());
    SET IDENTITY_INSERT dbo.BoardVotingConfig OFF;
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UQ_Wallet_PlatformTreasury')
BEGIN
    SET QUOTED_IDENTIFIER ON;
    CREATE UNIQUE NONCLUSTERED INDEX UQ_Wallet_PlatformTreasury ON dbo.Wallet (Kind) WHERE Kind = N'PlatformTreasury';
END
GO
