# Start from modern Ubuntu 24.04
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive

# Enable 32-bit architecture for legacy Quartus compilation support
RUN dpkg --add-architecture i386

# Grab core system tools + vital 32-bit compatibility blocks
RUN apt-get update && apt-get install -y \
    libglib2.0-0 libfontconfig1 libxft2 libxrender1 libxtst6 libxi6 libsm6 libice6 libnsl2 \
    build-essential wget tar libc6:i386 libncurses6:i386 libstdc++6:i386 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /install

# Copy the setup installer and hardware files from your context directory root
COPY QuartusLiteSetup-18.1.0.625-linux.run /install/
COPY cyclone-18.1.0.625.qdz /install/

# Run silent unattended installation
# FIXED: Appended the mandatory '--accept_eula 1' flag
RUN chmod +x /install/QuartusLiteSetup-18.1.0.625-linux.run && \
    mkdir -p /opt/intelFPGA_lite && \
    ./QuartusLiteSetup-18.1.0.625-linux.run --mode unattended \
    --accept_eula 1 \
    --unattendedmodeui none \
    --installdir /opt/intelFPGA_lite \
    --disable-components modelsim_ase,modelsim_ae,quartus_help \
    && rm -rf /install

ENV PATH="/opt/intelFPGA_lite/quartus/bin:${PATH}"
WORKDIR /workspace
CMD ["/bin/bash"]
