import { createServer } from 'node:http';

const port = Number(process.env.PORT || 3000);
const model = process.env.GEMINI_MODEL || 'gemini-3.8-flash';
const fallbackModel = process.env.GEMINI_FALLBACK_MODEL || 'gemini-3.8-flash';
const apiKey = process.env.GEMINI_API_KEY;
const maxBodyBytes = 64_000;
const requestTimes = new Map();

const sendJson = (response, status, body) => {
  response.writeHead(status, {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
  });
  response.end(JSON.stringify(body));
};

const readJson = (request) => new Promise((resolve, reject) => {
  let raw = '';
  let tooLarge = false;
  request.on('data', (chunk) => {
    if (tooLarge) return;
    raw += chunk;
    if (Buffer.byteLength(raw) > maxBodyBytes) {
      tooLarge = true;
      reject(new Error('Ukuran pesan terlalu besar.'));
    }
  });
  request.on('end', () => {
    if (tooLarge) return;
    try {
      resolve(JSON.parse(raw));
    } catch {
      reject(new Error('Format pesan tidak valid.'));
    }
  });
  request.on('error', reject);
});

const server = createServer(async (request, response) => {
  if (request.method === 'OPTIONS') {
    response.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type',
    });
    response.end();
    return;
  }
  if (request.method !== 'POST' || request.url !== '/api/chat') {
    sendJson(response, 404, { error: 'Endpoint tidak ditemukan.' });
    return;
  }
  if (!apiKey) {
    sendJson(response, 503, { error: 'Server belum dikonfigurasi dengan GEMINI_API_KEY.' });
    return;
  }

  const clientIp = request.socket.remoteAddress || 'unknown';
  const now = Date.now();
  const recent = (requestTimes.get(clientIp) || []).filter((time) => now - time < 60_000);
  if (recent.length >= 20) {
    sendJson(response, 429, { error: 'Terlalu banyak pesan. Coba lagi sebentar.' });
    return;
  }
  recent.push(now);
  requestTimes.set(clientIp, recent);

  try {
    const payload = await readJson(request);
    const messages = payload?.messages;
    if (!Array.isArray(messages) || messages.length === 0 || messages.length > 12) {
      sendJson(response, 400, { error: 'Percakapan tidak valid.' });
      return;
    }
    const contents = messages.map((message) => {
      if (!['user', 'assistant'].includes(message?.role)
        || typeof message.content !== 'string'
        || message.content.trim().length === 0
        || message.content.length > 4_000) {
        throw new Error('Pesan tidak valid atau terlalu panjang.');
      }
      return {
        role: message.role === 'assistant' ? 'model' : 'user',
        parts: [{ text: message.content.trim() }],
      };
    });

    const models = [...new Set([model, fallbackModel])];
    let aiResponse;
    let result;
    let activeModel = model;
    for (const modelName of models) {
      activeModel = modelName;
      for (let attempt = 0; attempt < 2; attempt++) {
        aiResponse = await fetch(
          `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(modelName)}:generateContent`,
          {
            method: 'POST',
            headers: {
              'x-goog-api-key': apiKey,
              'Content-Type': 'application/json',
            },
            body: JSON.stringify({
              systemInstruction: {
                parts: [{
                  text: 'Kamu adalah Asisten Splendid, asisten pusat bantuan Pasar Splendid di Kota Malang. Jawab dalam bahasa Indonesia dengan ramah, singkat, dan jelas. Bantu pengguna memahami fitur aplikasi, pasar, komunitas, keamanan akun, dan pengaturan. Jangan meminta kata sandi, kode verifikasi, atau data rahasia. Jangan mengarang transaksi, kebijakan, atau informasi pedagang; jika tidak tahu, katakan dengan jujur dan arahkan ke dukungan manusia.',
                }],
              },
              contents,
              generationConfig: { maxOutputTokens: 500, temperature: 0.5 },
            }),
          },
        );
        result = await aiResponse.json();
        if (aiResponse.ok) break;
        if (aiResponse.status !== 503 || attempt === 1) break;
        await new Promise((resolve) => setTimeout(resolve, 800));
      }
      if (aiResponse.ok || aiResponse.status !== 503) break;
    }

    if (!aiResponse.ok) {
      console.error(
        'Gemini API returned status',
        aiResponse.status,
        result?.error?.status || '',
        result?.error?.message || '',
        `(model ${activeModel})`,
      );
      if (aiResponse.status === 429) {
        sendJson(response, 429, { error: 'Kuota gratis AI sedang habis. Coba lagi setelah kuota tersedia.' });
      } else if (aiResponse.status === 503) {
        sendJson(response, 503, { error: 'Layanan AI sedang padat. Model cadangan juga belum tersedia; tunggu sebentar lalu coba lagi.' });
      } else if (aiResponse.status === 404) {
        sendJson(response, 502, { error: `Model ${activeModel} tidak tersedia untuk project ini.` });
      } else if (aiResponse.status === 400 || aiResponse.status === 401 || aiResponse.status === 403) {
        sendJson(response, 502, { error: `Gemini menolak permintaan (HTTP ${aiResponse.status}). Periksa API key, akses model, dan project di Google AI Studio.` });
      } else {
        sendJson(response, 502, { error: `Gemini sedang bermasalah (HTTP ${aiResponse.status}). Coba lagi nanti.` });
      }
      return;
    }
    const reply = result.candidates?.[0]?.content?.parts
      ?.map((part) => part.text || '')
      .join('\n')
      .trim();
    if (!reply) {
      sendJson(response, 502, { error: 'Asisten AI belum menghasilkan jawaban. Coba kirim ulang.' });
      return;
    }
    sendJson(response, 200, { reply });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Terjadi kesalahan.';
    const status = [
      'Percakapan tidak valid.',
      'Format pesan tidak valid.',
      'Ukuran pesan terlalu besar.',
      'Pesan tidak valid atau terlalu panjang.',
    ].includes(message) ? 400 : 500;
    if (status === 500) console.error('Chat request failed:', message);
    sendJson(response, status, {
      error: status === 400 ? message : 'Chat AI gagal diproses. Coba lagi.',
    });
  }
});

server.listen(port, '0.0.0.0', () => {
  console.log(`Pasar Splendid Gemini chat listening on port ${port}`);
});
