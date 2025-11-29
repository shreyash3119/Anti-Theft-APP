# src/main.py
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
import traceback
from src.routers import admin, devices, events, debug

app = FastAPI(title="Anti-Theft IoT Backend - Clean Reset (src)")

app.include_router(admin.router)
app.include_router(devices.router)
app.include_router(events.router)
app.include_router(debug.router)

# Dev exception handler (remove or tighten in production)
@app.exception_handler(Exception)
async def dev_exception_handler(request: Request, exc: Exception):
    tb = "".join(traceback.format_exception(type(exc), exc, exc.__traceback__))
    print("\n=== INTERNAL ERROR ===")
    print(tb)
    print("======================\n")
    return JSONResponse(
        status_code=500,
        content={
            "error": str(exc),
            "traceback": tb.splitlines()[-20:],
        },
    )
