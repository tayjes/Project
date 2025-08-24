from fastapi import APIRouter, File, UploadFile, Depends, HTTPException, Form
from fastapi.security import OAuth2PasswordRequestForm
from datetime import timedelta
from .database import users_collection
from .utils import verify_password, hash_password, create_access_token, ACCESS_TOKEN_EXPIRE_MINUTES, get_current_user

router = APIRouter()

@router.post("/signup")
async def signup(username: str = Form(), password: str = Form()):  # Add Form()
    existing = await users_collection.find_one({"username": username})
    if existing:
        raise HTTPException(status_code=400, detail="Username already exists")
    hashed_pw = hash_password(password)
    new_user = {"username": username, "hashed_password": hashed_pw}
    result = await users_collection.insert_one(new_user)
    return {"id": str(result.inserted_id), "username": username}

@router.post("/login")
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = await users_collection.find_one({"username": form_data.username})
    if not user or not verify_password(form_data.password, user["hashed_password"]):
        raise HTTPException(status_code=401, detail="Invalid username or password")

    access_token_expires = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": user["username"]}, expires_delta=access_token_expires
    )
    return {"access_token": access_token, "token_type": "bearer"}
