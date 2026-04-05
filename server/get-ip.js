const os = require('os');
const interfaces = os.networkInterfaces();

console.log('--- LOCAL NETWORK IP ADDRESSES ---');
for (const devName in interfaces) {
  const iface = interfaces[devName];

  for (let i = 0; i < iface.length; i++) {
    const alias = iface[i];
    if (alias.family === 'IPv4' && alias.address !== '127.0.0.1' && !alias.internal) {
      console.log(`${devName}: ${alias.address}`);
    }
  }
}
console.log('---------------------------------');
console.log('Use one of these in your Flutter AppConfig!');
