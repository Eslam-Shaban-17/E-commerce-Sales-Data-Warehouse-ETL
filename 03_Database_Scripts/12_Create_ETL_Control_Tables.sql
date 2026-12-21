USE ETL_Control;
GO

-- One row per package run
CREATE TABLE ETL_Log (
    LogID         INT IDENTITY(1,1) PRIMARY KEY,
    PackageName   VARCHAR(100),
    StartTime     DATETIME,
    EndTime       DATETIME,
    Status        VARCHAR(20),      -- Running / Success / Failed
    RowsRead      INT,
    RowsWritten   INT,
    ErrorMessage  VARCHAR(MAX)
);
GO

-- Row-level errors (optional, used later for bad-row handling)
CREATE TABLE ETL_Errors (
    ErrorID           INT IDENTITY(1,1) PRIMARY KEY,
    PackageName       VARCHAR(100),
    ErrorTime         DATETIME DEFAULT GETDATE(),
    SourceRow         VARCHAR(MAX),
    ErrorDescription  VARCHAR(MAX)
);
GO

-- Watermark table for the incremental load (we'll use it next)
CREATE TABLE ETL_Watermark (
    TableName     VARCHAR(100) PRIMARY KEY,
    LastLoadDate  DATETIME
);
GO