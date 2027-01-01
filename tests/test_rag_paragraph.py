# Тесты чистого режима Chunking «по абзацам» (DCRAGParagraph) — без GUI и LLM.
import DCRAGParagraph
import pytest


@pytest.mark.parametrize("tekst,ochidaem", [
    ("", []),                                           # пустой вход
    ("   \n\n  ", []),                                  # только пустота
    ("один абзац", ["один абзац"]),                     # один блок
    ("раз\n\nдва", ["раз", "два"]),                     # два блока
    ("раз\n\n\n\nдва", ["раз", "два"]),                 # много пустых строк между
    ("  раз  \n\n  два  ", ["раз", "два"]),             # обрезка полей
    ("первый\nвторой\n\nтретий", ["первый\nвторой", "третий"]),  # мягкий перенос внутри
])
def test_razbit_na_abzaci(tekst, ochidaem):
    assert DCRAGParagraph.razbit_na_abzaci(tekst) == ochidaem


def test_poluchit_chanki_ids_pustomu():
    # Публичная обёртка режима 1 обязана совпадать с базовой функцией.
    tekst = "а\n\nбб\n\nввв"
    assert DCRAGParagraph.poluchit_chanki(tekst) == DCRAGParagraph.razbit_na_abzaci(tekst)
