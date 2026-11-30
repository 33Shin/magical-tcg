# Localization

The interface (menus, buttons, hints, windows, the game log) can be shown in English,
Japanese, French, German, Italian and Spanish. Card names, card text and deck names
are not translated yet: they are the cards' own words and stay English everywhere,
and the card faces are kept out of translation altogether.

The player picks the language in Settings → Display → Language ("System language"
follows the computer's language when it is one of these, or else English). For a
test run, `-- --lang=<code>` shows another language without saving it.

## How it works

- `scripts/i18n.gd` (`I18n`) loads `data/locale/<code>.json` at start (from
  `Settings.start()`) and switches Godot's `TranslationServer` to the chosen language.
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
5. If Japanese changed, run `python tools/i18n_font.py`: it cuts the Japanese fallback
   font (Noto Serif JP, SIL OFL) down to the characters used, into `art/fonts/`.

## The game log

Log lines name the players as `P%d` (P0 is the person at this screen). In English the
log rewrites them ("P0 plays" → "You play"). In other languages `P%d` is replaced by
the translation of "You" / "The opponent" at the start of a line and "you" / "the
opponent" elsewhere, so translations keep every `P%d`, put it first where they can, and
word the line so the verb suits either player ("P%d : joue %s", "P%d: %d Karten
gezogen").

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

The player is addressed as あなた (plain form for buttons and the log, です/ます for
descriptions), *vous*, *du*, *tu* and *tú*.
