#!/bin/bash

# BellaBot Interface + watus_project_2 Integration Startup Script
# Autor: MiniMax Agent

echo "=== BellaBot Interface + watus_project_2 Integration ==="
echo "Uruchamianie kompletnego systemu..."
echo ""

# Kolory dla output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funkcja do sprawdzania czy port jest zajęty
check_port() {
    local port=$1
    local service=$2
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  Port $port jest zajęty. $service może już działać.${NC}"
        return 1
    else
        return 0
    fi
}

# Funkcja do uruchamiania procesów w tle
start_process() {
    local cmd="$1"
    local name="$2"
    local port="$3"
    local dir="$4"
    
    echo -e "${BLUE}Uruchamianie $name...${NC}"
    
    if [ ! -z "$port" ]; then
        if ! check_port "$port" "$name"; then
            echo -e "${YELLOW}⏭️  Pomijam $name (port $port zajęty)${NC}"
            return 1
        fi
    fi
    
    cd "$dir"
    nohup $cmd > "../logs/${name,,}.log" 2>&1 &
    local pid=$!
    echo "$pid" > "../logs/${name,,}.pid"
    echo -e "${GREEN}✅ $name uruchomiony (PID: $pid)${NC}"
    
    # Sprawdź czy proces się uruchomił
    sleep 2
    if kill -0 $pid 2>/dev/null; then
        echo -e "${GREEN}✅ $name działa poprawnie${NC}"
        return 0
    else
        echo -e "${RED}❌ $name nie mógł się uruchomić${NC}"
        return 1
    fi
}

# Tworzenie katalogów
echo -e "${BLUE}Przygotowanie środowiska...${NC}"
mkdir -p logs
mkdir -p data/watus_audio

# Sprawdzenie czy jesteśmy w odpowiednim katalogu
if [ ! -f "bellabot_interface_perfect.html" ]; then
    echo -e "${RED}❌ Błąd: Uruchom skrypt z katalogu głównego workspace${NC}"
    exit 1
fi

if [ ! -d "watus_project_2" ]; then
    echo -e "${RED}❌ Błąd: Katalog watus_project_2 nie istnieje${NC}"
    exit 1
fi

# Uruchamianie komponentów
echo ""
echo -e "${BLUE}=== Uruchamianie komponentów ===${NC}"

# 1. WebSocket Bridge Server
start_process "python bellabot_websocket_bridge.py" "BridgeServer" "8080" "/workspace"

# 2. HTTP Server dla interfejsu
start_process "python -m http.server 8081" "HTTPServer" "8081" "/workspace"

# 3. Sprawdzenie czy watus_project_2 może zostać uruchomiony
if [ -f "watus_project_2/run_watus.py" ]; then
    echo -e "${YELLOW}📋 Instrukcje dla watus_project_2:${NC}"
    echo "   W osobnych terminalach uruchom:"
    echo "   cd watus_project_2 && python run_watus.py"
    echo "   cd watus_project_2 && python run_reporter.py"
    if [ -f "watus_project_2/camera_runner.py" ]; then
        echo "   cd watus_project_2 && python camera_runner.py"
    fi
fi

# 4. Informacje o statusie
echo ""
echo -e "${BLUE}=== Status systemu ===${NC}"

# Sprawdź procesy
if [ -f "logs/bridgeserver.pid" ] && kill -0 $(cat logs/bridgeserver.pid) 2>/dev/null; then
    echo -e "${GREEN}✅ WebSocket Bridge Server: DZIAŁA${NC}"
else
    echo -e "${RED}❌ WebSocket Bridge Server: NIE DZIAŁA${NC}"
fi

if [ -f "logs/httpserver.pid" ] && kill -0 $(cat logs/httpserver.pid) 2>/dev/null; then
    echo -e "${GREEN}✅ HTTP Server: DZIAŁA${NC}"
else
    echo -e "${RED}❌ HTTP Server: NIE DZIAŁA${NC}"
fi

# Informacje o dostępie
echo ""
echo -e "${BLUE}=== Dostęp do interfejsu ===${NC}"
echo -e "${GREEN}🌐 Interfejs BellaBot:${NC} http://localhost:8081/bellabot_interface_perfect.html"
echo -e "${GREEN}🔗 WebSocket Bridge:${NC} ws://localhost:8080"
echo ""

# Sprawdź czy interfejs jest dostępny
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8081/bellabot_interface_perfect.html | grep -q "200"; then
    echo -e "${GREEN}✅ Interfejs BellaBot jest dostępny!${NC}"
else
    echo -e "${YELLOW}⚠️  Interfejs może nie być jeszcze gotowy${NC}"
fi

echo ""
echo -e "${BLUE}=== Instrukcje ===${NC}"
echo "1. Otwórz w przeglądarce: http://localhost:8081/bellabot_interface_perfect.html"
echo "2. Sprawdź status 'WebSocket: Połączony'"
echo "3. Testuj przyciski stanów"
echo "4. Uruchom watus_project_2 w osobnych terminalach dla pełnej funkcjonalności"
echo ""
echo -e "${YELLOW}📁 Logi:${NC}"
echo "   - Bridge Server: logs/bridgeserver.log"
echo "   - HTTP Server: logs/httpserver.log"
echo ""
echo -e "${YELLOW}🛑 Zatrzymaj wszystko:${NC}"
echo "   ./stop_integration.sh"
echo ""

# Automatyczne otwarcie przeglądarki (opcjonalne)
if command -v xdg-open > /dev/null; then
    echo -e "${BLUE}Otwieranie interfejsu w przeglądarce...${NC}"
    xdg-open http://localhost:8081/bellabot_interface_perfect.html 2>/dev/null &
elif command -v open > /dev/null; then
    echo -e "${BLUE}Otwieranie interfejsu w przeglądarce...${NC}"
    open http://localhost:8081/bellabot_interface_perfect.html 2>/dev/null &
fi

echo -e "${GREEN}🚀 System uruchomiony!${NC}"