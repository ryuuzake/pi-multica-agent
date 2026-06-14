# ---- Stage 1: MultiCA Binary Downloader ----
FROM alpine:latest AS multica-downloader

# Install curl and tar for downloading
RUN apk add --no-cache curl tar

# Copy the download script
COPY download-multica.sh /download-multica.sh
RUN chmod +x /download-multica.sh

# Download and extract MultiCA binary
RUN /download-multica.sh

# ---- Stage 2: Final Runtime ----
FROM node:22-bookworm-slim

# Install runtime dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    jq \
    ripgrep \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Copy MultiCA binary from downloader stage
COPY --from=multica-downloader /usr/local/bin/multica /usr/local/bin/multica

# Install Pi Coding Agent globally
RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# Create non-root user
RUN useradd -m -u 1001 multicauser && \
    mkdir -p /home/multicauser/.multica && \
    mkdir -p /home/multicauser/.pi && \
    chown -R multicauser:multicauser /home/multicauser

# Switch to non-root user
USER multicauser

# Set working directory
WORKDIR /home/multicauser/

# Copy entrypoint script
COPY --chown=multicauser:multicauser entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose port if needed (adjust based on MultiCA docs)
# EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
