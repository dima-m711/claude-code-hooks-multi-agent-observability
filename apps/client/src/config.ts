const SERVER_PORT = import.meta.env.VITE_API_PORT || '4000';
const PORTLESS_PORT = import.meta.env.VITE_PORTLESS_PORT || '1355';

const usePortless = import.meta.env.VITE_USE_PORTLESS === 'true';

const fallbackApiUrl = `http://localhost:${SERVER_PORT}`;
const fallbackWsUrl = `ws://localhost:${SERVER_PORT}/stream`;

const portlessApiUrl = `http://api.observability.localhost:${PORTLESS_PORT}`;
const portlessWsUrl = `ws://api.observability.localhost:${PORTLESS_PORT}/stream`;

export const API_BASE_URL = import.meta.env.VITE_API_URL || (usePortless ? portlessApiUrl : fallbackApiUrl);
export const WS_URL = import.meta.env.VITE_WS_URL || (usePortless ? portlessWsUrl : fallbackWsUrl);
