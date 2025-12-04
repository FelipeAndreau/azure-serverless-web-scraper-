import azure.functions as func
import logging
import json
import requests
from bs4 import BeautifulSoup
from datetime import datetime

app = func.FunctionApp(http_auth_level=func.AuthLevel.FUNCTION)

@app.route(route="scrape", methods=["POST"], auth_level=func.AuthLevel.FUNCTION)
def quick_scraper(req: func.HttpRequest) -> func.HttpResponse:
    """
    Scraper simple para jobs rápidos (< 10 min)
    """
    logging.info('QuickScraper function processing a request.')

    try:
        body = req.get_json()
        url = body.get('url')
        selectors = body.get('selectors', {})

        if not url:
            return func.HttpResponse(
                json.dumps({"status": "error", "message": "URL is required"}),
                status_code=400,
                mimetype="application/json"
            )

        # Hacer request
        headers = {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
        }
        response = requests.get(url, timeout=30, headers=headers)
        response.raise_for_status()

        soup = BeautifulSoup(response.content, 'html.parser')

        # Extraer datos según selectors
        data = {}
        for key, selector in selectors.items():
            element = soup.select_one(selector)
            data[key] = element.text.strip() if element else None

        result = {
            "status": "success",
            "data": data,
            "execution_path": "azure_function",
            "url": url,
            "timestamp": datetime.utcnow().isoformat()
        }

        logging.info(f"Successfully scraped: {url}")

        return func.HttpResponse(
            json.dumps(result),
            mimetype="application/json"
        )

    except requests.exceptions.RequestException as e:
        logging.error(f"Request error: {str(e)}")
        return func.HttpResponse(
            json.dumps({"status": "error", "message": f"Request failed: {str(e)}"}),
            status_code=500,
            mimetype="application/json"
        )
    except Exception as e:
        logging.error(f"Error: {str(e)}")
        return func.HttpResponse(
            json.dumps({"status": "error", "message": str(e)}),
            status_code=500,
            mimetype="application/json"
        )


@app.route(route="health", methods=["GET"], auth_level=func.AuthLevel.ANONYMOUS)
def health_check(req: func.HttpRequest) -> func.HttpResponse:
    """
    Health check endpoint
    """
    return func.HttpResponse(
        json.dumps({
            "status": "healthy",
            "timestamp": datetime.utcnow().isoformat(),
            "service": "azure-scraper"
        }),
        mimetype="application/json"
    )
