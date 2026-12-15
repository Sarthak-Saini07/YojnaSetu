# Government Scheme Recommendation System

An uncertainty-aware, explainable government scheme recommendation platform for Indian citizens.

[![Backend Tests](https://img.shields.io/badge/Backend%20Pytest-40%20PASSED-success)](#running-automated-tests)
[![Frontend Build](https://img.shields.io/badge/Frontend%20Build-Vite%20PASSED-success)](#2-frontend-setup)
[![Evaluation Benchmark](https://img.shields.io/badge/Eligibility%20Accuracy-100%25%20%28Curated%20Dataset%29-blue)](#running-evaluation-suite)

---

## 📌 Project Overview

This project provides a transparent, deterministic recommendation system designed to match Indian citizens with eligible government welfare schemes (scholarships, agricultural subsidies, health insurance, housing, etc.).

### Key Architectural Principle: Decoupled AI & Uncertainty Modeling

The decision engine produces three distinct eligibility outcomes:
1. **`ELIGIBLE`**: All required scheme rules are satisfied by the user profile (`match_score = 1.00`).
2. **`INSUFFICIENT INFORMATION`**: Missing user profile attributes prevent a deterministic decision. The system explicitly reports missing fields and sets `match_score = null`.
3. **`NOT ELIGIBLE`**: One or more scheme rules are explicitly violated by the user profile.

> **Key Architectural Guarantee**: The architecture prevents LLM-generated information from directly determining eligibility; final eligibility decisions remain deterministic and explainable. Large Language Models (LLMs) are used strictly for natural-language profile parsing with mandatory citizen review.

---

## 🛠 Technology Stack

- **Backend**: Python 3.10+ / FastAPI / Pydantic v2 / PyMongo / Pytest / HTTPX
- **Frontend**: React 18 / Vite 5 / Tailwind CSS v4 / Lucide React / Axios
- **Database**: MongoDB Atlas (Cloud Database)
- **AI Integration**: Google Gemini API (`GeminiLLMProvider`) with fallback to offline regex adapter (`MockLLMProvider`)

---

## 📂 Project Structure

```
govt-scheme-rec/
├── .env.example                     # Environment variables template
├── README.md                        # Master project README
│
├── backend/                         # FastAPI Backend
│   ├── app/
│   │   ├── main.py                  # FastAPI entry point & CORS
│   │   ├── config.py                # Environment configuration
│   │   ├── database.py              # MongoDB Atlas connection manager
│   │   ├── models/                  # Pydantic models (User, Scheme, Profile)
│   │   ├── routers/                 # API Endpoints (auth, schemes, eligibility, ai)
│   │   └── ai/                      # LLM Provider abstraction & providers
│   ├── tests/                       # Pytest test suite (40 tests)
│   └── requirements.txt             # Python dependencies
│
├── frontend/                        # React Single Page Application
│   ├── src/
│   │   ├── components/              # UI Components & Modals
│   │   ├── context/                 # AuthContext
│   │   ├── pages/                   # Pages (Landing, Explorer, Recommendations, Admin)
│   │   └── api/                     # Axios instance & interceptors
│   ├── package.json                 # Node dependencies
│   └── vite.config.js               # Vite build configuration
│
├── scripts/                         # Database Seeding & Evaluation
│   ├── seed_schemes.py              # Scheme seeding script
│   └── evaluation/                  # Phase 10 ground-truth evaluation suite
│       ├── dataset.json             # 20 ground-truth test cases
│       ├── run_all_evaluations.py   # Benchmark execution script
│       └── results.json             # Output evaluation metrics
│
└── docs/                            # Comprehensive System Documentation
    ├── README.md                    # Documentation index
    ├── RESEARCH_REPORT.md           # Academic research paper / report
    ├── ARCHITECTURE_DIAGRAM.md      # Mermaid architecture & sequence diagrams
    ├── EVALUATION.md                # Phase 10 empirical evaluation report
    ├── VIVA_NOTES.md                # Viva voce / oral defense Q&A guide
    └── FINAL_PROJECT_STATUS.md      # Final project status & submission report
```

---

## 🚀 Setup & Execution Guide

### 1. Environment Configuration

```bash
# Copy template configuration
cp .env.example .env

# Edit .env and supply your MONGODB_URI and optional GEMINI_API_KEY
```

### 2. Backend Setup & Run

```bash
# Create Python virtual environment
python3 -m venv backend/venv

# Activate environment
source backend/venv/bin/activate

# Install dependencies
pip install -r backend/requirements.txt

# Seed scheme data into MongoDB
PYTHONPATH=.:backend backend/venv/bin/python scripts/seed_schemes.py

# Run FastAPI development server
PYTHONPATH=.:backend backend/venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```
- Interactive Swagger API Docs: [http://localhost:8000/docs](http://localhost:8000/docs)

### 3. Frontend Setup & Run

```bash
cd frontend

# Install Node modules
npm install

# Start Vite development server
npm run dev
```
- Web Application: [http://localhost:5173](http://localhost:5173)

---

## 🧪 Running Automated Tests & Evaluation

### Backend Pytest Suite (40 Tests)

```bash
ENVIRONMENT=testing PYTHONPATH=.:backend backend/venv/bin/pytest backend/tests
```

### Complete System Evaluation Suite

```bash
ENVIRONMENT=testing PYTHONPATH=.:backend backend/venv/bin/python scripts/evaluation/run_all_evaluations.py
```

### Frontend Production Build Verification

```bash
cd frontend && npm run build
```

---

## 📊 Evaluation Summary (Phase 10 Benchmark)

- **Eligibility Engine Accuracy**: `100.00%` (20/20 test cases on curated dataset)
- **Macro Precision / Recall / F1**: `1.0000` / `1.0000` / `1.0000`
- **Recommendation Tier Order Preservation**: `100.00%`
- **Archived Scheme Exclusion Rate**: `100.00%`
- **AI Missing Field Detection Rate**: `100.00%`
- *Disclaimers*: 100% accuracy applies strictly to the 20-case curated benchmark dataset. AI extraction metrics report offline mock provider baseline performance.

---

## 📚 Technical Documentation & Defense Guide

For detailed research papers, visual architecture diagrams, evaluation metrics, and oral defense Q&A:
- 📄 [Research Report](file:///home/saru/Documents/govt%20scheme%20rec/docs/RESEARCH_REPORT.md)
- 📐 [Architecture Diagrams](file:///home/saru/Documents/govt%20scheme%20rec/docs/ARCHITECTURE_DIAGRAM.md)
- 📊 [Evaluation Report](file:///home/saru/Documents/govt%20scheme%20rec/docs/EVALUATION.md)
- 🎓 [Viva Voce Q&A Notes](file:///home/saru/Documents/govt%20scheme%20rec/docs/VIVA_NOTES.md)
- 📋 [Final Project Status Report](file:///home/saru/Documents/govt%20scheme%20rec/docs/FINAL_PROJECT_STATUS.md)

---

## ☁️ DevOps & Cloud Architecture

YojnaSetu includes a modular, AWS-ready Infrastructure-as-Code, Configuration Management, Compliance, and Monitoring pipeline under [`devops/`](devops/README.md).

### Dual-Node Architecture (`ap-south-1`, Ubuntu 24.04 LTS, `t3.micro`)

1. **Application Server (`YojnaSetu-App-Server`)**
   - **Database**: MongoDB 7.0 / MongoDB Atlas cluster (`government_scheme_db`)
   - **Backend Runtime**: Python FastAPI + Uvicorn managed by **PM2** (`yojnasetu-backend` on port `8000`) exposing `GET /health`
   - **Web / Reverse Proxy**: **Nginx** on port `80` serving the built React/Vite SPA (`frontend/dist`) and proxying `/api/` and `/health` to FastAPI
   - **Memory Guard & Compliance**: 1 GB swapfile (`/swapfile`) for reliable `t3.micro` builds and declarative node hardening via **Puppet**

2. **Operations & Monitoring Server (`YojnaSetu-Ops-Server`)**
   - **Monitoring Engine**: **Nagios Core (`nagios4`)** served via **Apache2** (`/nagios4`)
   - **Service Probes**: Continuously monitors `YojnaSetu-App-Server` across ICMP `PING`, `HTTP Port 80`, and `GET /health` API uptime checks

### Tooling Breakdown

| Tool | Directory / File | Responsibility |
| :--- | :--- | :--- |
| **Terraform** | `devops/terraform/` (`main.tf`, `variables.tf`, `outputs.tf`) | Provisions the AWS Security Group (`22`, `80`, `443`, `5666`) and both `t3.micro` EC2 instances |
| **Ansible** | `devops/ansible/` (`playbook.yml`, `inventory.example.ini`) | Automates swap setup, dependency installation, PM2 backend startup, React build, Nginx proxy config, and Nagios deployment |
| **Puppet** | `devops/puppet/site.pp` | Enforces declarative node compliance: `nginx` installed & running, `ufw` installed, and `/etc/motd` security banner |
| **Nagios Core** | `devops/nagios/yojnasetu.cfg` | Defines `YojnaSetu-App-Server` host and `PING`, `HTTP Port 80`, and `Health API Check (/health)` services |

### Pipeline Reproduction Guide

1. **Provision EC2 Infrastructure (Terraform)**

```bash
cd devops/terraform
terraform init
terraform apply -var="key_name=YOUR_AWS_KEYPAIR_NAME"
terraform output
```

2. **Prepare Sanitized Inventory & Nagios Target IP**

```bash
cd ../ansible
cp inventory.example.ini inventory.ini
# Replace <APP_SERVER_IP>, <OPS_SERVER_IP>, and SSH key path in inventory.ini
# Replace <APP_SERVER_PUBLIC_IP> in ../nagios/yojnasetu.cfg
chmod 400 ~/.ssh/your-key.pem
```

3. **Provision Nodes & Deploy Application (Ansible)**

```bash
ansible-playbook -i inventory.ini playbook.yml
```

4. **Run / Verify Puppet Compliance Standalone (on App Server)**

```bash
sudo puppet apply /home/ubuntu/site.pp
```

5. **Configure Nagios Web UI & Tear Down When Finished**

```bash
# On Ops Server (YojnaSetu-Ops-Server):
sudo htdigest -c /etc/nagios4/htdigest.users Nagios4 nagiosadmin
sudo systemctl restart nagios4 apache2

# From local machine once demo/testing is complete:
cd devops/terraform
terraform destroy -var="key_name=YOUR_AWS_KEYPAIR_NAME"
```

### CI/CD Pipeline (GitHub Actions)

Automated testing, IaC validation, and zero-edit AWS EC2 deployment run via `.github/workflows/`:

1. **Continuous Integration (`.github/workflows/ci.yml`)** — Triggers on PRs and pushes to `main`:
   - **Backend**: Python `3.11.9` + MongoDB `7.0` service container -> `pytest backend/tests -v`
   - **Frontend**: Node.js `20` -> `npm ci && npm run build` (verifies `frontend/dist/index.html`)
   - **DevOps / IaC Validation**: `terraform fmt -check` & `terraform validate -backend=false`, `ansible-playbook --syntax-check` & `ansible-lint`, `puppet parser validate`, and Nagios config validation
2. **Continuous Deployment (`.github/workflows/deploy.yml`)** — Triggers on `main` after `CI` passes (or manually via `workflow_dispatch`):
   - Authenticates with AWS using GitHub Secrets and dynamically queries running EC2 public IPs via tags (`Project=YojnaSetu`, `Role=app` / `Role=ops`) so EC2 stop/start IP changes require zero manual edits.
   - Generates an ephemeral Ansible inventory, runs `devops/ansible/playbook.yml` (code pull, frontend build, PM2 backend restart, Nginx proxy, Puppet manifest, and Nagios target IP injection), and verifies `GET http://<APP_IP>/health` returns HTTP `200`.

**Required GitHub Repository Secrets:**
- **AWS & SSH**: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `EC2_USER`, `EC2_SSH_KEY`
- **Backend Runtime (`backend/.env`)**: `MONGODB_URI` (or `MONGO_URI`), `JWT_SECRET`, `GEMINI_API_KEY` *(optional overrides: `DATABASE_NAME`, `ENVIRONMENT`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `LLM_PROVIDER`)*
