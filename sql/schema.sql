-- Azure SQL Database Schema for Web Scraper
-- Use this if you decide to use Azure SQL Database (currently commented in Terraform)

-- Table for scraped data
CREATE TABLE ScrapedData (
    id INT IDENTITY(1,1) PRIMARY KEY,
    url NVARCHAR(2000) NOT NULL,
    title NVARCHAR(500),
    timestamp DATETIME2 NOT NULL,
    content_length INT,
    job_id NVARCHAR(100),
    created_at DATETIME2 DEFAULT GETUTCDATE(),
    INDEX IX_ScrapedData_timestamp (timestamp),
    INDEX IX_ScrapedData_job_id (job_id)
);

-- Table for job metadata and tracking
CREATE TABLE JobMetadata (
    job_id NVARCHAR(100) PRIMARY KEY,
    url NVARCHAR(2000) NOT NULL,
    status NVARCHAR(50) NOT NULL,
    execution_path NVARCHAR(50),
    pages_scraped INT,
    started_at DATETIME2,
    completed_at DATETIME2,
    error_message NVARCHAR(MAX),
    created_at DATETIME2 DEFAULT GETUTCDATE(),
    updated_at DATETIME2 DEFAULT GETUTCDATE(),
    INDEX IX_JobMetadata_status (status),
    INDEX IX_JobMetadata_started_at (started_at)
);

-- Table for execution statistics
CREATE TABLE ExecutionStats (
    id INT IDENTITY(1,1) PRIMARY KEY,
    job_id NVARCHAR(100) NOT NULL,
    execution_path NVARCHAR(50) NOT NULL,
    execution_time_seconds INT,
    pages_processed INT,
    success BIT NOT NULL,
    timestamp DATETIME2 DEFAULT GETUTCDATE(),
    FOREIGN KEY (job_id) REFERENCES JobMetadata(job_id),
    INDEX IX_ExecutionStats_timestamp (timestamp),
    INDEX IX_ExecutionStats_execution_path (execution_path)
);

-- View for performance analysis
GO
CREATE VIEW vw_PerformanceAnalysis AS
SELECT
    execution_path,
    COUNT(*) as total_jobs,
    SUM(CASE WHEN success = 1 THEN 1 ELSE 0 END) as successful_jobs,
    AVG(CAST(execution_time_seconds AS FLOAT)) as avg_execution_time,
    SUM(pages_processed) as total_pages_processed,
    CAST(SUM(CASE WHEN success = 1 THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) * 100 as success_rate
FROM ExecutionStats
GROUP BY execution_path;
GO

-- View for job history
CREATE VIEW vw_JobHistory AS
SELECT
    j.job_id,
    j.url,
    j.status,
    j.execution_path,
    j.pages_scraped,
    j.started_at,
    j.completed_at,
    DATEDIFF(SECOND, j.started_at, j.completed_at) as duration_seconds,
    COUNT(s.id) as data_items_count
FROM JobMetadata j
LEFT JOIN ScrapedData s ON j.job_id = s.job_id
GROUP BY
    j.job_id,
    j.url,
    j.status,
    j.execution_path,
    j.pages_scraped,
    j.started_at,
    j.completed_at;
GO

-- Stored procedure to create a new job
CREATE PROCEDURE sp_CreateJob
    @job_id NVARCHAR(100),
    @url NVARCHAR(2000),
    @execution_path NVARCHAR(50)
AS
BEGIN
    INSERT INTO JobMetadata (job_id, url, status, execution_path, started_at)
    VALUES (@job_id, @url, 'running', @execution_path, GETUTCDATE());
END;
GO

-- Stored procedure to complete a job
CREATE PROCEDURE sp_CompleteJob
    @job_id NVARCHAR(100),
    @pages_scraped INT,
    @success BIT,
    @error_message NVARCHAR(MAX) = NULL
AS
BEGIN
    UPDATE JobMetadata
    SET
        status = CASE WHEN @success = 1 THEN 'completed' ELSE 'failed' END,
        pages_scraped = @pages_scraped,
        completed_at = GETUTCDATE(),
        updated_at = GETUTCDATE(),
        error_message = @error_message
    WHERE job_id = @job_id;
END;
GO

-- Sample query to monitor performance
-- SELECT * FROM vw_PerformanceAnalysis;

-- Sample query to see recent jobs
-- SELECT TOP 10 * FROM vw_JobHistory ORDER BY started_at DESC;
