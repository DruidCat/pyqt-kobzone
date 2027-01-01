# Тесты token-aware режимов (DCRAGToken) на ФЕЙКОВОМ токенизаторе:
# один токен = один символ. Никаких transformers, LLM и сети — чистая логика
# нарезки окон и упаковки абзацев.

import DCRAGToken


class FakeTokenizer:
    """Словарь токенов — коды символов; decode собирает строку обратно."""

    def __call__(self, text, **kwargs):
        return {"input_ids": [ord(c) for c in text]}

    def decode(self, tokeni, skip_special_tokens=True):
        return "".join(chr(t) for t in tokeni)


def test_pustoy_vhod():
    assert DCRAGToken.razbit_text_sliding("", FakeTokenizer(), 10) == []


def test_melkie_abzacy_upakovany_v_odin_chank():
    # Три абзаца по 3 символа в вместилище 10 токенов (без перекрытия) — один чанк.
    tekst = "ааа\n\nббб\n\nввв"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 10, perekritie_proc=0)
    assert chanki == ["ааа\n\nббб\n\nввв"]


def test_ne_vlezayut_dva_chanka():
    # По 4 символа в окно 10 без перекрытия: первые два влезают, третий — новый чанк.
    tekst = "аааа\n\nбббб\n\nвввв"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 10, perekritie_proc=0)
    assert chanki == ["аааа\n\nбббб", "вввв"]


def test_gigantskiy_abzac_rezhan_oknami():
    # 10 символов в окно 4, перекрытие 25% (1 токен): >2 окон, полное покрытие текста.
    tekst = "0123456789"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 4, perekritie_proc=0.25)
    assert len(chanki) > 2
    pokrito = set()
    for ch in chanki:
        pokrito.update(ch)
    assert pokrito == set(tekst)
    for ch in chanki:
        assert len(ch) <= 4


def test_peremennye_dliny_kosh():
    # Кэш длин не должен ломать повторные вызовы на одном тексте (стабильность).
    tokenizer = FakeTokenizer()
    tekst = "раз\n\nдва\n\nтри"
    p1 = DCRAGToken.razbit_text_sliding(tekst, tokenizer, 4)
    p2 = DCRAGToken.razbit_text_sliding(tekst, tokenizer, 4)
    assert p1 == p2


def test_poluchit_chanki_ids_pustomu():
    tokenizer = FakeTokenizer()
    tekst = "аб\n\nвг"
    assert (DCRAGToken.poluchit_chanki(tekst, tokenizer, 8)
            == DCRAGToken.razbit_text_sliding(tekst, tokenizer, 8))
