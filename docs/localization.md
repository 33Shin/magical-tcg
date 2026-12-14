# Localization

The interface (menus, buttons, hints, windows, the game log) can be shown in English,
Japanese, French, German, Italian, Spanish (Spain and Latin America), Brazilian
Portuguese, Korean, Simplified and Traditional Chinese, Thai, Indonesian and Vietnamese,
and so can
the cards' rules and flavour text and the words on a card's frame (see "Card text"
below). Card, attack and ability names and deck names are the cards' own names and stay
English in every language.

The player picks the language in Settings → Display → Language ("System language"
follows the computer's language when it is one of these, or else English: Chinese
in Taiwan, Hong Kong or Macau is Traditional, other Chinese Simplified; Spanish outside
Spain is Latin American; any Portuguese is Brazilian). For a
test run, `-- --lang=<code>` shows another language without saving it.

## How it works

- `scripts/i18n.gd` (`I18n`) loads `data/locale/<code>.json` at start (from
  `Settings.start()`) and switches Godot's `TranslationServer` to the chosen language.
  The codes are Godot locales: `ja fr de it es es_419 pt_BR ko zh_CN zh_TW th id vi`.
  Only the chosen language is handed to the `TranslationServer`, so a key one file
  lacks shows in English rather than in a neighbour (`es` for `es_419`).
- Japanese, Korean, Chinese and Thai are drawn in Noto Serif fonts that the game's own
  fonts fall back on (`I18n.with_fallbacks()`); the language in use puts its own font
  first, since Japanese and Simplified and Traditional Chinese draw the same Han
  characters differently.
- Vietnamese needs no extra font: Palatino and Noto Serif have its letters. Almendra
  (the card frame's title font) does not, so in Vietnamese the translated words on a
  card's frame (stage badge, type line, footer) are set in Noto Serif SemiBold instead
  (`CardFace.card_word_font()`); card names stay in Almendra, being English.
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

## Card text

A card's rules text (attacks, abilities, Tactics, Crystals) is built from about 470
English sentence patterns, `tools/l10n/templates.py`: every text on a card is a run of
them, one after another. Each language translates every pattern once, in
`tools/l10n/<code>.json` (`"templates"`), and every flavour line (`"flavour"`);
`tools/l10n/en.json` is the English to copy from. Placeholders: `{c}` (`{c2}`..`{c6}`)
a card, attack or ability name (kept in English), `{n}` a number, `{e}` an element and `{s}` an
Affliction (both put in with the interface's own word for them, so the cards and the
menus agree).

    python tools/l10n/build.py           write data/locale/cards/<code>.json
    python tools/l10n/build.py --check   report only; exit 1 if anything is wrong
    python tools/l10n/build.py --table   also write docs/card_l10n_table.md for review

`build.py` reports any card text no run of templates matches (add a template and
translate it everywhere), templates no card uses, missing translations and placeholders
that differ from the English. The game looks a text up with `I18n.card(text)` and shows
the English where a language lacks it. The words on the frame (stage badge, type line,
Weak / Resist / Withdraw) are ordinary interface strings. Card faces are drawn once per
duel, so a language changed during a duel shows on the cards from the next one.

Then check that every card still fits in every language:

    Godot --path . --headless -s tools/card_fit_check.gd

It lists text cut off or running past its box, and exits 1 when a language has a
problem English does not. The usual fix is a shorter wording of the template involved.

Thai has no spaces between words, so the card face breaks Thai lines itself
(`CardFace._wrap`): at Godot's word ends, but never inside a word of `TH_KEEP` or an
element or Affliction word. A new Thai game word that gets split goes in `TH_KEEP`.

After changing card text in any language, run `tools/i18n_font.py` as for the
interface. To see every card face in a language: run a duel with
`-- --lang=<code> --faces=<dir>`.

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
| Creature | 霊獣 | Créature | Kreatur | Creatura | Criatura |
| Tactic / Cantrip / Divine | 戦術 / 小術 / 神聖 | Tactique / Atout / Divine | Taktik / Kniff / Göttlich | Tattica / Asso / Divina | Táctica / Truco / Divina |
| Relic | 秘宝 | Relique | Relikt | Reliquia | Reliquia |
| Domain | 領域 | Domaine | Domäne | Dominio | Dominio |
| Crystal / Aether / Prism | クリスタル / エーテル / プリズム | Cristal / Éther / Prisme | Kristall / Äther / Prisma | Cristallo / Etere / Prisma | Cristal / Éter / Prisma |
| Base / Ascended / Exalted | 基本 / 昇華 / 至高 | Base / Élevé / Exalté | Basis / Aufgestiegen / Erhaben | Base / Asceso / Esaltato | Base / Ascendida / Exaltada |
| Vanguard / Reserve | 先鋒 / 控え | Avant-garde / Réserve | Vorhut / Reserve | Avanguardia / Riserva | Vanguardia / Reserva |
| bind / withdraw | 宿す / 退却 | lier / se replier | binden / zurückziehen | legare / ripiegare | vincular / replegarse |
| Weakness / Resistance | 弱点 / 抵抗力 | Faiblesse / Résistance | Schwäche / Resistenz | Debolezza / Resistenza | Debilidad / Resistencia |
| defeated / ascend / descend | 撃破 / 昇華 / 降格 | vaincu / s'élever / redescendre | besiegt / aufsteigen / absteigen | sconfitto / ascendere / discendere | derrotado / ascender / descender |
| Sigil | 刻印 | Sigille | Sigille | Sigillo | Sigilo |
| Afflictions | 状態異常 | Affliction | Leiden | Afflizione | Aflicción |
| Poisoned / Burned | 毒 / 火傷 | Empoisonné / Brûlé | Vergiftet / Verbrannt | Avvelenato / Bruciato | Envenenado / Quemado |
| Asleep / Paralyzed / Confused | 睡眠 / 麻痺 / 混乱 | Endormi / Paralysé / Confus | Schlafend / Paralysiert / Verwirrt | Addormentato / Paralizzato / Confuso | Dormido / Paralizado / Confundido |
| Ability / Attack | 特性 / 攻撃 | Talent / Attaque | Fähigkeit / Attacke | Abilità / Attacco | Habilidad / Ataque |
| HP / damage | HP / ダメージ | PV / dégâts | KP / Schaden | PS / danni | PS / daño |
| Deck / Hand / the Ashes | デッキ / 手札 / 灰燼 | deck / main / les Cendres | Deck / Hand / Asche | mazzo / mano / le Ceneri | mazo / mano / las Cenizas |
| Heads / Tails | 表 / 裏 | Face / Pile | Kopf / Zahl | Testa / Croce | Cara / Cruz |
| You / the opponent | あなた / 相手 | vous / l'adversaire | du / der Gegner | tu / l'avversario | tú / el rival |

| English | Español (Latinoamérica) | Português (Brasil) | 한국어 | 简体中文 | 繁體中文 | ไทย | Bahasa Indonesia |
|---|---|---|---|---|---|---|---|
| Ember / Tide / Grove | Brasa / Marea / Arboleda | Brasa / Maré / Bosque | 불꽃 / 파도 / 숲 | 余烬 / 潮汐 / 林地 | 餘燼 / 潮汐 / 林地 | เพลิง / กระแสน้ำ / พงไพร | Bara / Ombak / Rimba |
| Storm / Void / Stone | Tormenta / Vacío / Piedra | Tempestade / Vazio / Pedra | 폭풍 / 공허 / 바위 | 风暴 / 虚空 / 岩石 | 風暴 / 虛空 / 岩石 | พายุ / สุญญากาศ / ศิลา | Badai / Hampa / Batu |
| Creature | Criatura | Criatura | 크리처 | 灵兽 | 靈獸 | สัตว์วิญญาณ | Kreatur |
| Tactic / Cantrip / Divine | Táctica / Truco / Divina | Tática / Truque / Divina | 전술 / 캔트립 / 신성 | 战术 / 小术 / 神圣 | 戰術 / 小術 / 神聖 | กลยุทธ์ / กลเม็ด / ศักดิ์สิทธิ์ | Taktik / Trik / Ilahi |
| Relic | Reliquia | Relíquia | 유물 | 遗宝 | 遺寶 | เครื่องราง | Relik |
| Domain | Dominio | Domínio | 영역 | 领域 | 領域 | อาณาเขต | Ranah |
| Crystal / Aether / Prism | Cristal / Éter / Prisma | Cristal / Éter / Prisma | 크리스탈 / 에테르 / 프리즘 | 水晶 / 以太 / 棱彩 | 水晶 / 以太 / 稜彩 | คริสตัล / อีเธอร์ / ปริซึม | Kristal / Eter / Prisma |
| Base / Ascended / Exalted | Base / Ascendida / Exaltada | Base / Ascendida / Exaltada | 기본 / 승화 / 초월 | 基础 / 升华 / 至高 | 基礎 / 昇華 / 至高 | พื้นฐาน / ยกระดับ / สูงสุด | Dasar / Bangkit / Agung |
| Vanguard / Reserve | Vanguardia / Reserva | Vanguarda / Reserva | 선봉 / 예비대 | 先锋 / 后备区 | 先鋒 / 後備區 | แนวหน้า / กองหนุน | Garda Depan / Cadangan |
| bind / withdraw | vincular / replegarse | vincular / retirar | 결속 / 후퇴 | 结缚 / 撤离 | 結縛 / 撤離 | ผูก / ถอนตัว | ikat / undur diri |
| Weakness / Resistance | Debilidad / Resistencia | Fraqueza / Resistência | 약점 / 저항 | 弱点 / 抗性 | 弱點 / 抗性 | จุดอ่อน / ความต้านทาน | Kelemahan / Resistensi |
| defeated / ascend / descend | derrotada / ascender / descender | derrotada / ascender / descer | 격파 / 승화 / 강등 | 击败 / 升华 / 降阶 | 擊敗 / 昇華 / 降階 | ถูกปราบ / ยกระดับ / ลดระดับ | dikalahkan / bangkit / turun |
| Sigil | Sigilo | Runa | 인장 | 印记 | 印記 | ตราอาคม | Rajah |
| Afflictions | Aflicción | Aflição | 상태 이상 | 异常状态 | 異常狀態 | อาการผิดปกติ | Gangguan |
| Poisoned / Burned | Envenenada / Quemada | Envenenada / Queimada | 중독 / 화상 | 中毒 / 灼伤 | 中毒 / 灼傷 | เป็นพิษ / ไหม้ | Diracuni / Terbakar |
| Asleep / Paralyzed / Confused | Dormida / Paralizada / Confundida | Adormecida / Paralisada / Confusa | 수면 / 마비 / 혼란 | 睡眠 / 麻痹 / 混乱 | 睡眠 / 麻痺 / 混亂 | หลับ / อัมพาต / สับสน | Tidur / Lumpuh / Linglung |
| Ability / Attack | Habilidad / Ataque | Habilidade / Ataque | 특성 / 기술 | 特性 / 招式 | 特性 / 招式 | ความสามารถ / การโจมตี | Kemampuan / Serangan |
| HP / damage | PS / daño | PS / dano | HP / 피해 | HP / 伤害 | HP / 傷害 | HP / ความเสียหาย | HP / kerusakan |
| Deck / Hand / the Ashes | mazo / mano / las Cenizas | baralho / mão / Cinzas | 덱 / 손패 / 잿더미 | 卡组 / 手牌 / 灰墟 | 牌組 / 手牌 / 灰墟 | กองการ์ด / มือ / กองเถ้าถ่าน | dek / tangan / Abu |
| Heads / Tails | Cara / Cruz | Cara / Coroa | 앞면 / 뒷면 | 正面 / 反面 | 正面 / 反面 | หัว / ก้อย | Gambar / Angka |
| You / the opponent | tú / el oponente | você / o oponente | 당신 / 상대방 | 你 / 对手 | 你 / 對手 | คุณ / คู่แข่ง | kamu / lawan |

| English | Tiếng Việt |
|---|---|
| Ember / Tide / Grove | Hỏa / Thủy / Mộc |
| Storm / Void / Stone | Lôi / Hỗn Nguyên / Thạch |
| Native / Raw | Vô Hệ / Thuần |
| Creature | Linh Thú |
| Tactic / Cantrip / Divine | Chiến Thuật / Tiểu Thuật / Thần Thuật |
| Relic | Bảo Vật |
| Domain | Lãnh Địa |
| Crystal / Aether | Linh Thạch / Linh Khí |
| Base / Ascended / Exalted | Cơ Bản / Thăng Cấp / Tối Thượng |
| Vanguard / Reserve | Tiên Phong / Dự Bị |
| bind / withdraw | gắn / rút lui |
| Weakness / Resistance | Điểm Yếu / Kháng Cự |
| defeated / ascend / descend | bị hạ gục / thăng cấp / giáng cấp |
| Sigil | Ấn Ký |
| Afflictions | Dị Trạng |
| Poisoned / Burned | Trúng Độc / Bỏng |
| Asleep / Paralyzed / Confused | Ngủ Mê / Tê Liệt / Loạn Trí |
| Ability / Attack | Năng Lực / Đòn Đánh |
| HP / damage | HP / sát thương |
| Deck / Hand / the Ashes | bộ bài / bài trên tay / Tro Tàn |
| Heads / Tails | Ngửa / Sấp |
| You / the opponent | bạn / đối thủ |

Creature is never a "summoned beast" (소환수, 召唤兽, ตัวเรียก): summon is only the verb, so the
creature word stays clear of it. Japanese, Chinese and Thai call a creature a spirit beast (霊獣, 灵兽/靈獸 counted
with 只/隻, สัตว์วิญญาณ): the lore's summoned creature, in few characters. Sigil is a word
for a magic mark in every language, never "seal" or "secret": the Great Seal (the
adventure's reward) must stay distinct from it, so in Italian it is *Gran Suggello*, not
a Sigillo. Thai calls an element ธาตุ (ประเภท is only "kind", as in every kind of
card). The element names are translated, as in the other languages.

The player is addressed as あなた (plain form for buttons and the log, です/ます for
descriptions), *vous*, *du*, *tu* and *tú* (Spain and Latin America), *você*, 합니다체 for Korean
descriptions, 你, คุณ, *kamu* and *bạn*. Vietnamese, like Chinese and Thai, does not change
the verb with the subject, so its log lines put `P%d` first.
