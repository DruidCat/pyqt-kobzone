# Тесты KOBzone

Единая точка размещения проверок (правило варианта B, 02.01.2027).

```
tests/
  run_all.sh    полный гейт: venv/bin/python -X dev -m pytest -q
  python/       pytest-набор (conftest.py: offscreen, плоские пути DCScripts,
                faulthandler); пути в pytest.ini (testpaths = tests/python)
  cpp/          (задел: Qt-модулей C++ в проекте нет)
  qml/          (дымокур QML живёт у pytest: test_qml_smoke.py, QQmlEngine
                headless - отдельный qmltestrunner не заводился)
  integration/  (задел; прогоны с LM Studio/GPU запрещены политикой тестов)
```

Политика: тяжёлые зависимости (transformers, LLM, сеть) в тестах заменяются
фейковыми двойниками-шпионами; мутационный прогон mutmut - только модули
с покрытием >= 25% (замер `--cov=DCScripts --cov-report=term`).
