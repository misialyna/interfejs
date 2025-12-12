# BellaBot Interface + watus_project_2 Integration

## 🎯 Cel integracji
Połączenie interfejsu BellaBot z systemem watus_project_2, umożliwiające:
- Synchronizację stanów między systemami
- Obsługę stanów Watus (listening, processing, speaking) w interfejsie BellaBot
- Komunikację dwukierunkową przez WebSocket Bridge

## 🏗️ Architektura rozwiązania

```
┌─────────────────┐    WebSocket    ┌─────────────────────┐    ZMQ    ┌─────────────────┐
│  BellaBot       │ ◄─────────────► │  WebSocket Bridge  │ ◄────────► │  watus_project  │
│  Interface      │                 │  Server            │           │      _2         │
│  (HTML/JS)      │                 │  (Python)          │           │                 │
└─────────────────┘                 └─────────────────────┘           └─────────────────┘
         │                                   │                                  │
         │                                   │                                  │
         ▼                                   ▼                                  ▼
  Port 8081 (HTTP)                  Port 8080 (WebSocket)              Ports 7780/7781 (ZMQ)
```

## 📋 Kroki uruchomienia

### 1. Uruchomienie watus_project_2
```bash
cd /workspace/watus_project_2

# Uruchom procesy watus_project_2 (w oddzielnych terminalach):
python run_watus.py      # Główny proces audio/voice
python run_reporter.py   # Reporter HTTP API
python camera_runner.py  # Proces kamery (opcjonalnie)
```

### 2. Uruchomienie WebSocket Bridge
```bash
# W nowym terminalu:
cd /workspace
python bellabot_websocket_bridge.py
```

### 3. Uruchomienie interfejsu BellaBot
```bash
# W nowym terminalu:
cd /workspace  
python -m http.server 8081
```

### 4. Test w przeglądarce
Otwórz: `http://localhost:8081/bellabot_interface_perfect.html`

## 🔄 Komunikacja

### Stany Watus → BellaBot
- `listening` → `listening` (nasłuchiwanie)
- `processing` → `thinking` (przetwarzanie)  
- `speaking` → `excited` (mówienie)
- `idle` → `neutral` (bezczynność)

### Komendy BellaBot → Watus
- Zmiana stanu przez interfejs jest publikowana przez ZMQ jako `bellabot.state`

### Format komunikatów WebSocket
```json
// Watus → BellaBot
{
  "type": "state",
  "state": "listening",
  "timestamp": 1703123456.789,
  "source": "watus"
}

// BellaBot → Bridge (i dalej ZMQ)
{
  "type": "state_change", 
  "state": "excited",
  "timestamp": 1703123456.789,
  "source": "bellabot_interface"
}
```

## 🎨 Funkcjonalności interfejsu

### Automatyczna synchronizacja
- Interfejs automatycznie reaguje na zmiany stanu z systemu Watus
- Watus states są mapowane na odpowiednie emotki BellaBot

### Manualne sterowanie  
- Przyciski pozwalają ręcznie zmieniać stan
- Zmiany są publikowane z powrotem do systemu Watus

### Wizualizacja stanów
- Kolorowy wskaźnik statusu
- Animacje twarzy dostosowane do stanu
- Historia zmian stanu w konsoli

## 🛠️ Pliki

- `bellabot_interface_perfect.html` - Główny interfejs BellaBot
- `bellabot_websocket_bridge.py` - Bridge server ZMQ ↔ WebSocket
- `/workspace/watus_project_2/` - Oryginalny projekt watus

## 🔧 Konfiguracja

### Porty
- **8080**: WebSocket Bridge Server
- **8081**: HTTP server dla interfejsu BellaBot  
- **7780**: ZMQ PUB (watus_project_2)
- **7781**: ZMQ SUB (watus_project_2)

### Zmienne środowiskowe (opcjonalne)
```bash
# W pliku .env projektu watus_project_2
ZMQ_PUB_ADDR=tcp://127.0.0.1:7780
ZMQ_SUB_ADDR=tcp://127.0.0.1:7781
```

## 🧪 Testowanie

1. **Test podstawowej komunikacji**:
   - Otwórz interfejs BellaBot
   - Sprawdź status "WebSocket: Połączony"
   - Kliknij różne przyciski stanu

2. **Test synchronizacji z Watus**:
   - Uruchom `python run_watus.py`
   - Obserwuj automatyczne zmiany stanu w interfejsie
   - Sprawdź logi bridge servera

3. **Test dwukierunkowy**:
   - Zmień stan w interfejsie
   - Sprawdź czy zmiana jest publikowana przez ZMQ
   - Zweryfikuj w logach watus_project_2

## 📝 Uwagi

- Bridge server musi być uruchomiony przed interfejsem
- Watus_project_2 musi być uruchomiony dla pełnej funkcjonalności  
- W przypadku problemów sprawdź logi wszystkich komponentów
- System jest odporny na rozłączenia - automatycznie nawiązuje połączenia

## 🚨 Rozwiązywanie problemów

### WebSocket nie łączy się
- Sprawdź czy bridge server działa na porcie 8080
- Sprawdź firewall i porty

### Stany się nie synchronizują  
- Sprawdź czy watus_project_2 jest uruchomiony
- Sprawdź logi bridge servera
- Sprawdź konfigurację ZMQ w pliku .env

### Interface się nie ładuje
- Sprawdź czy serwer HTTP działa na porcie 8081
- Sprawdź konsolę przeglądarki pod kątem błędów JavaScript