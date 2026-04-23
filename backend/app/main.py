from fastapi import FastAPI, HTTPException, Depends, File, UploadFile, Form
from pydantic import BaseModel
from sqlalchemy import create_engine, Column, Integer, String, Float, func
from sqlalchemy.orm import declarative_base, sessionmaker, Session
import joblib
import pandas as pd
import os
from passlib.context import CryptContext
import jwt
from datetime import datetime, timedelta
from typing import Optional
import shutil
import random

# IMPORTACIONES PARA EL ENVÍO DE CORREOS
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart

# ==========================================
# 1. INICIALIZAR LA APP
# ==========================================
app = FastAPI(title="ServiceConnect API", version="1.1")

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

# ==========================================
# 2. CARGAR LA IA 
# ==========================================
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

try:
    ruta_modelo = os.path.join(BASE_DIR, 'modelosIA', 'modelo_ServiceConnect_rf.pkl')
    modelo_ia = joblib.load(ruta_modelo)
    print("IA cargada con éxito.")
except Exception as e:
    print(f"Error al cargar la IA: {e}")
    modelo_ia = None

# ==========================================
# 3. CONFIGURACIÓN DE SEGURIDAD Y BD
# ==========================================
SECRET_KEY = "4kl0876k$" 
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24 * 7 

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def verificar_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

def crear_token_acceso(data: dict):
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

DATABASE_URL = "postgresql://admin:secretpassword@db:5432/servicios_app"
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

class UsuarioDB(Base):
    __tablename__ = "users"  
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(255), nullable=False)
    email = Column(String(255), unique=True, index=True, nullable=False)
    password = Column(String(255), nullable=False)
    role = Column(String(255), default='usuario', nullable=False)
    service = Column(String(255), nullable=True)
    phone = Column(String(255), nullable=True)
    address = Column(String(255), nullable=True)
    lat = Column(Float, nullable=True)
    lng = Column(Float, nullable=True)
    image_url = Column(String(255), nullable=True)
    reset_code = Column(String(10), nullable=True) 

class ReviewDB(Base):
    __tablename__ = "reviews"
    id = Column(Integer, primary_key=True, index=True)
    provider_id = Column(Integer)
    user_id = Column(Integer)
    rating = Column(Integer)

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

class CredencialesLogin(BaseModel):
    email: str
    password: str

class UsuarioRegistro(BaseModel):
    name: str
    email: str
    phone: str
    password: str
    role: str
    service: Optional[str] = None

def obtener_password_hash(password):
    return pwd_context.hash(password)

# ==========================================
# RECUPERAR CONTRASEÑA
# ==========================================

SMTP_SERVER = "smtp.gmail.com"
SMTP_PORT = 587
SENDER_EMAIL = "serviceconnectapp2026@gmail.com"
SENDER_PASSWORD = "srtc vote dekr rfru" 

@app.post("/api/auth/recuperar-password")
async def recuperar_password(email: str, db: Session = Depends(get_db)):
    email_limpio = email.strip().lower()
    print(f"🔍 Buscando correo: '{email_limpio}'")
    
    usuario = db.query(UsuarioDB).filter(func.lower(UsuarioDB.email) == email_limpio).first()
    
    if not usuario:
        raise HTTPException(status_code=404, detail="El correo no está registrado en ServiceConnect")
    
    try:
        # Generar código y guardarlo en la BD
        codigo = str(random.randint(100000, 999999))
        usuario.reset_code = codigo
        db.commit()
        
        print(f"🔑 Código {codigo} guardado para {email_limpio}")

        # Enviar el correo
        mensaje = MIMEMultipart()
        mensaje["From"] = SENDER_EMAIL
        mensaje["To"] = email_limpio
        mensaje["Subject"] = f"{codigo} es tu código de recuperación"

        cuerpo_html = f"""
        <div style="font-family: Arial, sans-serif; text-align: center; padding: 30px; background-color: #f9f9f9; border-radius: 10px; max-width: 500px; margin: auto; border: 1px solid #ddd;">
            <h2 style="color: #333;">Recuperación de Contraseña</h2>
            <p style="color: #666; font-size: 16px;">Hola <strong>{usuario.name}</strong>,</p>
            <p style="color: #666; font-size: 16px;">Has solicitado restablecer tu contraseña. Tu código de seguridad es:</p>
            <div style="margin: 25px 0;">
                <h1 style="color: #000; font-size: 45px; letter-spacing: 8px; background: #FFD700; padding: 15px 20px; border-radius: 10px; display: inline-block; margin: 0;">{codigo}</h1>
            </div>
            <p style="color: #666; font-size: 14px;">Copia este código y pégalo en la aplicación.</p>
            <p style="color: #999; font-size: 12px; margin-top: 30px;">Si no solicitaste esto, ignora este mensaje.</p>
        </div>
        """
        mensaje.attach(MIMEText(cuerpo_html, "html"))

        server = smtplib.SMTP(SMTP_SERVER, SMTP_PORT)
        server.starttls()
        server.login(SENDER_EMAIL, SENDER_PASSWORD)
        server.sendmail(SENDER_EMAIL, email_limpio, mensaje.as_string())
        server.quit()

        return {"status": "success", "message": "Código enviado con éxito"}

    except Exception as e:
        db.rollback() # Cancelar guardado en BD si el correo falla
        print(f"❌ ERROR CRÍTICO enviando correo: {e}")
        raise HTTPException(status_code=500, detail="Error interno al enviar el correo")


# ENDPOINT PARA CAMBIAR LA CONTRASEÑA
class ResetPasswordRequest(BaseModel):
    email: str
    code: str
    new_password: str

@app.post("/api/auth/reset-password")
async def reset_password(req: ResetPasswordRequest, db: Session = Depends(get_db)):
    email_limpio = req.email.strip().lower()
    
    # Validar usuario y código
    usuario = db.query(UsuarioDB).filter(
        func.lower(UsuarioDB.email) == email_limpio,
        UsuarioDB.reset_code == req.code
    ).first()
    
    if not usuario:
        raise HTTPException(status_code=400, detail="Código incorrecto o correo inválido")
    
    try:
        # Encriptar nueva contraseña y limpiar el código
        hashed_password = pwd_context.hash(req.new_password)
        usuario.password = hashed_password
        usuario.reset_code = None 
        
        db.commit()
        print(f"Contraseña actualizada correctamente para {email_limpio}")
        return {"status": "success", "message": "Contraseña actualizada correctamente"}
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail="No se pudo actualizar la contraseña")

# ==========================================
# 4. ENDPOINTS DE AUTENTICACIÓN (LOGIN)
# ==========================================

@app.get("/")
async def raiz():
    return {"mensaje": "¡Backend de ServiceConnect Activo!"}

@app.post("/api/login")
async def iniciar_sesion(credenciales: CredencialesLogin, db: Session = Depends(get_db)):
    usuario = db.query(UsuarioDB).filter(UsuarioDB.email == credenciales.email).first()
    if not usuario or not verificar_password(credenciales.password, usuario.password):
         raise HTTPException(status_code=401, detail="Correo o contraseña incorrectos")
    
    token_jwt = crear_token_acceso(data={"sub": usuario.email, "id": usuario.id, "rol": usuario.role})
    return {
        "status": "success",
        "token": token_jwt,
        "usuario": {"id": usuario.id, "name": usuario.name, "role": usuario.role, "service": usuario.service}
    }

    # aqui estaba el mismo codigo de app.post api/login

@app.post("/api/register", status_code=201)
async def registrar_usuario(usuario: UsuarioRegistro, db: Session = Depends(get_db)):
    if db.query(UsuarioDB).filter(UsuarioDB.email == usuario.email).first():
        raise HTTPException(status_code=400, detail="El correo ya está registrado")
    nuevo = UsuarioDB(name=usuario.name, email=usuario.email, phone=usuario.phone, 
                      password=obtener_password_hash(usuario.password), role=usuario.role, service=usuario.service)
    db.add(nuevo); db.commit(); db.refresh(nuevo)
    return {"status": "success", "usuario": {"id": nuevo.id, "name": nuevo.name}}

@app.post("/api/register/provider", status_code=201)
async def register_provider(
    name: str = Form(...),
    email: str = Form(...),
    phone: str = Form(...),
    password: str = Form(...),
    role: str = Form(...),
    service: str = Form(...),
    address: str = Form(...),
    front_id: UploadFile = File(...),
    back_id: UploadFile = File(...),
    db: Session = Depends(get_db)
):
    # 1. Verificar si el usuario ya existe
    if db.query(UsuarioDB).filter(UsuarioDB.email == email).first():
        raise HTTPException(status_code=400, detail="El correo ya está registrado")

    # 2. Guardar las fotos del INE en la carpeta local "uploads"
    try:
        front_path = os.path.join(UPLOAD_DIR, f"front_{email}_{front_id.filename}")
        back_path = os.path.join(UPLOAD_DIR, f"back_{email}_{back_id.filename}")
        
        with open(front_path, "wb") as buffer:
            shutil.copyfileobj(front_id.file, buffer)
        with open(back_path, "wb") as buffer:
            shutil.copyfileobj(back_id.file, buffer)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al guardar imágenes: {str(e)}")

    # 3. Guardar en la base de datos
    nuevo_proveedor = UsuarioDB(
        name=name,
        email=email,
        phone=phone,
        password=obtener_password_hash(password),
        role=role,
        service=service,
        address=address,
        image_url="https://ui-avatars.com/api/?name=" + name.replace(" ", "+") # Foto por defecto
    )

    try:
        db.add(nuevo_proveedor)
        db.commit()
        db.refresh(nuevo_proveedor)
        return {"status": "success", "message": "Proveedor registrado exitosamente", "id": nuevo_proveedor.id}
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))

# ==========================================
# 5. LÓGICA DE RECOMENDACIONES Y CATEGORIZACIÓN IA
# ==========================================
@app.get("/api/providers/recommendations")
async def obtener_recomendaciones_ia(service: Optional[str] = None, db: Session = Depends(get_db)):
    proveedores_procesados = []
    
    query = db.query(UsuarioDB).filter(UsuarioDB.role.ilike('proveedor'))
    if service and service.lower() != "null":
        query = query.filter(UsuarioDB.service.ilike(f"%{service}%"))
    
    proveedores_db = query.all()

    mapeo_categorias = {
        "plomero": "Plomero",
        "electricista": "Electricista",
        "albañil": "Albañil",
        "mecánico": "Mecánico",
        "vulkanizadora": "Vulkanizadora"
    }

    for p in proveedores_db:
        try:
            score_ia = 0.0 
            categoria_ia = "Malo"
            
            # Obtener calificación de estrellas
            promedio_db = db.query(func.avg(ReviewDB.rating)).filter(ReviewDB.provider_id == p.id).scalar()
            calificacion_final = float(promedio_db) if promedio_db is not None else 0.0
            
            if modelo_ia is not None:
                model_features = modelo_ia.feature_names_in_
                input_data = pd.DataFrame(0, index=[0], columns=model_features)

                # 1. Categoría
                servicio_app = (p.service or "").lower()
                categoria_para_modelo = mapeo_categorias.get(servicio_app, "otros") 
                nombre_columna_ia = f"categoria_servicio_target_{categoria_para_modelo}"
                if nombre_columna_ia in input_data.columns:
                    input_data[nombre_columna_ia] = 1

                # 2. Inyectar variables con RUIDO (Datos sucios para pruebas)
                input_data["calificacion_estrellas"] = calificacion_final
                
                # En lugar de valores fijos, usamos rangos aleatorios según el perfil
                if calificacion_final >= 4.0:
                    # El "Bueno" que a veces falla
                    input_data["tiempo_llegada_minutos"] = random.randint(10, 30) 
                    input_data["porcentaje_recurrencia"] = random.randint(60, 95)
                    input_data["numero_quejas"] = random.choice([0, 0, 0, 1]) # Pocas veces 1 queja
                
                elif calificacion_final >= 2.5:
                    # El "Regular" que es una moneda al aire
                    input_data["tiempo_llegada_minutos"] = random.randint(25, 50)
                    input_data["porcentaje_recurrencia"] = random.randint(30, 65)
                    input_data["numero_quejas"] = random.randint(1, 3)
                
                else:
                    # El "Malo" que a veces tiene suerte
                    input_data["tiempo_llegada_minutos"] = random.randint(45, 90)
                    input_data["porcentaje_recurrencia"] = random.randint(5, 25)
                    input_data["numero_quejas"] = random.randint(3, 6)
                
                # Variamos la experiencia
                input_data["servicios_previos_tecnico"] = random.randint(5, 50)
                input_data["servicio_completado"] = 1

                # 3. Predicción
                clases = list(modelo_ia.classes_)
                idx_bueno = clases.index('bueno') if 'bueno' in clases else 0
                probabilidades = modelo_ia.predict_proba(input_data)[0]
                raw_score = probabilidades[idx_bueno] * 100 

                # 4. Ajuste final de Score
                score_ia = round(raw_score, 1)

                # --- GUARDRAIL CRÍTICO ---
                # Si las estrellas son muy bajas, forzamos que no sea "Bueno"
                if calificacion_final < 2.0:
                    score_ia = min(score_ia, 30.0)

                # Clasificación de etiquetas
                if score_ia >= 70:  
                    categoria_ia = "Bueno"
                elif score_ia >= 40:
                    categoria_ia = "Regular"
                else:                
                    categoria_ia = "Malo"

            proveedores_procesados.append({
                "id": p.id,
                "name": p.name,
                "service": p.service or "Técnico",
                "address": p.address or "Cerca de ti",
                "phone": p.phone,
                "rating": str(round(calificacion_final, 1)),
                "ai_score": score_ia,
                "categoria_ia": categoria_ia,
                "image_url": p.image_url
            })

        except Exception as e:
            print(f"Error en IA: {str(e)}")
            proveedores_procesados.append({
                "id": p.id, "name": p.name, "service": p.service, 
                "ai_score": 0.0, "categoria_ia": "Malo", "rating": "0.0"
            })

    # Ordenamiento por Score y Desempate por Estrellas
    proveedores_procesados.sort(key=lambda x: (x["ai_score"], float(x["rating"])), reverse=True)
    
    return {"status": "success", "proveedores": proveedores_procesados}