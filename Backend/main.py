from fastapi import FastAPI
from .auth import router as auth_router
from .files import router as files_router

app = FastAPI()

# Register routers
app.include_router(auth_router, tags=["Auth"])
app.include_router(files_router, tags=["Files"])
