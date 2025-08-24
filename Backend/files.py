from fastapi import APIRouter, File, UploadFile, Depends, HTTPException
from fastapi.responses import FileResponse
import os, shutil, mimetypes
from .utils import get_current_user

router = APIRouter()

UPLOAD_FOLDER = r"D:\New folder"
os.makedirs(UPLOAD_FOLDER, exist_ok=True)

@router.post("/upload/")
async def upload_file(file: UploadFile = File(...), user=Depends(get_current_user)):
    file_location = os.path.join(UPLOAD_FOLDER, file.filename)
    with open(file_location, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)
    return {"filename": file.filename, "saved_to": file_location}


@router.get("/files/")
async def list_files(user=Depends(get_current_user)):
    files_info = []
    for filename in os.listdir(UPLOAD_FOLDER):
        file_path = os.path.join(UPLOAD_FOLDER, filename)
        if os.path.isfile(file_path):
            mime_type, _ = mimetypes.guess_type(file_path)
            files_info.append({
                "filename": filename,
                "type": mime_type or "unknown"
            })
    return {"files": files_info}


@router.get("/view/{filename}")
async def view_file(filename: str, user=Depends(get_current_user)):
    file_path = os.path.join(UPLOAD_FOLDER, filename)
    if not os.path.isfile(file_path):
        raise HTTPException(status_code=404, detail="File not found")
    return FileResponse(file_path, media_type="application/octet-stream", filename=filename)
