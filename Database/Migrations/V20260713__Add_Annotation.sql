IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = N'Annotation' AND schema_id = SCHEMA_ID(N'dbo'))
BEGIN
    CREATE TABLE dbo.[Annotation](
        [AnnotationId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [CreatedByUserId] INT NOT NULL,
        [PageId] INT NULL,
        [TaskVersionId] INT NULL,
        [CoordinatesJson] NVARCHAR(MAX) NOT NULL,
        [Comment] NVARCHAR(1000) NOT NULL,
        [Type] NVARCHAR(50) NULL,
        [CreateAt] DATETIME2 NOT NULL CONSTRAINT DF_Annotation_CreateAt DEFAULT (SYSUTCDATETIME()),
        [UpdateAt] DATETIME2 NULL,

        CONSTRAINT FK_Annotation_User FOREIGN KEY ([CreatedByUserId]) REFERENCES dbo.[User]([Id]) ON DELETE NO ACTION,
        CONSTRAINT FK_Annotation_Page FOREIGN KEY ([PageId]) REFERENCES dbo.[Page]([Id]) ON DELETE CASCADE,
        CONSTRAINT FK_Annotation_TaskVersion FOREIGN KEY ([TaskVersionId]) REFERENCES dbo.[TaskVersion]([Id]) ON DELETE CASCADE
    );

    CREATE INDEX IX_Annotation_CreatedByUserId ON dbo.[Annotation]([CreatedByUserId]);
    CREATE INDEX IX_Annotation_PageId ON dbo.[Annotation]([PageId]) WHERE [PageId] IS NOT NULL;
    CREATE INDEX IX_Annotation_TaskVersionId ON dbo.[Annotation]([TaskVersionId]) WHERE [TaskVersionId] IS NOT NULL;
END
GO
