import winston from 'winston';
import path from 'path';
import 'winston-daily-rotate-file';

// Modern ANSI color palette
const colors = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  dim: '\x1b[2m',
  cyan: '\x1b[36m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  red: '\x1b[31m',
  magenta: '\x1b[35m',
  blue: '\x1b[34m',
  gray: '\x1b[90m',
  bgEmerald: '\x1b[48;5;29m\x1b[97m',
  bgAmber: '\x1b[48;5;178m\x1b[16m',
  bgRose: '\x1b[48;5;161m\x1b[97m',
  bgBlue: '\x1b[48;5;27m\x1b[97m',
};

const getLevelBadge = (level: string) => {
  switch (level.toLowerCase()) {
    case 'info':
      return `${colors.bgEmerald} INFO ${colors.reset}`;
    case 'warn':
      return `${colors.bgAmber} WARN ${colors.reset}`;
    case 'error':
      return `${colors.bgRose} ERROR ${colors.reset}`;
    case 'debug':
      return `${colors.bgBlue} DEBUG ${colors.reset}`;
    default:
      return `[${level.toUpperCase()}]`;
  }
};

const logsDirectory = path.join(process.cwd(), 'logs');

export const logger = winston.createLogger({
  level: process.env.NODE_ENV === 'production' ? 'info' : 'debug',
  format: winston.format.combine(
    winston.format.timestamp({ format: 'HH:mm:ss' }),
    winston.format.errors({ stack: true }),
    winston.format.splat(),
    winston.format.json(),
  ),
  transports: [
    new winston.transports.Console({
      format: winston.format.combine(
        winston.format.printf(({ timestamp, level, message, stack }) => {
          const badge = getLevelBadge(level);
          const time = `${colors.gray}${timestamp}${colors.reset}`;
          return `${colors.gray}[${time}]${colors.reset} ${badge} ${colors.bright}${stack || message}${colors.reset}`;
        }),
      ),
    }),
    new winston.transports.DailyRotateFile({
      dirname: logsDirectory,
      filename: 'error-%DATE%.log',
      datePattern: 'YYYY-MM-DD',
      level: 'error',
      maxFiles: '14d',
    }),
    new winston.transports.DailyRotateFile({
      dirname: logsDirectory,
      filename: 'combined-%DATE%.log',
      datePattern: 'YYYY-MM-DD',
      maxFiles: '14d',
    }),
  ],
});
