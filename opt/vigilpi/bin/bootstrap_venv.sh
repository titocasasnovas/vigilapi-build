#!/bin/bash
set -e
PY=/usr/bin/python3
VENV_DIR=/opt/vigilpi/venv
if [ ! -d "$VENV_DIR" ]; then
  $PY -m venv $VENV_DIR
  $VENV_DIR/bin/pip install --upgrade pip
  $VENV_DIR/bin/pip install -r /opt/vigilpi/backend/requirements.txt
fi
echo "Venv ready at $VENV_DIR"
