# Start from modern Ubuntu 24.04
FROM ubuntu:24.04

# Prevent interactive setup blocks
ENV DEBIAN_FRONTEND=noninteractive

# Grab core system tools + the essential 'libnsl2' network wrapper and curl/ca-certificates for the online downloader
RUN apt-get update && apt-get install -y \
    libglib2.0-0 \
    libfontconfig1 \
    libxft2 \
    libxrender1 \
    libxtst6 \
    libxi6 \
    libsm6 \
    libice6 \
    libnsl2 \
    build-essential \
    wget \
    tar \
    curl \
    ca-certificates \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /install

# Copy the stub installer from your Downloads context
COPY qinst-lite-linux-25.1std-1129.run /install/qinst-lite-linux-25.1std-1129.run

# Run the installer using the brand-new v25.1 command-line arguments
RUN chmod +x /install/qinst-lite-linux-25.1std-1129.run && \
    mkdir -p /install/cache /opt/intelFPGA_lite && \
    ./qinst-lite-linux-25.1std-1129.run -- \
    --cli \
    --accept-eula \
    --download-dir /install/cache \
    --install-dir /opt/intelFPGA_lite \
    --components quartus,cyclone \
    --delete-downloads \
    && rm -rf /install

# Append the modern v25.1 binary library workspace straight to your tool path
ENV PATH="/opt/intelFPGA_lite/quartus/bin:${PATH}"

WORKDIR /workspace
CMD ["/bin/bash"]
