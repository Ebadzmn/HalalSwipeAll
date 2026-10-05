import { Request, Response, NextFunction } from 'express';

const colors = {
  reset: '\x1b[0m',
  bold: '\x1b[1m',
  dim: '\x1b[2m',
  cyan: '\x1b[36m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  red: '\x1b[31m',
  magenta: '\x1b[35m',
  blue: '\x1b[34m',
  gray: '\x1b[90m',
  white: '\x1b[37m',
  // Method badges
  badgeGet: '\x1b[48;5;34m\x1b[97m GET \x1b[0m',
  badgePost: '\x1b[48;5;27m\x1b[97m POST \x1b[0m',
  badgePut: '\x1b[48;5;214m\x1b[16m PUT \x1b[0m',
  badgePatch: '\x1b[48;5;172m\x1b[97m PATCH \x1b[0m',
  badgeDelete: '\x1b[48;5;196m\x1b[97m DELETE \x1b[0m',
  badgeOther: '\x1b[48;5;240m\x1b[97m REQ \x1b[0m',
};

const getMethodBadge = (method: string) => {
  switch (method.toUpperCase()) {
    case 'GET': return colors.badgeGet;
    case 'POST': return colors.badgePost;
    case 'PUT': return colors.badgePut;
    case 'PATCH': return colors.badgePatch;
    case 'DELETE': return colors.badgeDelete;
    default: return colors.badgeOther;
  }
};

const getStatusBadge = (status: number) => {
  if (status >= 200 && status < 300) {
    return `\x1b[38;5;82m${status} OK\x1b[0m`;
  } else if (status >= 300 && status < 400) {
    return `\x1b[38;5;226m${status} REDIRECT\x1b[0m`;
  } else if (status >= 400 && status < 500) {
    return `\x1b[38;5;208m${status} CLIENT_ERR\x1b[0m`;
  } else {
    return `\x1b[38;5;196m${status} SERVER_ERR\x1b[0m`;
  }
};

export const loggingMiddleware = (req: Request, res: Response, next: NextFunction) => {
  const start = process.hrtime();
  const clientIp = req.headers['x-forwarded-for'] || req.socket.remoteAddress || '127.0.0.1';

  res.on('finish', () => {
    const [seconds, nanoseconds] = process.hrtime(start);
    const durationMs = (seconds * 1000 + nanoseconds / 1e6).toFixed(2);
    const methodBadge = getMethodBadge(req.method);
    const statusText = getStatusBadge(res.statusCode);
    const timestamp = new Date().toLocaleTimeString('en-US', { hour12: false });

    // Premium structured log line
    const timeStr = `${colors.gray}[${timestamp}]${colors.reset}`;
    const ipStr = `${colors.dim}${clientIp}${colors.reset}`;
    const urlStr = `${colors.bold}${colors.white}${req.originalUrl || req.url}${colors.reset}`;
    const timeTaken = Number(durationMs) > 300 
      ? `\x1b[38;5;208m⚡ ${durationMs}ms\x1b[0m` 
      : `\x1b[38;5;48m⚡ ${durationMs}ms\x1b[0m`;

    console.log(
      `${timeStr} ${methodBadge} ${urlStr} ${colors.gray}→${colors.reset} ${statusText} ${timeTaken} ${colors.gray}(${ipStr})${colors.reset}`
    );
  });

  next();
};
