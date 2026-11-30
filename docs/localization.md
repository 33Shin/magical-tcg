# Localization

The interface (menus, buttons, hints, windows, the game log) can be shown in English,
Japanese, French, German, Italian, Spanish (Spain and Latin America), Brazilian
Portuguese, Korean, Simplified and Traditional Chinese, Thai and Indonesian. Card names, card text and deck names
are not translated yet: they are the cards' own words and stay English everywhere,
and the card faces are kept out of translation altogether.

The player picks the language in Settings → Display → Language ("System language"
follows the computer's language when it is one of these, or else English: Chinese
in Taiwan, Hong Kong or Macau is Traditional, other Chinese Simplified; Spanish outside
Spain is Latin American; any Portuguese is Brazilian). For a
test run, `-- --lang=<code>` shows another language without saving it.

## How it works

- `scripts/i18n.gd` (`I18n`) loads `data/locale/<code>.json` at start (from
  `Settings.start()`) and switches Godot's `TranslationServer` to the chosen language.
  The codes are Godot locales: `ja fr de it es es_419 pt_BR ko zh_CN zh_TW th id`.
  Only the chosen language is handed to the `TranslationServer`, so a key one file
  lacks shows in English rather than in a neighbour (`es` for `es_419`).
- Japanese, Korean, Chinese and Thai are drawn in Noto Serif fonts that the game's own
  fonts fall back on (`I18n.with_fallbacks()`); the language in use puts its own font
  first, since Japanese and Simplified and Traditional Chinese draw the same Han
  characters differently.
- The keys are the English strings themselves. In a node the code writes
  `tr("End Turn")`; where there is no node (static functions) `I18n.t("End Turn")`.
- A string with values is translated first and filled in after:
  `tr("%d cards left") % n`, never `tr("%d cards left" % n)`.
- Words kept in a const table are marked with the comment `#i18n` at the end of their
  line, and translated where they are shown: `tr(DB.STATUS_NAME[s])`.
- Labels and buttons also translate their own text when the language changes; text
  composed in code changes when its screen is next built (the settings page rebuilds
  itself at once).

## Adding or changing text

1. Write the English in the code, wrapped as above.
2. Run `python tools/i18n_extract.py`: every language file gains the new keys (empty)
   and loses the ones no longer used.
3. Fill in the new keys in each `data/locale/<code>.json`.
4. `python tools/i18n_extract.py --check` must pass: every key translated, the same
   placeholders in the same order (GDScript cannot reorder them, so reword instead),
   the same leading/trailing spaces and line breaks, and every `P%d` kept.
5. If Japanese, Korean, Chinese or Thai changed, or a language was added, run
   `python tools/i18n_font.py` (needs `pip install fonttools`): it cuts the fallback
   fonts (Noto Serif JP, KR, SC, TC and Thai, SIL OFL) down to the characters used,
   into `art/fonts/`.

## The game log

Log lines name the players as `P%d` (P0 is the person at this screen). In English the
log rewrites them ("P0 plays" → "You play"). In other languages `P%d` is replaced by
the translation of "You" / "The opponent" at the start of a line and "you" / "the
opponent" elsewhere, so translations keep every `P%d`, put it first where they can, and
word the line so the verb suits either player ("P%d : joue %s", "P%d: %d Karten
gezogen"). Korean names the players 당신 / 상대방, which take the same particles;
Chinese, Thai and Japanese verbs do not change with the subject.

## Glossary

The words chosen for the game's terms, to keep card text consistent with the interface
when the cards are translated.

| English | 日本語 | Français | Deutsch | Italiano | Español |
|---|---|---|---|---|---|
| Ember / Tide / Grove | 焔 / 潮 / 森 | Braise / Marée / Bosquet | Glut / Flut / Hain | Brace / Marea / Bosco | Brasa / Marea / Arboleda |
| Storm / Void / Stone | 嵐 / 虚 / 岩 | Tempête / Néant / Roche | Sturm / Leere / Stein | Tempesta / Vuoto / Pietra | Tormenta / Vacío / Piedra |
| Creature | クリーチャー | Créature | Kreatur | Creatura | Criatura |
| Tactic / Divine Tactic | 戦術 / 神聖戦術 | Tactique / Tactique Divine | Taktik / Göttliche Taktik | Tattica / Tattica Divina | Táctica / Táctica Divina |
| Gear | 装備 | Équipement | Ausrüstung | Equipaggiamento | Equipo |
| Field | フィールド | Terrain | Feld | Campo | Campo |
| Energy | エネルギー | Énergie | Energie | Energia | Energía |
| Basic / Stage %d / Prime | 基本 / ステージ%d / プライム | Base / Niveau %d / Prime | Basis / Stufe %d / Prime | Base / Fase %d / Prime | Básica / Fase %d / Prime |
| Active / Bench | アクティブ / ベンチ | Actif / Banc | Aktiv / Bank | Attivo / Panchina | Activo / Banca |
| Retreat | 撤退 | Retraite | Rückzug | Ritirata | Retirada |
| Weakness / Resistance | 弱点 / 抵抗力 | Faiblesse / Résistance | Schwäche / Resistenz | Debolezza / Resistenza | Debilidad / Resistencia |
| Knocked Out | 気絶 | K.O. | K.O. | KO | K.O. |
| Prize card | プライズカード | carte Récompense | Preiskarte | carta Premio | carta de Premio |
| Special Conditions | 特殊状態 | États spéciaux | Spezielle Zustände | Condizioni Speciali | Condiciones Especiales |
| Poisoned / Burned | 毒 / 火傷 | Empoisonné / Brûlé | Vergiftet / Verbrannt | Avvelenato / Bruciato | Envenenado / Quemado |
| Asleep / Paralyzed / Confused | 睡眠 / 麻痺 / 混乱 | Endormi / Paralysé / Confus | Schlafend / Paralysiert / Verwirrt | Addormentato / Paralizzato / Confuso | Dormido / Paralizado / Confundido |
| Ability / Attack | 特性 / 攻撃 | Talent / Attaque | Fähigkeit / Attacke | Abilità / Attacco | Habilidad / Ataque |
| HP / damage | HP / ダメージ | PV / dégâts | KP / Schaden | PS / danni | PS / daño |
| Deck / Hand / Discard pile | デッキ / 手札 / トラッシュ | deck / main / défausse | Deck / Hand / Ablagestapel | mazzo / mano / pila degli scarti | mazo / mano / pila de descartes |
| Heads / Tails | 表 / 裏 | Face / Pile | Kopf / Zahl | Testa / Croce | Cara / Cruz |
| You / the opponent | あなた / 相手 | vous / l'adversaire | du / der Gegner | tu / l'avversario | tú / el rival |

| English | Español (Latinoamérica) | Português (Brasil) | 한국어 | 简体中文 | 繁體中文 | ไทย | Bahasa Indonesia |
|---|---|---|---|---|---|---|---|
| Ember / Tide / Grove | Brasa / Marea / Arboleda | Brasa / Maré / Bosque | 불꽃 / 파도 / 숲 | 余烬 / 潮汐 / 林地 | 餘燼 / 潮汐 / 林地 | เพลิง / กระแสน้ำ / พงไพร | Bara / Ombak / Rimba |
| Storm / Void / Stone | Tormenta / Vacío / Piedra | Tempestade / Vazio / Pedra | 폭풍 / 공허 / 바위 | 风暴 / 虚空 / 岩石 | 風暴 / 虛空 / 岩石 | พายุ / สุญญากาศ / ศิลา | Badai / Hampa / Batu |
| Creature | Criatura | Criatura | 소환수 | 召唤兽 | 召喚獸 | ตัวเรียก | Kreatur |
| Tactic / Divine Tactic | Táctica / Táctica Divina | Tática / Tática Divina | 전술 / 신성 전술 | 战术 / 神圣战术 | 戰術 / 神聖戰術 | กลยุทธ์ / กลยุทธ์ศักดิ์สิทธิ์ | Taktik / Taktik Ilahi |
| Gear | Equipo | Equipamento | 장비 | 装备 | 裝備 | อุปกรณ์ | Perlengkapan |
| Field | Campo | Campo | 필드 | 场地 | 場地 | สนาม | Medan |
| Energy | Energía | Energia | 에너지 | 能量 | 能量 | พลังงาน | Energi |
| Basic / Stage %d / Prime | Básica / Fase %d / Prime | Básica / Estágio %d / Prime | 기본 / %d단계 / 프라임 | 基本 / 第%d阶 / Prime | 基本 / 第%d階 / Prime | พื้นฐาน / ขั้น %d / ไพรม์ | Dasar / Tahap %d / Prime |
| Active / Bench | Activa / Banca | Ativa / Banco | 활성 / 벤치 | 活跃 / 后备区 | 活躍 / 後備區 | ด้านหน้า / เบนช์ | Aktif / Bench |
| Retreat | Retirada | Recuo | 퇴각 | 撤退 | 撤退 | ถอยหลัง | Mundur |
| Weakness / Resistance | Debilidad / Resistencia | Fraqueza / Resistência | 약점 / 저항 | 弱点 / 抗性 | 弱點 / 抗性 | จุดอ่อน / ความต้านทาน | Kelemahan / Resistensi |
| Knocked Out | K.O. | Nocauteada | 쓰러짐 | 击倒 | 擊倒 | หมดสติ | Tumbang |
| Prize card | carta de Premio | carta de Prêmio | 프라이즈 카드 | 奖赏卡 | 獎賞卡 | การ์ดรางวัล | kartu Hadiah |
| Special Conditions | Condiciones Especiales | Condições Especiais | 특수 상태 | 特殊状态 | 特殊狀態 | สภาวะพิเศษ | Kondisi Khusus |
| Poisoned / Burned | Envenenada / Quemada | Envenenada / Queimada | 중독 / 화상 | 中毒 / 灼伤 | 中毒 / 灼傷 | เป็นพิษ / ไหม้ | Diracuni / Terbakar |
| Asleep / Paralyzed / Confused | Dormida / Paralizada / Confundida | Adormecida / Paralisada / Confusa | 수면 / 마비 / 혼란 | 睡眠 / 麻痹 / 混乱 | 睡眠 / 麻痺 / 混亂 | หลับ / อัมพาต / สับสน | Tidur / Lumpuh / Linglung |
| Ability / Attack | Habilidad / Ataque | Habilidade / Ataque | 특성 / 기술 | 特性 / 招式 | 特性 / 招式 | ความสามารถ / การโจมตี | Kemampuan / Serangan |
| HP / damage | PS / daño | PS / dano | HP / 피해 | HP / 伤害 | HP / 傷害 | HP / ความเสียหาย | HP / kerusakan |
| Deck / Hand / Discard pile | mazo / mano / pila de descarte | baralho / mão / pilha de descarte | 덱 / 손패 / 버려진 카드 더미 | 卡组 / 手牌 / 弃牌堆 | 牌組 / 手牌 / 棄牌堆 | กองการ์ด / มือ / กองการ์ดที่ถูกทิ้ง | dek / tangan / tumpukan sampah |
| Heads / Tails | Cara / Cruz | Cara / Coroa | 앞면 / 뒷면 | 正面 / 反面 | 正面 / 反面 | หัว / ก้อย | Gambar / Angka |
| You / the opponent | tú / el oponente | você / o oponente | 당신 / 상대방 | 你 / 对手 | 你 / 對手 | คุณ / คู่แข่ง | kamu / lawan |

The words for the newer languages follow their card text in `docs/attack_l10n_table.md`
(Creature is the card text's "summon"); the element names are translated, as in the
other languages.

The player is addressed as あなた (plain form for buttons and the log, です/ます for
descriptions), *vous*, *du*, *tu* and *tú* (Spain and Latin America), *você*, 합니다체 for Korean
descriptions, 你, คุณ and *kamu*.
