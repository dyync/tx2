FROM nvidia/cuda:11.8.0-runtime-ubuntu20.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH=/workspace/TRELLIS:$PYTHONPATH

# Set working directory
WORKDIR /workspace

# Install system dependencies
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3-pip \
    python3.10-venv \
    git \
    wget \
    build-essential \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgl1-mesa-glx \
    libosmesa6 \
    libegl1 \
    libgles2 \
    libopengl0 \
    freeglut3-dev \
    libxi-dev \
    libxmu-dev \
    libglu1-mesa-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Create Python virtual environment
RUN python3.10 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Upgrade pip
RUN pip install --upgrade pip

# Clone TRELLIS repository
RUN git clone --recurse-submodules https://github.com/microsoft/TRELLIS.git /workspace/TRELLIS

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install -r requirements.txt

# Install TRELLIS specific dependencies
RUN pip install \
    xformers \
    flash-attn \
    spconv-cu118 \
    nvdiffrast \
    kaolin==0.15.1 -f https://nvidia-kaolin.s3.us-east-2.amazonaws.com/torch-2.0.0_cu118.html

# Copy application files
COPY app.py .
COPY trellis_setup.py .
COPY startup.sh .

# Create necessary directories
RUN mkdir -p /workspace/logs /workspace/videos /workspace/outputs /workspace/assets

# Expose port
EXPOSE 1370

# Set the startup script as executable
RUN chmod +x /workspace/startup.sh

# Start the application
CMD ["/workspace/startup.sh"]