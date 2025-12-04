-- Seed data for testing (OPTIONAL)
-- This is sample data to test queries and views

-- Insert sample jobs
INSERT INTO JobMetadata (job_id, url, status, execution_path, pages_scraped, started_at, completed_at)
VALUES
    ('test-001', 'https://quotes.toscrape.com', 'completed', 'azure_function', 10, DATEADD(HOUR, -2, GETUTCDATE()), DATEADD(HOUR, -1, GETUTCDATE())),
    ('test-002', 'https://books.toscrape.com', 'completed', 'spot_vm', 500, DATEADD(HOUR, -5, GETUTCDATE()), DATEADD(HOUR, -4, GETUTCDATE())),
    ('test-003', 'https://example.com', 'failed', 'azure_function', 0, DATEADD(HOUR, -3, GETUTCDATE()), DATEADD(HOUR, -3, GETUTCDATE()));

-- Insert sample scraped data
INSERT INTO ScrapedData (url, title, timestamp, content_length, job_id)
VALUES
    ('https://quotes.toscrape.com/page/1', 'Quotes to Scrape', GETUTCDATE(), 5000, 'test-001'),
    ('https://quotes.toscrape.com/page/2', 'Quotes to Scrape', GETUTCDATE(), 5100, 'test-001'),
    ('https://books.toscrape.com/catalogue/page-1.html', 'Books to Scrape', GETUTCDATE(), 15000, 'test-002');

-- Insert execution stats
INSERT INTO ExecutionStats (job_id, execution_path, execution_time_seconds, pages_processed, success)
VALUES
    ('test-001', 'azure_function', 45, 10, 1),
    ('test-002', 'spot_vm', 3600, 500, 1),
    ('test-003', 'azure_function', 5, 0, 0);

-- Verify data
SELECT 'JobMetadata Count' as TableName, COUNT(*) as Records FROM JobMetadata
UNION ALL
SELECT 'ScrapedData Count', COUNT(*) FROM ScrapedData
UNION ALL
SELECT 'ExecutionStats Count', COUNT(*) FROM ExecutionStats;
