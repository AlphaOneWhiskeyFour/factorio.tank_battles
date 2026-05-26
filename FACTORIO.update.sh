#!/bin/sh
systemctl stop FACTORIO.systemd.service && \
wget -O ~/factorio_headless.tar.gz https://www.factorio.com/get-download/latest/headless/linux64 && \
tar -xJf ~/factorio_headless.tar.gz -C /opt/ && \
rm ~/factorio_headless.tar.gz && \
systemctl start FACTORIO.systemd.service && \
systemctl status FACTORIO.systemd.service