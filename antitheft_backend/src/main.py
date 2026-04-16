# src/main.py
import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# import your routers
from src.routers import devices as devices_router
from src.routers import events as events_router
from src.routers import admin as admin_router
from src.routers import heartbeat
from src.routers import status


def create_app():
    app = FastAPI(title="Anti-Theft IoT Backend")

    # CORS - adjust origins to your frontend app(s)
    origins = [
        "http://localhost",
        "http://localhost:4200",
        "http://localhost:3000",
        "http://10.0.2.2:8000",  # android emulator (if you use this)
        # add your mobile/web production hosts here
    ]

    app.add_middleware(
        CORSMiddleware,
        allow_origins=origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # include routers
    app.include_router(admin_router.router, prefix="/admin")
    app.include_router(devices_router.router)
    app.include_router(events_router.router)
    app.include_router(heartbeat.router)
    app.include_router(status.router)

    @app.get("/health")
    def health():
        return {"ok": True, "status": "healthy"}

    return app

app = create_app()
