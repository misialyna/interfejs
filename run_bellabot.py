#!/usr/bin/env python3
"""
Uruchomiacz BellaBot Interface z watus_project_2
Rozpoczyna wszystkie komponenty systemu
"""

import subprocess
import time
import sys
import os
from pathlib import Path

def run_command(cmd, name, wait_time=2):
    """Uruchom komendę w tle"""
    print(f"🚀 Uruchamianie {name}...")
    try:
        process = subprocess.Popen(cmd, shell=True)
        time.sleep(wait_time)
        if process.poll() is None:
            print(f"✅ {name} uruchomiony pomyślnie")
            return process
        else:
            print(f"❌ {name} nie udało się uruchomić")
            return None
    except Exception as e:
        print(f"❌ Błąd uruchamiania {name}: {e}")
        return None

def main():
    print("=== BellaBot Interface + watus_project_2 ===")
    print("Uruchamianie kompletnego systemu...")
    print()
    
    processes = []
    
    # Sprawdź czy jesteśmy w odpowiednim katalogu
    if not Path("bellabot_interface.html").exists():
        print("❌ Błąd: Brak bellabot_interface.html")
        print("💡 Uruchom z katalogu watus_project_2")
        sys.exit(1)
    
    if not Path("bellabot_websocket_bridge.py").exists():
        print("❌ Błąd: Brak bellabot_websocket_bridge.py")
        print("💡 Uruchom z katalogu watus_project_2")
        sys.exit(1)
    
    # Uruchom WebSocket Bridge Server
    bridge_process = run_command(
        "python bellabot_websocket_bridge.py", 
        "WebSocket Bridge Server",
        wait_time=3
    )
    if bridge_process:
        processes.append(bridge_process)
    
    # Uruchom BellaBot Interface (HTTP Server)
    interface_process = run_command(
        "python -m http.server 8081", 
        "BellaBot Interface HTTP Server",
        wait_time=2
    )
    if interface_process:
        processes.append(interface_process)
    
    # Uruchom watus_project_2 (w osobnych terminalach)
    print()
    print("📋 Instrukcje dla watus_project_2:")
    print("   Otwórz nowe terminale i uruchom:")
    print("   python run_watus.py      # Terminal 1")
    print("   python run_reporter.py   # Terminal 2")
    print("   python camera_runner.py  # Terminal 3 (opcjonalnie)")
    print()
    
    print("🌐 Dostęp do interfejsu:")
    print("   http://localhost:8081/bellabot_interface.html")
    print()
    
    print("💡 Aby zatrzymać wszystko:")
    print("   Naciśnij Ctrl+C")
    print("   Lub użyj: kill $(pgrep -f 'python.*bellabot\\|python.*http.server')")
    print()
    
    print("🎉 System BellaBot Interface gotowy!")
    print("=" * 50)
    
    try:
        # Czekaj na Ctrl+C
        while True:
            time.sleep(1)
            
            # Sprawdź czy procesy nadal działają
            for i, process in enumerate(processes):
                if process.poll() is not None:
                    print(f"⚠️  Proces {i} został zakończony")
            
    except KeyboardInterrupt:
        print("\n🛑 Zatrzymywanie systemu...")
        
        # Zatrzymaj wszystkie procesy
        for process in processes:
            if process and process.poll() is None:
                process.terminate()
                process.wait()
        
        print("✅ System zatrzymany")

if __name__ == "__main__":
    main()