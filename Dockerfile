FROM ubuntu:22.04

RUN apt-get update -q && apt-get install -y \
    curl build-essential pkg-config \
    libwebkit2gtk-4.1-dev libssl-dev \
    libgtk-3-dev libayatana-appindicator3-dev \
    librsvg2-dev xdg-utils

# Rust
RUN curl https://sh.rustup.rs -sSf | sh -s -- -y
ENV PATH="/root/.cargo/bin:$PATH"

# Node + pnpm
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g pnpm

RUN mkdir -p /opt/linuxdeploy && cd /opt/linuxdeploy \
    && curl -fsSL -o linuxdeploy.AppImage \
       https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage \
    && chmod +x linuxdeploy.AppImage \
    && ./linuxdeploy.AppImage --appimage-extract \
    && mv squashfs-root linuxdeploy \
    && curl -fsSL -o plugin-appimage.AppImage \
       https://github.com/linuxdeploy/linuxdeploy-plugin-appimage/releases/download/continuous/linuxdeploy-plugin-appimage-x86_64.AppImage \
    && chmod +x plugin-appimage.AppImage \
    && ./plugin-appimage.AppImage --appimage-extract \
    && mv squashfs-root plugin-appimage \
    && curl -fsSL -o /opt/linuxdeploy/linuxdeploy-plugin-gtk.sh \
       https://raw.githubusercontent.com/tauri-apps/linuxdeploy-plugin-gtk/master/linuxdeploy-plugin-gtk.sh \
    && chmod +x /opt/linuxdeploy/linuxdeploy-plugin-gtk.sh

ENV PATH="/opt/linuxdeploy/linuxdeploy/usr/bin:/opt/linuxdeploy/plugin-appimage/usr/bin:/opt/linuxdeploy:$PATH"
ENV APPIMAGE_EXTRACT_AND_RUN=1

WORKDIR /app

# Cache node_modules — layer này chỉ rebuild khi pnpm-lock.yaml thay đổi
COPY pnpm-lock.yaml .
COPY package.json .
RUN CI=true pnpm install --frozen-lockfile
