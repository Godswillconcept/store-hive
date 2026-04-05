const localtunnel = require('localtunnel');
const fs = require('fs');
const path = require('path');

const PORT = 3021;
const SUBDOMAIN = 'store-hive';

const adminConfigPath = path.join(__dirname, '../admin/lib/core/api_config.dart');
const clientConfigPath = path.join(__dirname, '../client/lib/core/api_config.dart');

async function startTunnel(retries = 0) {
  const subdomain = retries > 0 ? `${SUBDOMAIN}-${retries}` : SUBDOMAIN;
  
  try {
    console.log(`\n📡 Requesting tunnel for ${subdomain} on port ${PORT}...`);
    
    const tunnel = await localtunnel({ 
      port: PORT,
      subdomain: subdomain
    });

    if (!tunnel.url) {
      throw new Error('LocalTunnel server returned an empty URL (503 Service Unavailable).');
    }

    const url = tunnel.url;
    console.log(`\n🚀 Tunnel is live at: ${url}`);
    
    // Update Flutter config files
    updateFlutterConfig(adminConfigPath, url);
    updateFlutterConfig(clientConfigPath, url);

    console.log('\n✅ All Flutter apps updated!');
    console.log('Press Ctrl+C to stop the tunnel.');

    tunnel.on('error', (err) => {
      console.error('\n⚠️ Tunnel Error:', err.message);
      tunnel.close();
      setTimeout(() => startTunnel(retries + 1), 5000);
    });

    tunnel.on('close', () => {
      console.log('\nTunnel closed.');
    });

  } catch (err) {
    console.error('\n❌ Connection Error:', err.message);
    const delay = retries < 5 ? 5000 : 30000;
    console.log(`Retrying with ${SUBDOMAIN}-${retries + 1} in ${delay/1000}s...`);
    setTimeout(() => startTunnel(retries + 1), delay);
  }
}

startTunnel();

function updateFlutterConfig(filePath, newUrl) {
  if (!fs.existsSync(filePath)) {
    console.warn(`⚠️ Warning: ${filePath} not found. Skipping update.`);
    return;
  }

  try {
    let content = fs.readFileSync(filePath, 'utf8');
    
    // Replace tunnelUrl value
    content = content.replace(
      /static const String tunnelUrl = ".*";/,
      `static const String tunnelUrl = "${newUrl}";`
    );

    // Automatically set useTunnel to true
    content = content.replace(
      /static const bool useTunnel = false;/,
      'static const bool useTunnel = true;'
    );

    fs.writeFileSync(filePath, content);
    console.log(`Updated: ${path.basename(filePath)}`);
  } catch (err) {
    console.error(`Error updating ${filePath}:`, err);
  }
}
