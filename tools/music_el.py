"""Turn the music takes from ElevenLabs Music into the game's tracks (music/<name>.ogg).

    python tools/music_el.py            every take in music_takes/
    python tools/music_el.py title_1    only the named tracks

Each take is trimmed of its silent head and tail, faded out at the very end, brought to
one loudness (LUFS below) by a plain gain, and written as Ogg Vorbis. ffmpeg must be on the
PATH. The game plays them from scripts/music.gd, which lists the same names.

The takes were made on elevenlabs.io/app/music (model Music v2.5, lyrics off, prompt
rewriting off, two variants) from the prompts in PROMPTS; how is in docs/making_sounds.md.
"""
import os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
TAKES = os.path.join(ROOT, "music_takes")
OUT = os.path.join(ROOT, "music")
LUFS = -18.0
FADE = 1.2

END = "no fade out. Instrumental only: no vocals, no choir, no drum kit, no electric guitar, no synthesizers."
# set: (seconds, prompt). Every prompt names the same band, so the pieces sound like one game.
PROMPTS = {
    "title": (120, "Instrumental main theme for a painted storybook fantasy card game. A warm, wondrous, memorable "
              "melody on solo flute and celesta over harp arpeggios and lush warm strings, soft French horns swelling "
              "in the second half, gentle glockenspiel sparkles, light orchestral hand percussion. Magical, inviting, "
              "a little mysterious, hopeful. 84 BPM, D major, 4/4. Intimate chamber-orchestra sound, polished modern "
              "orchestral game soundtrack. Starts softly with harp and celesta, builds to a full statement of the "
              "theme, then settles and ends on a gentle resolved chord, " + END),
    "menu": (120, "Instrumental menu music for a painted storybook fantasy card game: a cozy guild hall where players "
             "build their decks. Calm, warm and unobtrusive. A plucked harp and pizzicato strings pattern, a soft "
             "celesta melody in the mid range, clarinet and solo flute answering phrases, warm sustained strings, "
             "very light shaker and frame drum. Relaxed and curious, few sharp transients, not tiring on repeat. "
             "92 BPM, G major, 4/4. Intimate chamber-orchestra sound, polished modern orchestral game soundtrack. "
             "Ends on a gentle resolved chord, " + END),
    "battle_a": (120, "Instrumental duel music for a fantasy card game battle between young summoners and their "
                 "spirit beasts. Determined and adventurous, with steady forward motion but never frantic, so it "
                 "stays pleasant through a long match. Staccato string ostinato, pizzicato bass, frame drums and "
                 "tambourine with light taiko accents, a bold heroic melody on French horn answered by flute and "
                 "oboe, harp glissandos and celesta sparkles between phrases. 120 BPM, D minor, 4/4. "
                 "Chamber-orchestra fantasy game soundtrack, polished modern mix, moderate energy with a stronger "
                 "middle section. Ends with a firm resolved final chord, " + END),
    "battle_b": (120, "Instrumental duel music for a fantasy card game, a second battle theme that is playful, "
                 "cunning and adventurous. A lilting 6/8 feel with steady forward motion, never frantic, pleasant "
                 "through a long match. Clarinet and oboe trade a nimble melody over pizzicato strings and harp, a "
                 "frame drum and shaker keep the pulse, then warm strings and French horns rise for a sweeping "
                 "middle section before the nimble opening returns. 126 BPM, E minor, 6/8. Chamber-orchestra "
                 "fantasy game soundtrack, polished modern mix, moderate energy. Ends with a firm resolved final "
                 "chord, " + END),
    "tense": (120, "Instrumental late-game battle music for a fantasy card game: the duel is close to its end and "
              "every move counts. Tense, urgent and dramatic, but still melodic and heroic rather than frightening. "
              "A low string ostinato in driving eighth notes, taiko drums and timpani hits, muted brass stabs and "
              "swelling French horns, anxious woodwind runs, tremolo violins, a dark variation of a bold heroic "
              "theme that breaks through in the final third. 138 BPM, C minor, 4/4. Orchestral fantasy game "
              "soundtrack, polished modern mix. Ends with a strong final hit, " + END),
    "victory": (30, "Short instrumental victory music for a fantasy card game. It opens at once with a bright "
                "triumphant fanfare of French horns, trumpets and strings with glockenspiel and a harp glissando, "
                "then relaxes into a warm, proud, joyful melody on flute and strings, and ends on a satisfied "
                "resolved major chord. 100 BPM, D major, 4/4. Chamber-orchestra fantasy game soundtrack, polished "
                "modern mix. No fade out. Instrumental only: no vocals, no choir, no drum kit, no electric guitar, "
                "no synthesizers."),
    "defeat": (30, "Short instrumental defeat music for a fantasy card game. Gentle and bittersweet, not dark: a "
               "solo cello melody over slow harp and soft sustained strings, one distant French horn, a small hint "
               "of hope near the end, closing on a quiet resolved chord. 66 BPM, D minor, 4/4. Chamber-orchestra "
               "fantasy game soundtrack, polished modern mix. No fade out. Instrumental only: no vocals, no choir, "
               "no drum kit, no electric guitar, no synthesizers."),
}

# track in the game: take in music_takes/
# Takes the user dropped by ear on 2026-12-20 (still in music_takes/): mus_06 and mus_07
# (battle_3, battle_2), mus_12 (victory_2), mus_14 (defeat_2). The same day the user named the
# one track to keep for each place, which also took out mus_02 (title_1), mus_03 (menu_1),
# mus_08 (battle_4) and mus_09 (tense_1).
TRACKS = {
    "title_2": "mus_01_pages_of_wonder.wav",
    "menu_2": "mus_04_guild_hall_hearth.wav",
    "battle_1": "mus_05_summoner_s_gambit.wav",
    "tense_2": "mus_10_the_final_drew.wav",
    "victory_1": "mus_11_victory_of_the_arcane_deck.wav",
    "defeat_1": "mus_13_lost_but_not_forgotten.wav",
}


def ff(*args):
    return subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-y", *args], capture_output=True, text=True).stderr


def loudness(path):
    out = ff("-i", path, "-af", "ebur128=peak=true", "-f", "null", "-")
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", out)[-1]), float(re.findall(r"Peak:\s+(-?[\d.]+) dBFS", out)[-1])


def make(name):
    src = os.path.join(TAKES, TRACKS[name])
    tmp = os.path.join(TAKES, "_" + name + ".wav")
    cut = "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.03"
    # head, then the same from the other end, then the closing fade
    ff("-i", src, "-af", "%s,areverse,%s,afade=t=in:d=%s:curve=qsin,areverse" % (cut, cut, FADE), tmp)
    i, tp = loudness(tmp)
    gain = min(LUFS - i, -1.0 - tp)
    os.makedirs(OUT, exist_ok=True)
    dst = os.path.join(OUT, name + ".ogg")
    ff("-i", tmp, "-af", "volume=%.2fdB" % gain, "-c:a", "libvorbis", "-q:a", "5", "-ar", "48000", dst)
    os.remove(tmp)
    i2, tp2 = loudness(dst)
    dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", dst],
                               capture_output=True, text=True).stdout)
    print("%-10s %6.1fs  %5.1f LUFS  peak %5.1f dB  %4d KB  (gain %+.1f dB)" % (
        name, dur, i2, tp2, os.path.getsize(dst) // 1024, gain))


if __name__ == "__main__":
    for n in sys.argv[1:] or list(TRACKS):
        make(n)
