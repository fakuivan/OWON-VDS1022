#!/bin/sh

set -eu

APP_HOME=/app/owon

mkdir -p "$HOME/.owon-vds-tiny"
cd "$HOME"

export LD_LIBRARY_PATH="$APP_HOME/lib:/app/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

exec /app/jre/bin/java \
  -Djava.library.path="$APP_HOME/lib" \
  -cp "$APP_HOME/lib/*" \
  com.owon.vds.tiny.Main "$@"
