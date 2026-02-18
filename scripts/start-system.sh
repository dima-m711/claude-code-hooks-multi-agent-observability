#!/bin/bash

echo "🚀 Starting Multi-Agent Observability System"
echo "==========================================="

GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

PORTLESS_PORT=${PORTLESS_PORT:-1355}

echo -e "${BLUE}Configuration:${NC}"
echo -e "  Portless Proxy: ${GREEN}http://localhost:$PORTLESS_PORT${NC}"
echo -e "  Client URL:     ${GREEN}http://observability.localhost:$PORTLESS_PORT${NC}"
echo -e "  Server API:     ${GREEN}http://api.observability.localhost:$PORTLESS_PORT${NC}"

portless proxy start -p $PORTLESS_PORT 2>/dev/null
sleep 1

echo -e "\n${GREEN}Starting server...${NC}"
cd "$PROJECT_ROOT/apps/server"
VITE_USE_PORTLESS=true bun run dev &
SERVER_PID=$!

echo -e "${YELLOW}Waiting for server to start...${NC}"
for i in {1..10}; do
    if curl -s "http://api.observability.localhost:$PORTLESS_PORT/health" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Server is ready!${NC}"
        break
    fi
    sleep 1
done

echo -e "\n${GREEN}Starting client...${NC}"
cd "$PROJECT_ROOT/apps/client"
VITE_USE_PORTLESS=true bun run dev &
CLIENT_PID=$!

echo -e "${YELLOW}Waiting for client to start...${NC}"
for i in {1..10}; do
    if curl -s "http://observability.localhost:$PORTLESS_PORT" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Client is ready!${NC}"
        break
    fi
    sleep 1
done

echo -e "\n${BLUE}============================================${NC}"
echo -e "${GREEN}✅ Multi-Agent Observability System Started${NC}"
echo -e "${BLUE}============================================${NC}"
echo
echo -e "🖥️  Client:    ${GREEN}http://observability.localhost:$PORTLESS_PORT${NC}"
echo -e "🔌 Server API: ${GREEN}http://api.observability.localhost:$PORTLESS_PORT${NC}"
echo -e "📡 WebSocket:  ${GREEN}ws://api.observability.localhost:$PORTLESS_PORT/stream${NC}"
echo
echo -e "📝 Process IDs:"
echo -e "   Server PID: ${YELLOW}$SERVER_PID${NC}"
echo -e "   Client PID: ${YELLOW}$CLIENT_PID${NC}"
echo
echo -e "To stop the system, run: ${YELLOW}./scripts/reset-system.sh${NC}"
echo
echo -e "${BLUE}Press Ctrl+C to stop both processes${NC}"

cleanup() {
    echo -e "\n${YELLOW}Shutting down...${NC}"
    kill $SERVER_PID 2>/dev/null
    kill $CLIENT_PID 2>/dev/null
    echo -e "${GREEN}✅ Stopped all processes${NC}"
    exit 0
}

trap cleanup INT

wait $SERVER_PID $CLIENT_PID
