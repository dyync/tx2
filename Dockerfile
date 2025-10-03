# Use NVIDIA CUDA base image
FROM nvidia/cuda:11.8-devel-ubuntu20.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PATH=/opt/conda/bin:$PATH
ENV CUDA_HOME=/usr/local/cuda

# Set working directory
WORKDIR /workspace

# Install system dependencies
RUN apt-get update && apt-get install -y \
    wget \
    git \
    build-essential \
    ca-certificates \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgl1-mesa-glx \
    libosmesa6 \
    libegl1 \
    libgles2 \
    libopengl0 \
    libopenexr-dev \
    freeglut3-dev \
    libxi-dev \
    libxmu-dev \
    libglu1-mesa-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Install Miniconda
RUN wget https://repo.anaconda.com/miniconda/Miniconda3-py310_23.5.2-0-Linux-x86_64.sh -O miniconda.sh && \
    bash miniconda.sh -b -p /opt/conda && \
    rm miniconda.sh && \
    ln -s /opt/conda/etc/profile.d/conda.sh /etc/profile.d/conda.sh

# Clone TRELLIS repository
RUN git clone --recurse-submodules https://github.com/microsoft/TRELLIS.git /workspace/TRELLIS

# Copy setup files
COPY requirements.txt /workspace/
COPY startup.sh /workspace/

# Create and activate conda environment
RUN conda create -n trellis python=3.10 -y
RUN echo "source activate trellis" > ~/.bashrc

# Install Python dependencies in conda environment
RUN /bin/bash -c "source activate trellis && \
    pip install --upgrade pip && \
    pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118 && \
    pip install -r /workspace/requirements.txt"

# Install TRELLIS specific dependencies
RUN /bin/bash -c "source activate trellis && \
    cd /workspace/TRELLIS && \
    pip install xformers && \
    pip install flash-attn --no-build-isolation && \
    pip install spconv-cu118 && \
    pip install nvdiffrast"

# Copy application files
COPY app.py /workspace/
COPY trellis_app.py /workspace/

# Create necessary directories
RUN mkdir -p /workspace/logs /workspace/videos /workspace/outputs /workspace/assets

# Expose port
EXPOSE 1370

# Set the startup script as executable
RUN chmod +x /workspace/startup.sh

# Start the application
CMD ["/workspace/startup.sh"]