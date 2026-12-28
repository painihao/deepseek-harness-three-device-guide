#!/usr/bin/env bash
# 启动云端轻量桌面：Openbox + TigerVNC + noVNC（1280x720）
# 安全：VNC 无密码，只监听 127.0.0.1，靠 Codespaces 私有端口转发 + GitHub 登录保护。
#       6080 端口切勿改成 Public。
# 可重复运行：已在运行则直接提示，不重复启动。
set -euo pipefail

# 1) 启动 VNC 显示 :1（已运行则跳过）
if pgrep -f "Xtigervnc :1" >/dev/null 2>&1; then
  echo "VNC 已在运行，跳过启动。"
else
  vncserver :1 -geometry 1280x720 -depth 24 -localhost yes -SecurityTypes None \
    -xstartup /usr/bin/openbox-session >/tmp/vncserver.log 2>&1 || true
  # 等待 VNC 监听 5901；等不到就报错，不要假装成功
  ok=0
  for _ in $(seq 1 20); do
    if ss -ltn 2>/dev/null | grep -q '127.0.0.1:5901'; then ok=1; break; fi
    sleep 0.5
  done
  if [ "$ok" != 1 ]; then
    echo "启动失败：VNC 没有监听 127.0.0.1:5901，请看日志 /tmp/vncserver.log" >&2
    tail -n 20 /tmp/vncserver.log >&2 2>/dev/null || true
    exit 1
  fi
  # 在桌面里开一个终端窗口（已开则不重复开）
  pgrep -f "xterm" >/dev/null 2>&1 || DISPLAY=:1 xterm >/tmp/xterm.log 2>&1 &
fi

# 2) 启动 websockify：6080（noVNC 网页）-> 5901（VNC），只监听本机
if pgrep -f "websockify.*6080" >/dev/null 2>&1; then
  echo "websockify 已在运行，跳过启动。"
else
  websockify --web=/usr/share/novnc 127.0.0.1:6080 127.0.0.1:5901 \
    >/tmp/websockify.log 2>&1 &
  ok=0
  for _ in $(seq 1 20); do
    if ss -ltn 2>/dev/null | grep -q '127.0.0.1:6080'; then ok=1; break; fi
    sleep 0.5
  done
  if [ "$ok" != 1 ]; then
    echo "启动失败：websockify 没有监听 127.0.0.1:6080，请看日志 /tmp/websockify.log" >&2
    tail -n 20 /tmp/websockify.log >&2 2>/dev/null || true
    exit 1
  fi
fi

echo "桌面已启动：在 Ports 面板确认 6080 为 Private，打开转发地址的 /vnc.html 点 Connect。"
