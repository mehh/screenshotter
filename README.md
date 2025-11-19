# Screenshotter

A Node.js tool for taking full-page screenshots of multiple URLs using Puppeteer with automatic retry logic.

## Features

- 📸 Full-page screenshots using Puppeteer/Chrome
- 🔁 Automatic retry on errors (up to 5 attempts)
- ⏱️ Configurable retry delays
- 📊 Progress tracking and statistics
- 🎯 Network idle detection for reliable captures

## Installation

```bash
npm install
```

## Usage

1. Copy the example URLs file:
   ```bash
   cp urls.txt.example urls.txt
   ```

2. Edit `urls.txt` with your target URLs (one per line)

3. Run the screenshotter:
   ```bash
   node screenshotter.js
   ```

   Or use the shell script wrapper:
   ```bash
   bash xsolla-screenshotter.sh
   ```

## Configuration

The script includes the following configurable options in `screenshotter.js`:

- `MAX_RETRIES`: Number of retry attempts per URL (default: 5)
- `RETRY_DELAY_MS`: Delay between retries in milliseconds (default: 4000)
- `outDir`: Output directory for screenshots (default: `screenshots`)

## Output

Screenshots are saved to the `screenshots/` directory with filenames based on the URL path.

## Requirements

- Node.js
- Puppeteer (installed via npm)

