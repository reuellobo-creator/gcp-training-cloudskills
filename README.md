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

---

## Deploying using a Custom Service Account

To deploy using a custom service account with minimal or specific permissions, follow these steps:

### 1. Create the Service Account

```bash
gcloud iam service-accounts create cloud-run-builder \
    --description="Service account for Cloud Run deployments" \
    --display-name="Cloud Run Builder"
```

### 2. Grant Required IAM Roles

Replace `YOUR_PROJECT_ID` with your Google Cloud Project ID in the commands below:

```bash
# Grant Owner role (or separate individual roles if preferred)
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
    --member="serviceAccount:cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --role="roles/owner"

# Grant Cloud Build Developer permissions to your custom SA
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
    --member="serviceAccount:cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --role="roles/cloudbuild.builds.builder"

# Grant Service Account User on itself (required for Cloud Build execution)
gcloud iam service-accounts add-iam-policy-binding \
    cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com \
    --member="serviceAccount:cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --role="roles/iam.serviceAccountUser"

# Storage Admin (to stage source code in standard Google Cloud storage buckets during build)
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
    --member="serviceAccount:cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --role="roles/storage.admin"

# Artifact Registry Writer (to push the built container image)
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
    --member="serviceAccount:cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --role="roles/artifactregistry.writer"
```

### 3. Deploy with the Service Account

To run deployments under this custom service account, append the `--service-account` flag to your `gcloud run deploy` command:

```bash
gcloud run deploy antigravity-landing-page \
    --source . \
    --service-account="cloud-run-builder@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --platform managed \
    --region us-central1 \
    --allow-unauthenticated
```

