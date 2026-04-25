import ssl, http.server

ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain('assets/certs/server_cert.pem', 'assets/certs/server_key.pem')
server = http.server.HTTPServer(('0.0.0.0', 8443), http.server.SimpleHTTPRequestHandler)
server.socket = ctx.wrap_socket(server.socket, server_side=True)
print('Servidor HTTPS en https://0.0.0.0:8443')
server.serve_forever()