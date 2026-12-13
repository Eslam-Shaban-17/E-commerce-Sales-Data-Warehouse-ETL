USE ECommerce_DW;
GO

;WITH Dates AS (
    SELECT CAST('2016-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM Dates WHERE d < '2020-12-31'
)--select * from Dates
INSERT INTO DimDate (DateKey, FullDate, Year, YearName, Quarter, QuarterName, YearQuarter,
                     Month, MonthName, MonthNameShort, YearMonth, WeekOfYear, WeekName,
                     Day, DayOfWeek, DayOfWeekName, DayOfWeekShort, IsWeekend)
SELECT
    CONVERT(INT, CONVERT(CHAR(8), d, 112)),             -- 20170115
    d,
    YEAR(d),
    'Year ' + CAST(YEAR(d) AS VARCHAR(4)),
    DATEPART(QUARTER, d),
    'Q' + CAST(DATEPART(QUARTER, d) AS VARCHAR(1)),
    CAST(YEAR(d) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, d) AS VARCHAR(1)),
    MONTH(d),
    DATENAME(MONTH, d),
    LEFT(DATENAME(MONTH, d), 3),
    FORMAT(d, 'yyyy-MM'),
    DATEPART(WEEK, d),
    'Week ' + CAST(DATEPART(WEEK, d) AS VARCHAR(2)),
    DAY(d),
    DATEPART(WEEKDAY, d),
    DATENAME(WEEKDAY, d),
    LEFT(DATENAME(WEEKDAY, d), 3),
    CASE WHEN DATENAME(WEEKDAY, d) IN ('Saturday','Sunday') THEN 1 ELSE 0 END
FROM Dates
OPTION (MAXRECURSION 0);
GO

SELECT COUNT(*) AS DateRows FROM DimDate;   -- expect 1,827

select * from DimDate