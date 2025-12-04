#!/usr/bin/env python3
"""
Heavy scraper que se ejecuta en Spot VM
Procesa jobs de la queue y sube resultados a Blob Storage
"""
import os
import json
import logging
from datetime import datetime
from azure.storage.queue import QueueClient
from azure.storage.blob import BlobServiceClient
from scrapy.crawler import CrawlerProcess
from scrapy.spiders import CrawlSpider, Rule
from scrapy.linkextractors import LinkExtractor
import scrapy

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Azure connection
STORAGE_CONNECTION = os.getenv('AZURE_STORAGE_CONNECTION_STRING')
QUEUE_NAME = 'heavy-scraping-jobs'
CONTAINER_NAME = 'scraped-data'


class HeavySpider(CrawlSpider):
    """
    Spider para crawling masivo con Scrapy
    """
    name = 'heavy_spider'

    rules = (
        Rule(LinkExtractor(), callback='parse_page', follow=True),
    )

    def __init__(self, start_urls, max_pages=1000, *args, **kwargs):
        super(HeavySpider, self).__init__(*args, **kwargs)
        self.start_urls = start_urls if isinstance(start_urls, list) else [start_urls]
        self.max_pages = max_pages
        self.pages_crawled = 0
        self.results = []

    def parse_page(self, response):
        if self.pages_crawled >= self.max_pages:
            return

        self.pages_crawled += 1

        # Extract data (customize según necesidad)
        data = {
            'url': response.url,
            'title': response.css('title::text').get(),
            'timestamp': datetime.utcnow().isoformat(),
            'links_count': len(response.css('a::attr(href)').getall()),
            'text_length': len(response.text),
            'headers_count': len(response.css('h1, h2, h3, h4, h5, h6').getall())
        }

        self.results.append(data)

        logger.info(f"Scraped page {self.pages_crawled}/{self.max_pages}: {response.url}")


def process_job(job_data):
    """
    Procesa un job de scraping pesado
    """
    logger.info(f"Processing job: {job_data}")

    url = job_data.get('url')
    max_pages = job_data.get('pages_count', 100)
    job_id = job_data.get('job_id', 'unknown')

    # Configure Scrapy
    process = CrawlerProcess({
        'USER_AGENT': 'Mozilla/5.0 (compatible; AzureScraperBot/1.0)',
        'ROBOTSTXT_OBEY': True,
        'CONCURRENT_REQUESTS': 16,
        'DOWNLOAD_DELAY': 0.5,
        'CLOSESPIDER_PAGECOUNT': max_pages,
        'LOG_LEVEL': 'INFO'
    })

    # Run spider
    spider = HeavySpider(start_urls=[url], max_pages=max_pages)
    process.crawl(spider)
    process.start()

    # Upload results to Blob Storage
    results_json = json.dumps(spider.results, indent=2)
    blob_service = BlobServiceClient.from_connection_string(STORAGE_CONNECTION)
    blob_client = blob_service.get_blob_client(
        container=CONTAINER_NAME,
        blob=f"{job_id}/{datetime.utcnow().isoformat().replace(':', '-')}.json"
    )

    blob_client.upload_blob(results_json, overwrite=True)
    logger.info(f"Results uploaded to blob storage: {job_id}")

    return {
        'job_id': job_id,
        'status': 'completed',
        'pages_scraped': len(spider.results),
        'blob_path': f"{job_id}/{datetime.utcnow().isoformat()}.json"
    }


def main():
    """
    Main loop: procesa jobs de la queue
    """
    logger.info("Heavy scraper worker started")

    if not STORAGE_CONNECTION:
        logger.error("AZURE_STORAGE_CONNECTION_STRING not set!")
        return

    queue_client = QueueClient.from_connection_string(
        STORAGE_CONNECTION,
        QUEUE_NAME
    )

    # Process messages
    messages = queue_client.receive_messages(messages_per_page=1, visibility_timeout=3600)

    job_processed = False

    for message in messages:
        try:
            job_data = json.loads(message.content)
            result = process_job(job_data)

            # Delete message from queue
            queue_client.delete_message(message)
            logger.info(f"Job completed: {result}")

            job_processed = True

        except Exception as e:
            logger.error(f"Error processing job: {str(e)}", exc_info=True)

    if not job_processed:
        logger.info("No jobs in queue")

    # Shutdown VM after processing
    logger.info("Shutting down VM...")
    os.system('sudo shutdown -h +1')  # Shutdown in 1 minute


if __name__ == '__main__':
    main()
