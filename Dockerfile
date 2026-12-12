FROM python:3.13-slim@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7
# Patch base packages from Debian security. These CVEs are fixed in Debian but not
# yet in the official Python image (checked 10 Dec 2026, also on the 28 Nov digest):
#   zlib1g CVE-2026-85091; libc6/libc-bin CVE-2026-136270;
#   libssl3t64/openssl/openssl-provider-legacy CVE-2026-107494, CVE-2026-124709;
#   libzstd1 CVE-2026-124851. Remove each once the base image has the fix.
RUN apt-get update \
    && apt-get install -y --no-install-recommends --only-upgrade \
        zlib1g libc6 libc-bin libssl3t64 openssl openssl-provider-legacy libzstd1 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --require-hashes -r requirements.txt
COPY app/ ./app/
RUN useradd --uid 10001 --no-create-home appuser  
USER 10001                                         
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
