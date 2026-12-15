#!/usr/bin/env python3
"""
Python Dummy API Server with Token Authorization Header Support.
Zero external dependencies required (uses built-in http.server & json).

Endpoints:
1. GET /api/items?page=1&limit=10&search=phone&category=Electronics&sort=price_asc
2. GET /api/categories
3. GET /api/profile
4. POST /api/profile/update
"""

import json
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import parse_qs, urlparse

MOCK_ITEMS = [
    {
        "id": str(i),
        "title": f"Smart Gadget {i}" if i % 2 == 0 else f"Premium Wearable {i}",
        "description": f"High quality product #{i} with advanced capabilities and sleek design.",
        "price": round(29.99 + (i * 12.5), 2),
        "category": ["Electronics", "Fashion", "Home", "Books", "Sports"][i % 5],
        "image_url": f"https://picsum.photos/seed/item{i}/200",
        "rating": round(3.5 + ((i % 15) / 10.0), 1),
        "is_favorite": i % 3 == 0
    }
    for i in range(1, 51)
]

USER_PROFILE = {
    "id": "usr_101",
    "name": "Rahul Sharma",
    "email": "rahul.sharma@example.com",
    "bio": "Senior Flutter Architect | Clean Architecture & SOLID Principles Expert",
    "avatar_url": "https://i.pravatar.cc/300?img=11"
}

class RequestHandler(BaseHTTPRequestHandler):
    def _set_headers(self, status_code=200):
        self.send_response(status_code)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type, Authorization')
        self.end_headers()

    def do_OPTIONS(self):
        self._set_headers(200)

    def _get_auth_token(self):
        auth_header = self.headers.get('Authorization', '')
        if auth_header.startswith('Bearer '):
            return auth_header.split('Bearer ')[1].strip()
        return None

    def do_GET(self):
        parsed_url = urlparse(self.path)
        path = parsed_url.path
        query_params = parse_qs(parsed_url.query)

        auth_token = self._get_auth_token()
        print(f"📥 Received GET {path} | Auth Header Token: {auth_token or 'NONE (Public Request)'}")

        if path == '/api/items':
            self._handle_get_items(query_params)
        elif path == '/api/categories':
            self._handle_get_categories()
        elif path == '/api/profile':
            self._handle_get_profile()
        else:
            self._set_headers(404)
            self.wfile.write(json.dumps({"error": "Endpoint not found"}).encode())

    def do_POST(self):
        parsed_url = urlparse(self.path)
        path = parsed_url.path

        auth_token = self._get_auth_token()
        print(f"📥 Received POST {path} | Auth Header Token: {auth_token or 'NONE'}")

        if path == '/api/profile/update':
            content_length = int(self.headers.get('Content-Length', 0))
            body_bytes = self.rfile.read(content_length)
            try:
                data = json.loads(body_bytes.decode('utf-8'))
                if 'name' in data and data['name']:
                    USER_PROFILE['name'] = data['name']
                if 'bio' in data:
                    USER_PROFILE['bio'] = data['bio']
                if 'avatar_url' in data and data['avatar_url']:
                    USER_PROFILE['avatar_url'] = data['avatar_url']

                self._set_headers(200)
                response = {
                    "status": "success",
                    "message": "Profile updated successfully",
                    "token_received": auth_token is not None,
                    "token": auth_token,
                    "data": USER_PROFILE
                }
                self.wfile.write(json.dumps(response).encode())
            except Exception as e:
                self._set_headers(400)
                self.wfile.write(json.dumps({"error": f"Invalid request body: {str(e)}"}).encode())
        else:
            self._set_headers(404)
            self.wfile.write(json.dumps({"error": "Endpoint not found"}).encode())

    def _handle_get_items(self, query_params):
        page = int(query_params.get('page', ['1'])[0])
        limit = int(query_params.get('limit', ['10'])[0])
        search = query_params.get('search', [''])[0].strip().lower()
        category = query_params.get('category', [''])[0].strip()
        sort_by = query_params.get('sort', ['price_asc'])[0].strip()

        filtered = MOCK_ITEMS

        if search:
            filtered = [
                item for item in filtered
                if search in item['title'].lower() or search in item['description'].lower()
            ]

        if category and category != 'All':
            filtered = [item for item in filtered if item['category'] == category]

        if sort_by == 'price_asc':
            filtered = sorted(filtered, key=lambda x: x['price'])
        elif sort_by == 'price_desc':
            filtered = sorted(filtered, key=lambda x: x['price'], reverse=True)
        elif sort_by == 'rating':
            filtered = sorted(filtered, key=lambda x: x['rating'], reverse=True)

        total_items = len(filtered)
        total_pages = max(1, (total_items + limit - 1) // limit)
        start_idx = (page - 1) * limit
        end_idx = start_idx + limit
        paginated_data = filtered[start_idx:end_idx]

        response = {
            "status": "success",
            "page": page,
            "limit": limit,
            "total_items": total_items,
            "total_pages": total_pages,
            "has_next": page < total_pages,
            "data": paginated_data
        }

        self._set_headers(200)
        self.wfile.write(json.dumps(response, indent=2).encode())

    def _handle_get_categories(self):
        categories = ["Electronics", "Fashion", "Home", "Books", "Sports"]
        response = {
            "status": "success",
            "categories": categories
        }
        self._set_headers(200)
        self.wfile.write(json.dumps(response).encode())

    def _handle_get_profile(self):
        auth_token = self._get_auth_token()
        response = {
            "status": "success",
            "token_received": auth_token is not None,
            "token_used": auth_token,
            "data": USER_PROFILE
        }
        self._set_headers(200)
        self.wfile.write(json.dumps(response, indent=2).encode())

def run_server(port=8000):
    server_address = ('', port)
    httpd = HTTPServer(server_address, RequestHandler)
    print(f"🚀 Python Dummy API Server running at http://localhost:{port}/")
    print(f"👉 Public API (No Token): http://localhost:{port}/api/items")
    print(f"👉 Protected API (Supports Bearer Token): http://localhost:{port}/api/profile")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped.")

if __name__ == '__main__':
    run_server()
