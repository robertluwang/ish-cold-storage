#!/usr/bin/env python3
import http.server
import socketserver
import os
import sys

# Configuration
PORT = 8000
STORAGE_DIR = "/root/storage"

# Ensure directory exists and move into it
os.makedirs(STORAGE_DIR, exist_ok=True)
os.chdir(STORAGE_DIR)

class UploadHandler(http.server.SimpleHTTPRequestHandler):
    """
    Extends the built-in HTTP request handler to support PUT requests.
    GET requests (downloads/listing) are handled natively by the parent class.
    """
    def do_PUT(self):
        # Extract filename from the URL path to prevent path traversal
        filename = os.path.basename(self.path)
        
        if not filename:
            self.send_error(400, "Bad Request: No filename provided")
            return
            
        try:
            # Read the content length to know how many bytes to write
            file_length = int(self.headers.get('Content-Length', 0))
            
            # Write the data to disk
            with open(filename, 'wb') as f:
                f.write(self.rfile.read(file_length))
                
            # Acknowledge receipt
            self.send_response(201, "Created")
            self.end_headers()
        except Exception as e:
            self.send_error(500, f"Internal Server Error: {str(e)}")

if __name__ == "__main__":
    try:
        with socketserver.TCPServer(("0.0.0.0", PORT), UploadHandler) as httpd:
            print("Cold Storage Node Active.")
            print(f"Serving files from: {os.getcwd()} on port {PORT}")
            httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nShutting down server.")
        sys.exit(0)

