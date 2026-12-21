USE ETL_Control;
GO

-- Start a run: inserts a row and returns its LogID
CREATE OR ALTER PROCEDURE usp_Log_Start
    @PackageName VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO ETL_Log (PackageName, StartTime, Status)
    VALUES (@PackageName, GETDATE(), 'Running');

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS LogID;
END;
GO


-- Finish a run: success or failure
CREATE OR ALTER PROCEDURE usp_Log_End
    @LogID        INT,
    @Status       VARCHAR(20),
    @RowsWritten  INT = NULL,
    @ErrorMessage VARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ETL_Log
    SET EndTime      = GETDATE(),
        Status       = @Status,
        RowsWritten  = @RowsWritten,
        ErrorMessage = @ErrorMessage
    WHERE LogID = @LogID;
END;
GO

--Check that everything exists
USE ETL_Control;
SELECT name, type_desc
FROM sys.objects
WHERE type IN ('U', 'P')
ORDER BY type_desc, name;

