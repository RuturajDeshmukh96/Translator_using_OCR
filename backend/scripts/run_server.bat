@echo off
echo =======================================================
echo LinguaBridge Backend - FastAPI Server
echo =======================================================
echo Note: Ensure you have activated your virtual environment
echo       and run: pip install -r requirements.txt
echo.

cd /d %~dp0\..
set PYTHONIOENCODING=utf-8
set PYTHONUTF8=1
.\venv\Scripts\uvicorn.exe app.main:app --host 0.0.0.0 --port 8000 --reload
