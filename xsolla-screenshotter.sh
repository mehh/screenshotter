#!/bin/bash
set -e

echo "🔍 Starting Xsolla screenshot capture..."

# Ensure screenshots folder exists
mkdir -p screenshots

# Build Node script dynamically
cat <<'EOF' > screenshotter.js
import fs from 'fs';
import puppeteer from 'puppeteer';

const urls = fs.readFileSync('urls.txt', 'utf-8')
  .split('\n')
  .map(u => u.trim())
  .filter(Boolean);

const outDir = 'screenshots';
if (!fs.existsSync(outDir)) fs.mkdirSync(outDir);

const MAX_RETRIES = 5;       // ⬅️ retry limit per URL
const RETRY_DELAY_MS = 4000; // ⬅️ wait 4s between retries

const delay = (ms) => new Promise(res => setTimeout(res, ms));

(async () => {
  console.log(`Found ${urls.length} URLs to capture...`);
  const browser = await puppeteer.launch({
    headless: true,
    defaultViewport: { width: 1600, height: 900 },
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  });

  const page = await browser.newPage();
  const start = Date.now();
  let success = 0, failed = 0;

  for (let i = 0; i < urls.length; i++) {
    const url = urls[i];
    const slug = url.replace('http://localhost:3000', '')
                    .replace(/^\//, '')
                    .replace(/\//g, '_') || 'home';
    const file = `${outDir}/${slug}.png`;

    console.log(`\n[${i + 1}/${urls.length}] 📸 Capturing ${url}`);
    let attempt = 0;
    let done = false;

    while (!done && attempt < MAX_RETRIES) {
      attempt++;
      const attemptLabel = `Attempt ${attempt}/${MAX_RETRIES}`;
      const t0 = Date.now();

      try {
        const response = await page.goto(url, { waitUntil: 'networkidle2', timeout: 60000 });

        if (!response || !response.ok()) {
          console.warn(`⚠️  ${attemptLabel} failed for ${url} (${response?.status() || 'no response'})`);
          if (attempt < MAX_RETRIES) {
            console.log(`🔁 Retrying in ${RETRY_DELAY_MS / 1000}s...`);
            await delay(RETRY_DELAY_MS);
          } else {
            failed++;
            console.error(`❌ Gave up on ${url} after ${MAX_RETRIES} attempts.`);
          }
          continue;
        }

        await delay(1000); // small rendering buffer
        await page.screenshot({ path: file, fullPage: true });
        const elapsed = ((Date.now() - t0) / 1000).toFixed(1);
        console.log(`✅ Saved ${file} (${elapsed}s)`);
        success++;
        done = true;
      } catch (err) {
        console.warn(`⚠️  ${attemptLabel} error on ${url}: ${err.message}`);
        if (attempt < MAX_RETRIES) {
          console.log(`🔁 Retrying in ${RETRY_DELAY_MS / 1000}s...`);
          await delay(RETRY_DELAY_MS);
        } else {
          failed++;
          console.error(`❌ Gave up on ${url} after ${MAX_RETRIES} attempts due to repeated errors.`);
        }
      }
    }
  }

  const totalElapsed = ((Date.now() - start) / 1000).toFixed(1);
  console.log(`\n🏁 Done! ${success} succeeded, ${failed} failed in ${totalElapsed}s`);
  await browser.close();
})();
EOF

# Ensure Puppeteer is installed
if [ ! -d "node_modules/puppeteer" ]; then
  echo "📦 Installing Puppeteer..."
  npm install puppeteer --no-audit --no-fund --save-dev
fi

# Run the screenshotter
echo "▶️  Running screenshotter..."
node screenshotter.js

# Zip results
echo "🗜️  Zipping screenshots..."
zip -r xsolla_screenshots.zip screenshots

echo "✅ All done! Screenshots zipped as xsolla_screenshots.zip"
