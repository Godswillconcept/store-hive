/**
 * Standardized logger for the StoreHive Express server.
 * 
 * Usage:
 *   const logger = require('./logger');
 *   logger.info('UserController', 'Login attempt', { email });
 *   logger.error('OrderController', 'Failed to save order', error);
 *   logger.http('POST', '/api/user/login', 200);
 */

const LEVELS = {
  debug:   { icon: '🔍', label: 'DEBUG' },
  info:    { icon: 'ℹ️ ', label: 'INFO ' },
  success: { icon: '✅', label: 'OK   ' },
  warn:    { icon: '⚠️ ', label: 'WARN ' },
  error:   { icon: '❌', label: 'ERROR' },
};

function _timestamp() {
  return new Date().toISOString().replace('T', ' ').substring(0, 19);
}

function _log(level, tag, message, extra) {
  const { icon, label } = LEVELS[level];
  const ts = _timestamp();
  console.log(`${icon} [${label}] [${ts}] [${tag}] ${message}`);
  if (extra !== undefined && extra !== null) {
    if (extra instanceof Error) {
      console.log(`       ↳ ${extra.message}`);
    } else if (typeof extra === 'object') {
      console.log(`       ↳`, JSON.stringify(extra, null, 2));
    } else {
      console.log(`       ↳ ${extra}`);
    }
  }
}

const logger = {
  debug:   (tag, msg, extra) => _log('debug',   tag, msg, extra),
  info:    (tag, msg, extra) => _log('info',     tag, msg, extra),
  success: (tag, msg, extra) => _log('success',  tag, msg, extra),
  warn:    (tag, msg, extra) => _log('warn',     tag, msg, extra),
  error:   (tag, msg, extra) => _log('error',    tag, msg, extra),

  /** Log an incoming HTTP request (use as Express middleware) */
  middleware: (req, res, next) => {
    const start = Date.now();
    res.on('finish', () => {
      const ms = Date.now() - start;
      const icon = res.statusCode < 400 ? '✅' : '❌';
      console.log(`${icon} [HTTP ] [${_timestamp()}] ${req.method} ${req.originalUrl} → ${res.statusCode} (${ms}ms)`);
    });
    next();
  },
};

module.exports = logger;
