# Смоук QML-стека: offscreen-движок QtQuick собирает простейший компонент.
# Проверяет, что Qt/QML в venv живы и pytest-qt поднят, — до тестов виджетов.
# Приложение (main.py, LM Studio, GPU) не запускается.
import pytest

pytest.importorskip("PyQt6.QtQml")

from PyQt6.QtCore import QUrl
from PyQt6.QtQml import QQmlComponent, QQmlEngine

QML_PROB = "import QtQuick\nText { text: \"Привет\"; font.pixelSize: 24 }\n".encode()


def test_qml_dvigatel_sobiraet_komponent(qtbot):
    # qapp от pytest-qt уже создан (offscreen через conftest).
    engine = QQmlEngine()
    komponent = QQmlComponent(engine)
    komponent.setData(QML_PROB, QUrl("qrc:/prob.qml"))
    assert komponent.isReady(), f"QML не собрался: {komponent.errorString()}"
    objekt = komponent.create()
    assert objekt is not None
    assert objekt.property("text") == "Привет"
    objekt.deleteLater()
