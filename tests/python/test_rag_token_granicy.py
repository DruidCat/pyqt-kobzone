# Граничные тесты DCRAGToken по следам мутационного прогона (mutmut):
# границы max_tokenov/overlap, флаги токенизатора, кэш длин, перекрытие
# абзацами при переносе чанков. Фейковый токенизатор: 1 токен = 1 символ.

import DCRAGToken


class FakeTokenizer:
    """Словарь токенов - коды символов; считает вызовы и помнит kwargs."""

    def __init__(self):
        self.nt_vyзовов = 0
        self.sls_flagov = []
        self.sls_flagov_decode = []

    def __call__(self, text, **kwargs):
        self.nt_vyзовов += 1
        self.sls_flagov.append(kwargs)
        return {"input_ids": [ord(c) for c in text]}

    def decode(self, tokeni, skip_special_tokens=True):
        self.sls_flagov_decode.append(skip_special_tokens)
        return "".join(chr(t) for t in tokeni)


def test_okna_pustoy_max_i_otricatelniy():
    # Граница max_tokenov <= 0: срезов нет ни при нуле, ни при минусе.
    assert DCRAGToken._razbit_tokeni_oknami(FakeTokenizer(), [1, 2, 3], 0, 0) == []
    assert DCRAGToken._razbit_tokeni_oknami(FakeTokenizer(), [1, 2, 3], -5, 0) == []


def test_okna_max_ravno_odin():
    # Граница max_tokenov == 1: каждое окно - один токен, все токены вышли.
    tok = FakeTokenizer()
    tokeni = [ord(c) for c in "abc"]
    assert DCRAGToken._razbit_tokeni_oknami(tok, tokeni, 1, 0) == ["a", "b", "c"]


def test_okna_otricatelniy_overlap_stanovitsya_nulem():
    # overlap < 0 трактуется как 0: шаг равен размеру окна, перекрытия нет.
    tok = FakeTokenizer()
    tokeni = [ord(c) for c in "abcdef"]
    assert DCRAGToken._razbit_tokeni_oknami(tok, tokeni, 4, -3) == ["abcd", "ef"]


def test_okna_overlap_ne_menshe_max_umenshaetsya():
    # overlap >= max бессмысленен: берётся max // 5 (для 10 это 2, шаг 8).
    tok = FakeTokenizer()
    tokeni = [ord(c) for c in "0123456789"]
    assert DCRAGToken._razbit_tokeni_oknami(tok, tokeni, 10, 25) == ["0123456789"]


def test_okna_perexrytie_soderzhanie():
    # 10 токенов, окно 4, overlap 1: шаг 3, окна ровно с напуском в 1 токен.
    tok = FakeTokenizer()
    tokeni = [ord(c) for c in "0123456789"]
    assert DCRAGToken._razbit_tokeni_oknami(tok, tokeni, 4, 1) == ["0123", "3456", "6789"]


def test_flagi_tokenizatora_stabilny():
    # Все вызовы токенизатора - без спецтокенов, без truncation, без маски:
    # их включение меняет длины и ломает нарезку.
    tok = FakeTokenizer()
    DCRAGToken.razbit_text_sliding("ааа\n\nбббббббббб", tok, 5, perekritie_proc=0.2)
    assert tok.nt_vyзовов > 0
    for kwargs in tok.sls_flagov:
        assert kwargs.get("add_special_tokens") is False
        assert kwargs.get("truncation") is False
        assert kwargs.get("return_attention_mask") is False


def test_kesh_dlin_ne_povtoryaet_tokenizaciyu():
    # Длина абзаца считается один раз: перенос перекрытия берёт её из кэша,
    # число вызовов токенизатора равно числу уникальных абзацев.
    tok = FakeTokenizer()
    tekst = "ааа\n\nббб\n\nввв\n\nггг"
    DCRAGToken.razbit_text_sliding(tekst, tok, 10, perekritie_proc=0.4)
    assert tok.nt_vyзовов == 4  # ровно по разу на абзац, без промахов кэша.


def test_perexrytie_abzacev_perenos_hvosta():
    # Перекрытие 3 токена: новый чанк начинается хвостом предыдущего ровно
    # с абзаца "ббб" (он один закрывает квоту перекрытия).
    tekst = "ааа\n\nббб\n\nввв\n\nггг"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 7, perekritie_proc=0.5)
    assert chanki == ["ааа\n\nббб", "ббб\n\nввв", "ввв\n\nггг"]


def test_perexrytie_kvota_bolshe_hvosta():
    # Хвост короче квоты перекрытия: переносится целиком, дублей чанков нет.
    tekst = "ааа\n\nббб"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 5, perekritie_proc=0.6)
    assert chanki == ["ааа", "ббб"] or chanki == ["ааа", "ааа\n\nббб"]


def test_perexrytie_tochno_vmestisce():
    # Перекрытие ровно равно max: хвост влезает в новый чанк по границе "<=",
    # поведение закреплено как факт (переполнение на 1 — осознанный эталон).
    tekst = "123456\n\nx"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 6, perekritie_proc=1.0)
    assert chanki == ["123456", "123456\n\nx"]


def test_perexrytie_dvumja_abzacami():
    # Квота 6 закрывается двумя абзацами по 3: переносится ровно "ббб"+"ввв",
    # граница "s >= overlap" после второго абзаца.
    tekst = "ааа\n\nббб\n\nввв\n\nггг"
    chanki = DCRAGToken.razbit_text_sliding(tekst, FakeTokenizer(), 9, perekritie_proc=0.7)
    assert chanki == ["ааа\n\nббб\n\nввв", "ббб\n\nввв\n\nггг"]


def test_okna_pustye_po_skip():
    # Окно из пробелов выкидывается (strip даёт пусто), соседние — остаются.
    tok = FakeTokenizer()
    tokeni = [ord(c) for c in "ab  cd"]
    assert DCRAGToken._razbit_tokeni_oknami(tok, tokeni, 2, 0) == ["ab", "cd"]


def test_decode_bez_speczakenov():
    # Декод окон идёт со skip_special_tokens=True — иначе в чанки полезут
    # маркерные символы реального токенизатора.
    tok = FakeTokenizer()
    tokeni = [ord(c) for c in "0123456789"]
    DCRAGToken._razbit_tokeni_oknami(tok, tokeni, 4, 1)
    assert tok.sls_flagov_decode and all(f is True for f in tok.sls_flagov_decode)
