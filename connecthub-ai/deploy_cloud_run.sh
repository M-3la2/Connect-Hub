#!/usr/bin/env bash
# Deploy ConnectHub AI (FastAPI + Gemini 2.5 Flash) to Google Cloud Run
# Prerequisite: Install Google Cloud CLI (`brew install --cask google-cloud-sdk`) and run `gcloud auth login`.
set -euo pipefail

PROJECT_ID="${1:-connecthub-hub-2026}"
REGION="${2:-us-central1}"
SERVICE_NAME="connecthub-ai"

if [ -z "${GEMINI_API_KEY:-}" ]; then
  echo "Error: export GEMINI_API_KEY=your_key_here before running this script."
  exit 1
fi

gcloud config set project "$PROJECT_ID"
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

gcloud run deploy "$SERVICE_NAME" \
  --source . \
  --region "$REGION" \
  --allow-unauthenticated \
  --set-env-vars "GEMINI_API_KEY=${GEMINI_API_KEY},CORS_ORIGINS=https://connecthub-hub-2026.web.app"

SERVICE_URL=$(gcloud run services describe "$SERVICE_NAME" --region "$REGION" --format 'value(status.url)')
echo ""
echo "connecthub-ai is LIVE at: $SERVICE_URL"
echo "Now rebuild & deploy Flutter Web pointing to it:"
echo "  cd .. && flutter build web --release --web-resources-cdn --no-tree-shake-icons --dart-define=AI_API_URL=$SERVICE_URL && firebase deploy --only hosting"
