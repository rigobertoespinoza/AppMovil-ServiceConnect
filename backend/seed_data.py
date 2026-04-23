import sqlalchemy
from sqlalchemy import create_engine, Column, Integer, String
from sqlalchemy.orm import sessionmaker, declarative_base
from passlib.context import CryptContext
import random

# Configuración de la base de datos
DATABASE_URL = "postgresql://admin:secretpassword@db:5432/servicios_app"
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

# Modelos
class UsuarioDB(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String)
    email = Column(String, unique=True)
    password = Column(String)
    role = Column(String)
    service = Column(String)
    phone = Column(String)
    address = Column(String)
    image_url = Column(String)

class ReviewDB(Base):
    __tablename__ = "reviews"
    id = Column(Integer, primary_key=True, index=True)
    provider_id = Column(Integer)
    user_id = Column(Integer)
    rating = Column(Integer)

def seed():
    db = SessionLocal()
    
    print("🧹 Limpiando datos antiguos...")
    db.query(ReviewDB).delete()
    db.query(UsuarioDB).filter(UsuarioDB.role == 'proveedor').delete()
    db.commit()

    categorias = ["Mecánico", "Plomero", "Electricista", "Albañil", "Vulkanizadora", "Carpintero"]
    
    # Definimos 10 tipos de perfiles para que haya mucha variedad
    arquetipos = [
        {"tipo": "Elite", "ratings": [5, 5, 5, 5, 4]},       # Muy Bueno
        {"tipo": "Premium", "ratings": [5, 4, 5, 5]},      # Muy Bueno
        {"tipo": "Profesional", "ratings": [4, 4, 5, 4]},  # Bueno
        {"tipo": "Estándar", "ratings": [3, 4, 3, 5]},     # Regular+
        {"tipo": "Promedio", "ratings": [3, 3, 3, 4]},     # Regular
        {"tipo": "Básico", "ratings": [3, 2, 3, 3]},       # Regular-
        {"tipo": "Inestable", "ratings": [1, 5, 1, 5]},    # Raro (IA debe decidir)
        {"tipo": "Mediocre", "ratings": [2, 2, 1, 3]},     # Malo
        {"tipo": "Pésimo", "ratings": [1, 1, 2, 1]},       # Muy Malo
        {"tipo": "Novato", "ratings": []}                  # Sin datos
    ]

    nombres = ["Ricardo", "Roberto", "Felipe", "Daniela", "Cristian", "Rosa", "Hugo", "Jimena", "Adrian", "Beatriz"]
    apellidos = ["Gomez", "Soto", "Reyes", "Mendez", "Torres", "Ruiz", "Vargas", "Castro", "Rios", "Luna"]

    print(f"🚀 Generando 60 proveedores...")

    pass_hash = "$2b$12$VQ8f.W.fH3XQYQ9Q9Q9Q9Oe1V2V3V4V5V6V7V8V9V0V1V2V3V4V5"
    count = 0

    for cat in categorias:
        for ark in arquetipos:
            nombre_completo = f"{random.choice(nombres)} {random.choice(apellidos)} ({ark['tipo']})"
            email = f"test_{count}_{cat.lower()}@serviceconnect.com"
            
            nuevo_p = UsuarioDB(
                name=nombre_completo,
                email=email,
                password=pass_hash,
                role="proveedor",
                service=cat,
                phone=f"9988{random.randint(1000, 9999)}",
                address=f"Calle {random.randint(1, 100)} Col. Centro",
                image_url=f"https://ui-avatars.com/api/?name={nombre_completo.replace(' ', '+')}&background=random"
            )
            
            db.add(nuevo_p)
            db.commit()
            db.refresh(nuevo_p)

            # Insertar sus estrellas
            for star in ark['ratings']:
                db.add(ReviewDB(provider_id=nuevo_p.id, user_id=999, rating=star))
            
            count += 1

    db.commit()
    db.close()
    print(f"✅ ¡Listo! Se han inyectado {count} proveedores exitosamente.")

if __name__ == "__main__":
    seed()