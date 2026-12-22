import http from 'http';
import os from 'os';
import { app } from './app';
import { env } from './config/env.config';
import { logger } from './config/logger';
import { connectDatabase } from './config/database';
import { connectRedis } from './config/redis';
import { initializeFirebase } from './config/firebase';
import { initializeSocket } from './sockets/socket.server';
import { startInactivityJob } from './jobs/inactivity.job';
import { startBarakahReminderJob } from './jobs/barakah-reminder.job';

// Helper to get local IP addresses
const getNetworkIp = (): string => {
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const net of interfaces[name] || []) {
      if (net.family === 'IPv4' && !net.internal) {
        return net.address;
      }
    }
  }
  return '127.0.0.1';
};

const printBanner = (port: number | string) => {
  const localIp = getNetworkIp();
  const apiPrefix = env.API_PREFIX;
  const envMode = env.NODE_ENV.toUpperCase();

  const reset = '\x1b[0m';
  const bold = '\x1b[1m';
  const dim = '\x1b[2m';
  const green = '\x1b[38;5;48m';
  const emerald = '\x1b[38;5;42m';
  const cyan = '\x1b[38;5;51m';
  const yellow = '\x1b[38;5;220m';
  const gray = '\x1b[90m';
  const gold = '\x1b[38;5;214m';

  console.log('\n');
  console.log(`${emerald}  ╔═══════════════════════════════════════════════════════════════════════════════╗${reset}`);
  console.log(`${emerald}  ║                                                                               ║${reset}`);
  console.log(`${emerald}  ║   ${gold}${bold}🕌  HALALSWIPE BACKEND SERVER (Nikah & Matrimonial Platform)${reset}${emerald}           ║${reset}`);
  console.log(`${emerald}  ║   ${dim}Enterprise Grade • Halal Roadmap • Realtime Sockets • AI Advisor${reset}${emerald}            ║${reset}`);
  console.log(`${emerald}  ║                                                                               ║${reset}`);
  console.log(`${emerald}  ╠═══════════════════════════════════════════════════════════════════════════════╣${reset}`);
  console.log(`${emerald}  ║                                                                               ║${reset}`);
  console.log(`${emerald}  ║   ${bold}● Environment :${reset} ${yellow}${bold}${envMode}${reset}                                             ║${reset}`);
  console.log(`${emerald}  ║   ${bold}● Database    :${reset} ${green}MongoDB Atlas Connected 🍃${reset}                                ║${reset}`);
  console.log(`${emerald}  ║   ${bold}● Realtime    :${reset} ${cyan}Socket.io & Barakah Video Room ⚡${reset}                        ║${reset}`);
  console.log(`${emerald}  ║                                                                               ║${reset}`);
  console.log(`${emerald}  ║   ${bold}🌐 Access Endpoints:${reset}                                                        ║${reset}`);
  console.log(`${emerald}  ║   ${dim}├─ Local      :${reset} ${cyan}${bold}http://localhost:${port}${apiPrefix}${reset}                                 ║${reset}`);
  console.log(`${emerald}  ║   ${dim}├─ Network    :${reset} ${cyan}${bold}http://${localIp}:${port}${apiPrefix}${reset}                                ║${reset}`);
  console.log(`${emerald}  ║   ${dim}└─ Health     :${reset} ${green}http://localhost:${port}/health${reset}                                      ║${reset}`);
  console.log(`${emerald}  ║                                                                               ║${reset}`);
  console.log(`${emerald}  ╚═══════════════════════════════════════════════════════════════════════════════╝${reset}`);
  console.log(`\n  ${gray}» Ready for incoming requests... Logs stream below:${reset}\n`);
};

const bootstrap = async (): Promise<void> => {
  try {
    const server = http.createServer(app);

    // Initialize WebSockets
    initializeSocket(server);

    // Initialize 3rd-party services & databases
    await connectDatabase();
    await connectRedis();
    initializeFirebase();
    startInactivityJob();
    startBarakahReminderJob();

    const PORT = env.PORT || 5000;
    server.listen(PORT, () => {
      printBanner(PORT);
    });

    const shutdown = async () => {
      console.log(`\n\x1b[31m🛑 Gracefully shutting down HalalSwipe server...\x1b[0m`);
      server.close(() => {
        console.log(`\x1b[90mServer closed successfully.\x1b[0m`);
        process.exit(0);
      });
    };

    process.on('SIGTERM', shutdown);
    process.on('SIGINT', shutdown);
  } catch (error) {
    logger.error('❌ Failed to start server:', error);
    process.exit(1);
  }
};

bootstrap();
