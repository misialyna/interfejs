#!/bin/bash

# BellaBot Interface + watus_project_2 Integration Stop Script
# Autor: MiniMax Agent

echo "=== Zatrzymywanie BellaBot Integration ==="

# Kolory dla output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funkcja do zatrzymywania procesu
stop_process() {
    local name="$1"
    local pid_file="logs/${name,,}.pid"
    
    if [ -f "$pid_file" ]; then
        local pid=$(cat "$pid_file")
        if kill -0 $pid 2>/dev/null; then
            echo -e "${YELLOW}⏹️  Zatrzymywanie $name (PID: $pid)...${NC}"
            kill $pid
            sleep 2
            
            # Force kill jeśli proces nadal działa
            if kill -0 $pid 2>/dev/null; then
                echo -e "${YELLOW}⚡ Wymuszone zatrzymanie $name...${NC}"
                kill -9 $pid
            fi
            
            # Sprawdź czy proces został zatrzymany
            if ! kill -0 $pid 2>/dev/null; then
                echo -e "${GREEN}✅ $name zatrzymany${NC}"
            else
                echo -e "${RED}❌ Nie udało się zatrzymać $name${NC}"
            fi
        else
            echo -e "${YELLOW}⚠️  $name już nie działa${NC}"
        fi
        rm -f "$pid_file"
    else
        echo -e "${YELLOW}⚠️  Brak pliku PID dla $name${NC}"
    fi
}

# Zatrzymaj procesy w odwrotnej kolejności
echo -e "${BLUE}Zatrzymywanie komponentów...${NC}"

stop_process "HTTPServer"
stop_process "BridgeServer"

# Opcjonalnie zatrzymaj procesy watus_project_2
echo ""
echo -e "${BLUE}=== watus_project_2 procesy ===${NC}"
echo -e "${YELLOW}📋 Aby zatrzymać watus_project_2, użyj:${NC}"
echo "   pkill -f 'python run_watus.py'"
echo "   pkill -f 'python run_reporter.py'" 
echo "   pkill -f 'python camera_runner.py'"

# Sprawdź czy wszystko zostało zatrzymane
echo ""
echo -e "${BLUE}=== Sprawdzenie statusu ===${NC}"

# Sprawdź porty
for port in 8080 8081; do
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo -e "${RED}❌ Port $port nadal zajęty${NC}"
    else
        echo -e "${GREEN}✅ Port $port wolny${NC}"
    fi
done

# Informacje o logach
echo ""
echo -e "${BLUE}=== Logi ===${NC}"
if [ -d "logs" ]; then
    echo -e "${YELLOW}📁 Logi dostępne w katalogu 'logs/':${NC}"
    ls -la logs/ 2>/dev/null || echo "   (brak plików logów)"
else
    echo -e "${YELLOW}📁 Katalog logów nie istnieje${NC}"
fi

echo ""
echo -e "${GREEN}🛑 System zatrzymany!${NC}"
echo -e "${BLUE}Aby ponownie uruchomić:${NC} ./start_integration.sh"