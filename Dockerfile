FROM python:3.12-slim

# Copy uv executable from Astral's uv image for faster builds
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# Set working directory
WORKDIR /app

# Install dependencies using uv (cache-aware)
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --frozen --no-install-project

# Copy project files
ADD . /app

# Sync project again (cache-aware)
# RUN --mount=type=cache,target=/root/.cache/uv \
#    uv sync --frozen

# Run Uvicorn
CMD ["uv", "run", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
