#!/usr/bin/env bash
# 停止云端轻量桌面：停 websockify 与 VNC :1（连带 Openbox/xterm）。
# 只停桌面，不影响正在运行的 DSH 服务。
pkill -f "websockify.*6080" || true
vncserver -kill :1 >/dev/null 2>&1 || true
echo "桌面已停止（DSH 未受影响）。"
