# Общие настройки pytest для KOBzone.
# Запуск: venv/bin/pytest -X dev (из корня репозитория).
# Тесты не запускают приложение, LM Studio и GPU — только чистые функции
# и offscreen-QML.
import faulthandler
import os
import sys

# Сегфолты и скрытые ошибки C-расширений печатаются стек-трейсом, а не молчат.
faulthandler.enable()

# GUI тестов — только offscreen, чтобы не требовать X11/Wayland.
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

# Пути: корень репозитория и DCScripts (модули импортируются плоскими именами,
# как это делает приложение).
KORNE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
for put in (KORNE, os.path.join(KORNE, "DCScripts")):
    if put not in sys.path:
        sys.path.insert(0, put)
