"""Local document extraction, no network or business mutations."""
import io
import zipfile
from pathlib import PurePath

MAX_BYTES = 8 * 1024 * 1024
MAX_TEXT = 8000

def extract_document(filename, data):
    if not isinstance(data, bytes) or not 0 < len(data) <= MAX_BYTES:
        raise ValueError("DOCUMENT_SIZE")
    ext = PurePath(filename).suffix.lower()
    blocks = []
    def add(location, text):
        if text and text.strip():
            blocks.append({"location": location, "text": text})
        if sum(len(b["text"]) + len(b["location"]) + 4 for b in blocks) > MAX_TEXT:
            raise ValueError("DOCUMENT_TEXT_LIMIT")
    if ext in (".xlsx", ".docx"):
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            entries = z.infolist()
            if len(entries) > 2000 or sum(e.file_size for e in entries) > 32 * 1024 * 1024:
                raise ValueError("DOCUMENT_ARCHIVE_LIMIT")
            if any(e.flag_bits & 1 for e in entries):
                raise ValueError("ENCRYPTED_DOCUMENT")
    if ext == ".xlsx":
        from openpyxl import load_workbook
        book = load_workbook(io.BytesIO(data), read_only=True, data_only=True, keep_links=False)
        try:
            if len(book.worksheets) > 20:
                raise ValueError("SHEET_LIMIT")
            for sheet in book.worksheets:
                if (sheet.max_row or 0) > 1000 or (sheet.max_column or 0) > 50:
                    raise ValueError("SHEET_DIMENSION_LIMIT")
                for i, row in enumerate(sheet.iter_rows(max_row=min(sheet.max_row or 1000,1000), max_col=min(sheet.max_column or 50,50), values_only=True), 1):
                    add(f"{sheet.title}!{i}", "\t".join("" if v is None else str(v) for v in row).rstrip())
        finally:
            book.close()
    elif ext == ".docx":
        from docx import Document
        doc = Document(io.BytesIO(data))
        for i,p in enumerate(doc.paragraphs,1):
            add(f"paragraph:{i}",p.text)
        for i,t in enumerate(doc.tables,1):
            for j,row in enumerate(t.rows,1):
                add(f"table:{i}/row:{j}","\t".join(c.text for c in row.cells))
    elif ext == ".pdf":
        import fitz
        with fitz.open(stream=data,filetype="pdf") as doc:
            if doc.needs_pass or len(doc)>30:
                raise ValueError("PDF_LIMIT")
            for i,page in enumerate(doc,1):
                content=page.get_text(sort=True)
                if not content.strip():
                    raise ValueError("OCR_REQUIRED")
                add(f"page:{i}",content)
    elif ext in (".txt",".csv",".tsv"):
        add("text",data.decode("utf-8-sig"))
    elif ext in (".png",".jpg",".jpeg"):
        from PIL import Image
        from rapidocr_onnxruntime import RapidOCR
        import numpy as np
        with Image.open(io.BytesIO(data)) as img:
            if img.width * img.height > 12000000:
                raise ValueError("IMAGE_LIMIT")
            pixels=np.asarray(img.convert("RGB"))[:,:,::-1].copy()
        rows,_=RapidOCR()(pixels)
        for i,row in enumerate(rows or [],1):
            add(f"ocr:{i}",str(row[1]))
    else:
        raise ValueError("UNSUPPORTED_DOCUMENT")
    if not blocks:
        raise ValueError("EMPTY_DOCUMENT")
    return {"blocks":blocks,"text":"\n".join("["+b["location"]+"] "+b["text"] for b in blocks),
            "limitations":["提取结果须与原件核对；Excel公式仅读取缓存值，OCR可能误识别。"]}
