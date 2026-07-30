# Antigravity Cloud Landing Page — Deploying to Google Cloud Run

This landing page is dockerized, modern, and ready to be hosted on Google Cloud Run. Below are the steps and commands to build, push, and deploy.

## Prerequisites

1. Install the [Google Cloud SDK](https://cloud.google.com/sdk/docs/install).
2. Initialize and authenticate the SDK:
   ```bash
   gcloud init
   gcloud auth login
   ```
3. Set your active Google Cloud project ID:
   ```bash
   gcloud config set project YOUR_PROJECT_ID
   ```
4. Enable the necessary APIs (Cloud Build and Cloud Run):
   ```bash
   gcloud services enable run.googleapis.com cloudbuild.googleapis.com
   ```

---

## Deployment Option 1: Built-in Cloud Build (Recommended & Easiest)

Cloud Build compiles your Docker image directly in the cloud, removing the need for a local Docker installation.

```bash
# 1. Build and deploy using a single command
gcloud run deploy antigravity-landing-page \
    --source . \
    --platform managed \
    --region us-central1 \
    --allow-unauthenticated
```

*Note: The `--source .` flag automatically detects the `Dockerfile` in the directory, builds the container image using Google Cloud Build, pushes it to Artifact Registry, and deploys it to Cloud Run.*

---

## Deployment Option 2: Build Locally and Push (Manual)

If you prefer to build the container locally using Docker first, follow these steps:

### 1. Authenticate Docker with Google Artifact Registry

Create a repository in Artifact Registry:
```bash
gcloud artifacts repositories create antigravity-repo \
    --repository-format=docker \
    --location=us-central1 \
    --description="Docker repository for Antigravity Cloud"
```

Configure Docker to use your gcloud credentials:
```bash
gcloud auth configure-docker us-central1-docker.pkg.dev
```

### 2. Build and Tag the Image

```bash
docker build -t us-central1-docker.pkg.dev/YOUR_PROJECT_ID/antigravity-repo/landing-page:latest .
```

### 3. Push the Image to Artifact Registry

```bash
docker push us-central1-docker.pkg.dev/YOUR_PROJECT_ID/antigravity-repo/landing-page:latest
```

### 4. Deploy to Cloud Run

```bash
gcloud run deploy antigravity-landing-page \
    --image us-central1-docker.pkg.dev/YOUR_PROJECT_ID/antigravity-repo/landing-page:latest \
    --platform managed \
    --region us-central1 \
    --allow-unauthenticated
```
