FROM ubuntu:latest

ENV DEBIAN_FRONTEND=noninteractive

# 1) apt update
RUN apt-get update

# 2) Установка нужных пакетов
RUN apt-get install -y \
    sudo \
    xfce4 \
    xfce4-goodies \
    ufw \
    tigervnc-standalone-server \
    tigervnc-common \
    dbus-x11 \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# 3) Пароль для VNC = 123123
# vncpasswd -f читает пароль из stdin и пишет хеш в stdout
RUN mkdir -p /root/.vnc && \
    echo "123123" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd

# 4) xstartup, который запускает startxfce4
# Аналогично тому, как если бы мы сделали "which startxfce4"
RUN echo '#!/bin/sh\nexec startxfce4' > /root/.vnc/xstartup && \
    chmod +x /root/.vnc/xstartup

# 5) Разрешаем порт 5901 через ufw (в контейнере почти бесполезно, но по инструкции)
RUN ufw allow 5901/tcp || true

# Порт VNC наружу
EXPOSE 5901

# Стартуем VNC-сервер с нашим xstartup и в foreground, чтобы контейнер не падал
CMD ["bash", "-lc", "vncserver :1 -xstartup /root/.vnc/xstartup -geometry 1280x800 -depth 24 -fg"]
