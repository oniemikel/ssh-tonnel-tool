#!/bin/bash

read -p "SSHサーバーのパブリックIP: " REMOTE_IP
read -p "ユーザー名 (default opc): " SSH_USER
SSH_USER=${SSH_USER:-opc}

read -p "SSH接続ポート (default 22): " SSH_PORT
SSH_PORT=${SSH_PORT:-22}

read -p "秘密鍵のパス: " KEY_FILE
read -p "ローカルポート: " LOCAL_PORT

read -p "転送先ターゲット (default localhost:PORT): " TARGET_INPUT
if [ -z "$TARGET_INPUT" ]; then
    REMOTE_TARGET="localhost:$LOCAL_PORT"
elif [[ ! "$TARGET_INPUT" == *":"* ]]; then
    REMOTE_TARGET="localhost:$TARGET_INPUT"
else
    REMOTE_TARGET="$TARGET_INPUT"
fi

# 接続文字列の作成
SSH_OPTS="-f -N -L ${LOCAL_PORT}:${REMOTE_TARGET} -p ${SSH_PORT}"
[ -n "$KEY_FILE" ] && SSH_OPTS="$SSH_OPTS -i $KEY_FILE"

echo "Connecting as $SSH_USER@$REMOTE_IP..."
ssh $SSH_OPTS "${SSH_USER}@${REMOTE_IP}"

TUNNEL_PID=$(pgrep -f "ssh.*-L ${LOCAL_PORT}:${REMOTE_TARGET}")

if [ -n "$TUNNEL_PID" ]; then
    echo "Tunnel Established! (PID: $TUNNEL_PID)"
    $SHELL
    kill $TUNNEL_PID
    echo "Tunnel closed."
else
    echo "Failed to establish tunnel."
fi