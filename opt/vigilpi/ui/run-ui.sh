#!/bin/bash
export XDG_RUNTIME_DIR=/run/user/1000
# start wayland compositor stub or rely on Weston if installed
# For MVP assume weston or sway is configured; otherwise run the QML app directly
QML_DIR=/opt/vigilpi/ui/qml
exec /opt/vigilpi/venv/bin/python3 - <<'PY'
from PySide2.QtWidgets import QApplication
from PySide2.QtQml import QQmlApplicationEngine
import sys
app = QApplication(sys.argv)
engine = QQmlApplicationEngine()
engine.load("%s/Main.qml" % ("%s" % "'''"+QML_DIR+"'''"))
if not engine.rootObjects():
    sys.exit(1)
sys.exit(app.exec_())
PY
