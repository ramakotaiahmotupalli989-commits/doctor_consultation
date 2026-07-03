# MediBook Backend

Doctor Booking & Teleconsultation API built with **FastAPI** + **SQLAlchemy** + **MySQL**.

## Quick Start

```bash
# 1. Create virtual environment
python -m venv venv
venv\Scripts\activate  # Windows

# 2. Install dependencies
pip install -r requirements.txt

# 3. Configure environment
cp .env.example .env
# Edit .env with your database credentials

# 4. Create MySQL database
# CREATE DATABASE medibook;

# 5. Run the server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## API Documentation

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc
- Health Check: http://localhost:8000/health

## Project Structure

```
app/
├── core/          # Config, database, security
├── models/        # SQLAlchemy ORM models
├── schemas/       # Pydantic request/response schemas
├── api/v1/        # Route handlers
├── services/      # Business logic
└── integrations/  # Third-party service adapters
```

## API Endpoints

| Module | Endpoints |
|--------|-----------|
| Auth | Register, Login, Refresh, Me |
| Doctors | Search, Profile, Availability |
| Patients | Profile CRUD |
| Appointments | Book, Accept, Reject, Reschedule, Cancel, Complete |
| Reviews | Create, List by doctor |
| Admin | Dashboard, Users, Verification |
