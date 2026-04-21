# PanganWatch ID

**PanganWatch ID** is an advanced machine learning-driven web application designed to monitor, forecast, and detect anomalies in Indonesia's food commodity prices. The platform serves as a single-screen command center to analyze multi-city agricultural datasets, providing quantitative predictions and actionable policy recommendations.

## Tech Stack

The architecture is divided into the following primary layers:

- **Frontend Application**
  - **Framework:** Next.js 14 (App Router) with TypeScript
  - **State Management:** Zustand
  - **UI/Styling:** Tailwind CSS, shadcn/ui
  - **Visualizations:** Recharts, D3 (Heatmap), Azure Maps SDK

- **Backend & Data Engineering**
  - **API Layer:** Azure Functions (Python 3.11)
  - **Data Processing Workflow:** Azure Data Factory, Python scripts (pandas, scikit-learn)
  - **Machine Learning Models:** Ensemble composed of Prophet & LSTM

- **Cloud Infrastructure (Azure)**
  - **Model Training/Inference:** Azure Machine Learning (AML)
  - **Anomaly Detection:** Azure Cognitive Services (Anomaly Detector)
  - **Storage:** Azure Blob Storage (Processed ML outputs in Parquet format)
  - **Security:** Azure Key Vault for secure secrets provisioning
  - **IaC:** Bicep templates and Shell automation scripts

## Key Features

- **Real-Time Data Aggregation:** Automated pipelines ingesting national food price data daily.
- **Time-Series Forecasting:** 30-day predictive horizon models with 80% and 95% Confidence Intervals mapped to commodity metrics.
- **Automated Anomaly Detection:** Real-time flagging of irregular pricing variations using Azure Anomaly Detector mapped to dynamic geographical scopes.
- **Interactive Geospatial Analysis:** Full Azure Maps integration visualizing price disparities across national and local city granularities.
- **Algorithmic Policy Triggers:** Quantitative dashboards suggesting immediate actions (e.g., *Market Operations*, *Import Acceleration*) when threshold deviations (e.g. 15% above 30-day MA) are detected.

## Prerequisites

Before setting up the repository, ensure the following dependencies are installed natively on your environment:

- **Git** (with [Git LFS](https://git-lfs.com/) enabled, to manage `.parquet` and ML artifacts)
- **Node.js** (v18.17.0 or later)
- **Python** (v3.11)
- **Azure CLI** (for utilizing `deploy.sh` infrastructure provisioning)

## Setup & Running Locally

1. **Clone the Repository & LFS Setup**
   Ensure Git LFS handles the required data assets automatically:
   ```bash
   git clone https://github.com/yys-4/pangan-watch.git
   cd pangan-watch
   git lfs install
   git lfs pull
   ```

2. **Environment Configuration**
   Copy the provided `.env.example` file to create local configurations. Make sure to update the credentials dynamically.
   ```bash
   cp .env.example .env
   ```
   Do not commit your `.env` to version control.

3. **Backend Setup (Azure Functions / Python)**
   Install the Python dependencies for local API execution.
   ```bash
   # Initialize virtual environment
   python -m venv .venv
   source .venv/bin/activate  # macOS/Linux
   # .venv\Scripts\activate   # Windows

   # Install function requirements
   pip install -r functions/requirements.txt
   ```

4. **Frontend Setup (Next.js)** *(Assuming frontend code rests in `/frontend` or root based on standard architecture projection)*
   ```bash
   # Install dependencies
   npm install

   # Spin up the local development server
   npm run dev
   ```

## Architecture & Directory Structure

The project directory consists of distinct micro-services and deployment structures aimed at scalable cloud operations:
- `/data`: Unprocessed (`raw`), intermediate (`interim`), and `processed` datasets (ignored from Git; datasets kept in remote blobs unless LFS registered).
- `/functions`: Serverless Python APIs servicing the Next.js frontend with anomaly and forecast data.
- `/infra`: Azure deployment modules (Bicep/Bash) for provisioning Cloud topologies.
- `/notebooks`: EDA, iterative ML model prototyping, and validation files.
- `/scripts`: Ad-hoc Python utilities for data ETL.
- `/specs`: Extensive architecture logic, routing, and wireframe specification references.
