import http from 'node:http';
import { handleSpotifyProxyRequest } from './worker.mjs';

const PORT = Number(process.env.PORT ?? 8787);
const HOST = process.env.HOST ?? '127.0.0.1';

const server = http.createServer(async (req, res) => {
  try {
    const protocol = req.headers['x-forwarded-proto'] ?? 'http';
    const host = req.headers.host ?? `${HOST}:${PORT}`;
    const fullUrl = new URL(req.url ?? '/', `${protocol}://${host}`);

    const chunks = [];
    if (req.method !== 'GET' && req.method !== 'HEAD') {
      for await (const chunk of req) {
        chunks.push(chunk);
      }
    }

    const webRequest = new Request(fullUrl.toString(), {
      method: req.method,
      headers: req.headers,
      body: chunks.length > 0 ? Buffer.concat(chunks) : undefined,
    });

    const webResponse = await handleSpotifyProxyRequest(webRequest, process.env);

    res.statusCode = webResponse.status;
    webResponse.headers.forEach((value, key) => {
      res.setHeader(key, value);
    });

    const bodyBuffer = Buffer.from(await webResponse.arrayBuffer());
    res.end(bodyBuffer);
  } catch (err) {
    res.statusCode = 500;
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.end(JSON.stringify({ error: err?.message ?? 'Proxy error' }));
  }
});

server.listen(PORT, HOST, () => {
  console.log(`Dunda Spotify proxy listening at http://${HOST}:${PORT}`);
});
