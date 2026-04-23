import sqlalchemy
from sqlalchemy import create_engine, Column, Integer, String
from sqlalchemy.orm import sessionmaker, declarative_base
import random

# Configuración
DATABASE_URL = "postgresql://admin:secretpassword@db:5432/servicios_app"
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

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
    try:
        print("🧹 Limpiando datos antiguos...")
        db.query(ReviewDB).delete()
        db.query(UsuarioDB).delete() # Limpiamos todo para evitar conflictos
        db.commit()

        # 1. CREAMOS UN USUARIO CLIENTE REAL
        # Este usuario será el que "escribe" todas las reseñas
        cliente_test = UsuarioDB(
            name="Usuario de Prueba",
            email="cliente@test.com",
            password="hash_falso",
            role="client",
            service=None
        )
        db.add(cliente_test)
        db.commit()
        db.refresh(cliente_test)
        
        ID_CLIENTE = cliente_test.id # Obtenemos el ID real que le asignó la DB
        print(f"👤 Usuario cliente creado con ID: {ID_CLIENTE}")

        categorias = ["Mecánico", "Plomero", "Electricista", "Albañil", "Vulkanizadora", "Carpintero"]
        arquetipos = [
            {"tipo": "Elite", "ratings": [5, 5, 5, 5, 4]},
            {"tipo": "Premium", "ratings": [5, 4, 5, 5]},
            {"tipo": "Profesional", "ratings": [4, 4, 5, 4]},
            {"tipo": "Estándar", "ratings": [3, 4, 3, 5]},
            {"tipo": "Promedio", "ratings": [3, 3, 3, 4]},
            {"tipo": "Básico", "ratings": [3, 2, 3, 3]},
            {"tipo": "Inestable", "ratings": [1, 5, 1, 5]},
            {"tipo": "Mediocre", "ratings": [2, 2, 1, 3]},
            {"tipo": "Pésimo", "ratings": [1, 1, 2, 1]},
            {"tipo": "Novato", "ratings": []}
        ]

        nombres = ["Ricardo", "Roberto", "Felipe", "Daniela", "Cristian", "Rosa", "Hugo", "Jimena", "Adrian", "Beatriz"]
        apellidos = ["Gomez", "Soto", "Reyes", "Mendez", "Torres", "Ruiz", "Vargas", "Castro", "Rios", "Luna"]

        print(f"🚀 Generando 60 proveedores...")
        pass_hash = "$2b$12$VQ8f.W.fH3XQYQ9Q9Q9Q9Oe1V2V3V4V5V6V7V8V9V0V1V2V3V4V5"
        
        count = 0
        for cat in categorias:
            for ark in arquetipos:
                nombre_completo = f"{random.choice(nombres)} {random.choice(apellidos)} ({ark['tipo']})"
                nuevo_p = UsuarioDB(
                    name=nombre_completo,
                    email=f"test_{count}@service.com", # Email único simplificado
                    password=pass_hash,
                    role="proveedor",
                    service=cat,
                    phone=f"9988{random.randint(1000,9999)}",
                    address=f"Calle {random.randint(1,100)}",
                    image_url=f"https://ui-avatars.com/api/?name={nombre_completo.replace(' ', '+')}"
                )
                db.add(nuevo_p)
                db.commit()
                db.refresh(nuevo_p)

                for star in ark['ratings']:
                    # USAMOS EL ID REAL DEL CLIENTE
                    db.add(ReviewDB(provider_id=nuevo_p.id, user_id=ID_CLIENTE, rating=star))
                
                count += 1
        
        db.commit()
        print(f"✅ ¡Éxito! {count} proveedores creados.")

    except Exception as e:
        db.rollback()
        print(f"❌ Error: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    seed()