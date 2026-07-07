// Central API base URL configuration.
//
// - Local development (npm run dev): defaults to http://localhost:3001
// - Docker / production: set VITE_API_URL at build time, e.g. VITE_API_URL=/api-proxy
//   or leave it as "" when nginx proxies /api/* to the backend on the same origin.
const API_BASE_URL =
  import.meta.env.VITE_API_URL !== undefined
    ? import.meta.env.VITE_API_URL
    : "http://localhost:3001";

export default API_BASE_URL;
