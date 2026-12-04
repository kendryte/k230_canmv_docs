# Open-Vocabulary Keyword Spotting Example

Want the device to respond when it hears "Hello Xiaonan" or "Hey Kendryte"? This example lets you **register your own wake-up words live using your own voice**, with both Chinese and English supported.
Once registered, the device continuously listens to the microphone; the moment it hears any of these words, it wakes up immediately and tells you which one it was.

Registration and detection are both done offline on the K230 development board: no need to retrain the model on a computer, and no internet connection required.

```{note}
**Chinese and English use two independent acoustic models**: Chinese is modeled with 59 classes of initials/finals, while English is modeled with 42 classes of ARPAbet phonemes. Their normalization parameters, threshold calibration, and registration files are not interchangeable.
The **中文 / English** buttons on the interface are used to switch between them. Switching **releases the old model before loading the new one**, so only one model occupies memory at any time.
Wake-up words for the two languages are stored separately, do not affect each other, and do not cause false wake-ups for one another.
```

## Features

| Feature | Description |
| --- | --- |
| Wake-up words as you choose | No fixed vocabulary; record 3 times to register. For Chinese, 4 or more characters are recommended ("Hello Xiaonan"); for English, 3 or more syllables and 6 or more phonemes are recommended ("Hey Kendryte") |
| One-click Chinese-English switching | The top button switches both the **wake-up model** and the **interface language**: the entire interface is in Chinese when Chinese is selected, and in English when English is selected; languages not installed in the firmware are automatically hidden |
| Multiple wake-up words | Up to 8 words per language, monitored and distinguished simultaneously. All words share a single neural network inference; adding more words barely adds overhead |
| Distinguishes similar words | Two-stage judging: "Hello Xiaonan" vs "Hello Xiaozhi" and "Hey Ken" vs "Hey Kendryte" won't trigger each other; overly similar words are blocked during registration |
| Fast response | Processes audio every 160 ms; about 0.3 s from speaking to wake-up; neural network runs on the KPU, the rest of the computation runs in firmware C/C++ modules |
| Worry-free recording | Stops automatically when you finish speaking; automatically turns down microphone volume when too loud, the volume bar turns red to alert; timeout reminder if no speech is detected |
| Wake-up indication | Speaker plays a prompt tone on wake-up; the screen highlights the word in its own color |
| Adjustable sensitivity | Three levels, adjusts the tightness of both judging stages simultaneously; Chinese and English each have their own calibration values |
| Flexible management | Delete a single wake-up word or clear all at once; cancel anytime during registration |
| Multiple screens | IDE virtual screen by default; also supports development board LCD touchscreen and HDMI; interface auto-layouts by resolution and orientation |
| Offline, private | Recordings and registration results are only saved on the development board's SD card under `enroll/` |

---

## Quick Start

In VS Code's **CanMV plugin**, run `/sdcard/examples/31-OPEN-KWS/open_kws_app.py`, open the virtual screen preview, and use the mouse to click the on-screen buttons to operate.

| Landscape 800×480 · Detecting | Portrait 480×800 · Registering |
| :-: | :-: |
| ![Landscape detection interface](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/ui_landscape.png) | ![Portrait registration interface](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/ui_portrait.png) |
| After saying the wake-up word, the curve crosses the red line, "Wake! kw_0" pops up and a prompt tone plays | Currently recording segment 2; during registration, "Register New Word" becomes "Cancel Registration" |

| Area | Content |
| --- | --- |
| Top | Title, **language switch** (Chinese / English), and sensitivity toggle (current level highlighted); below shows operation hints and results |
| Score card | The curve is the maximum of "score − threshold" across all wake-up words; crossing the red line and passing the second stage triggers wake-up; below shows real-time volume bar, voice indicator, and processing time |
| Wake-up word card | Words registered in the current language: color, ID, threshold, decoded units (separated by syllable using `\|` in English), each row has a "Delete" button; scrollable when many words |
| Bottom buttons | Register new word / New word (during registration, becomes "Cancel Registration / Cancel"), Record / Record take N, Start detection / Start detect, Clear all / Clear all |

### Switch Language (switch the interface language simultaneously)

Click **Chinese** or **English** at the top; this single button switches two things simultaneously:

| | Content switched |
| --- | --- |
| **Wake-up functionality** | Release the current model → load the model, unit table, and frontend parameters in the other language → load the wake words in that language |
| **Interface display** | Titles, buttons, status prompts, error messages, and sensitivity level names are **all** switched to that language |

![English interface · Detecting](https://www.kendryte.com/api/imagecdn/zh/sdk/canmv_k230_sdk/attachments/ui_landscape_en.png)

The image above shows the same interface after switching to **English**: the title, sensitivity levels (Sensitive / Normal / Conservative),
bottom buttons, status prompts, and wake word list have all switched to English, and the wake words have also been replaced with the English set (phonemes are separated by syllable using `|`).

In other words, the entire interface is in Chinese when Chinese is selected and in English when English is selected; there is no such mix as “a Chinese interface with English wake words.”
The Chinese interface requires a CJK font (Source Han Sans under `/sdcard/res/font/`); the English interface uses only ASCII, so even if the font fails to load, the LVGL built-in font can display it normally.

The language selection is remembered, so the language used last time is selected directly on the next startup (stored in `settings.json`). **The language button is disabled during registration**, so please complete or cancel the registration first.

When only one language is installed in the firmware (the other module is disabled in Kconfig), the button shows only that language, and the interface is fixed to that language.

### Display Modes

Use the IDE virtual screen by default (800 x 480). To run on the entity screen, modify the `DISPLAY_MODE` configuration of the `open_kws_app.py` starting "screen":

| Value | Display | Operation |
| --- | --- | --- |
| `"VIRT"` (default) | IDE virtual screen | Click with mouse in CanMV plugin preview |
| `"LCD"` | Development board MIPI screen (e.g., 01studio's ST7701) | Screen has built-in touch |
| `"HDMI"` | HDMI monitor | Click with mouse in IDE preview |
| `"AUTO"` | Use development board LCD if a touchscreen can be opened, otherwise use IDE virtual screen | Same as above |

- When using LCD, the resolution is automatically selected based on the firmware-supported screen list (`Display.list_modes()`) and the size reported by the touchscreen; you can also specify with `DISPLAY_SIZE`, e.g., `(480, 800)` for portrait.
- The interface's fonts, spacing, and buttons scale to the screen size: side-by-side columns in landscape, stacked vertically in portrait; on screens larger than 1280×720, the interface is centered.
- If the touchscreen cannot be opened, input automatically falls back to the IDE preview.

### ① Register a Wake-Up Word

1. Click **Register New Word / New word**.
2. Click **Record Segment 1 / Record take 1**, then clearly say the wake-up word once.
   - After speaking, pause for about 0.8 seconds, and the recording ends automatically (up to 4 seconds); if no speech within 7 seconds, you'll be prompted to re-record.
   - After recording starts, you must speak continuously above the speech threshold for 0.32 seconds for it to count as starting to speak; closing a door or moving a chair won't trigger it; the recording won't end until at least 0.64 seconds of speech has been captured, so there won't be a situation where 「it finishes recording before you've even spoken」.
   - The program automatically extracts the portion with sound and checks the recording quality.
   - You can check the volume bar before recording: green is normal, red means the sound is too loud, please move further away or speak more quietly. When the volume is too loud and causes the recording to fail, the program automatically reduces the microphone volume and prompts you to re-record; the adjusted volume will be saved and used for subsequent registration and detection.
3. Record segments 2 and 3 in the same way, keeping the same speaking speed and volume across all three takes. If a segment doesn't pass, just re-record that segment.
4. After all 3 segments pass, it automatically proceeds to computation and displays progress; once complete, the new word is immediately available, and the status bar shows the decoded units, for example:

   ```text
   kw_0 enrolled: HH EY | K EH N | D R AY T   (threshold -2.330, 1 word(s) total)
   ```

You can click **Cancel Registration / Cancel** at any time during the registration process to abandon the current registration; already registered words won't be affected.
Repeat the steps above to continue adding words, with a maximum of 8 per language. The registration results are stored in the `enroll/<语言>/` directory and are automatically loaded on the next startup.

### ② Wake-Up

1. Click **Start detect**, and say any registered word into the microphone.
2. On wake-up, the curve crosses the red line, a prompt pops up on the screen in the word's color, the speaker plays a prompt tone, the status bar displays the score, threshold, and weakest-syllable score, and the serial port prints simultaneously:

   ```text
   >>> WAKE kw_0 score=-0.707 th=-2.987 @12.56s
   ```

3. Click again (the button becomes **Stop**) to stop.

The default prompt tone is the built-in "ding-dong" sound; you can replace it with your own wav file (16 kHz mono) via `WAKE_SOUND`, e.g., `"/sdcard/examples/utils/wozai.wav"`, or set to `None` to disable it.

### ③ Sensitivity

If there are many missed wake-ups, adjust to Sensitive; if there are many false wake-ups, adjust to Conservative. It takes effect immediately and applies to all words in the current language. The levels for the two languages are **calibrated separately**:

| Level | First-stage threshold offset | Verification sequence count | α | δ | Verification threshold |
| --- | --- | --- | --- | --- | --- |
| Chinese Sensitive / Normal / Conservative | −0.15 / 0 / +0.15 | 8 / 8 / 3 | 0 / 2.0 / 2.0 | 0 / 1.25 / 1.25 | −3.0 |
| English Sensitive / **Normal** / Conservative | −0.15 / 0 / +0.15 | 8 / 1 / 1 | 0 / 0 / 0 | 0 / 0 / **+1.4** | **−6.0** |

```{note}
Only **Normal** for English has measured calibration data (K230 test set: 64/64 true positives detected, "Hey Ken-" prefix triggered falsely 1/64 times).
Conservative's δ=+1.4 tightens the verification threshold to −4.6. In testing, it eliminates the only prefix false trigger on that test set, but leaves only a 0.27 margin for the worst true positive. If unsure, use Normal.
```

| Level | Suitable Scenario |
| --- | --- |
| Sensitive / Sensitive | Quiet environment, speaking softly, wanting easier wake-up |
| Normal / Normal (default) | Most scenarios, balancing wake-up rate and false wake-up resistance |
| Conservative / Conservative | Several similar words registered, or many voices around, wanting to avoid false wake-ups |

### ④ Delete Wake-Up Words

- **Delete single**: Click **Delete / Delete** on that word's row; the button becomes **Confirm Delete**, click again within 5 seconds to delete that word and its recordings. You can delete during detection. The list's scroll position is maintained, and deleting a word near the bottom when the list is full with 8 items will not jump back to the top.
- **Clear all**: Click **Clear all / Clear all**; the button becomes **Confirm Clear?**, click again within 5 seconds to delete all wake-up words and recordings; after clearing, new words are renumbered from `kw_0`. **Only the current language is cleared**; words in the other language are unaffected.

Both operations auto-cancel if not clicked again within 5 seconds.

### Possible Messages During Registration

| Message | Cause | Solution |
| --- | --- | --- |
| Recording too short / too long | The extracted speech is not between 0.5–2.5 s (English) or 0.6–2.5 s (Chinese) | Say the complete wake-up word, don't say extra words |
| Volume too low | Peak is too small | Move closer to the microphone, 30–100 cm is suitable |
| Volume too high (clipping) | Too many samples have waveform peaks cut off, and the microphone volume is already at the lowest | Move further away or speak more quietly |
| No speech detected | Volume hasn't been noticeably higher than ambient noise within 7 seconds | Move closer to the microphone, speak louder |
| Almost no voice can be heard | Speech is less than 3 dB above ambient noise | Move closer to the microphone, speak louder |
| Wake-up word too short | Fewer than 4 Chinese syllables; fewer than 3 English vowel nuclei or 6 phonemes | Choose a longer word (「小楠」→「你好小楠」、"Kendryte" → "Hey Kendryte") |
| Recordings differ too much between segments | Calculated threshold is higher than the worst segment recording | Keep the same speaking speed and volume across all three recordings |
| Too similar to registered kw_x | The new word would trigger kw_x | Choose a word with more distinctive pronunciation |
| Saying kw_x would also wake the new word | The new word is a subset of the old word ("wo lai le" ⊂ "wo zhen lai le") | Choose a different word |

The recording's SNR threshold is **3 dB** (`openkws.MIN_SNR_DB`). This is a baseline rather than a quality standard —— below it, speech is essentially buried in noise, and even when recorded, there is nothing to decode.
Recordings with an SNR between 3–10 dB will be **accepted with an 「environment is noisy」 notice**, and whether that is acceptable is up to you; above 10 dB (`WARN_SNR_DB`), no notice is shown.
Rooms with high background noise can therefore still complete registration, at the cost of a potentially lower wake-up rate.

---

## Differences Between Chinese and English

Shared components (**exactly identical**): the window function and Mel filter bank of the log-Mel frontend, 96-frame sliding-window inference, CTC-forward scoring, confirmation frame count, cooldown time, VAD, and the registered threshold calibration method.

Differences:

| Item | Chinese | English |
| --- | --- | --- |
| Modeling unit | 59 classes (21 initials + 35 finals + 3 special) | 42 classes (39 ARPAbet phonemes + 3 special) |
| Normalization parameters | `zh/assets/cmvn_*.npy` | `en/assets/cmvn_*_en.npy` |
| Model | `zh/model/kws.kmodel` (0.95 MB) | `en/model/kws_en.kmodel` (1.64 MB) |
| How syllables are segmented | Derived directly from unit IDs (through the final) | Segmented during enrollment according to the “vowel nucleus + maximal onset principle” and written to the enrollment file; the detection side contains no language rules |
| Verification threshold | −3.0 | **−6.0** (English weak stress naturally lowers the final syllable; blindly copying −3.0 would falsely reject about 5% of genuine wakeups) |
| Length gate | Syllables ≥ 4 | Vowel nuclei ≥ 3 and phonemes ≥ 6 |
| Enrollment file directory | `enroll/zh/` | `enroll/en/` |

---

## Implementation Principles

### Overall Structure

All computation is done inside the firmware's built-in `open_kws` (Chinese) and `open_kws_en` (English) modules (C/C++); `openkws.py` wraps both into a unified interface, while the example script only handles the UI, recording, and file management.

```{mermaid}
flowchart LR
    subgraph APP["open_kws_app.py (MicroPython)"]
        UI["LVGL interface + language switching"]
        SM["state machine"]
        MIC["microphone 16 kHz mono"]
        FS["enroll/ registration file"]
    end
    FAC["openkws.py<br/>unified interface"]
    subgraph MOD["built-in modules (C/C++)"]
        ZH["open_kws<br/>59 initials and finals"]
        EN["open_kws_en<br/>42 phonemes"]
    end
    KPU[("KPU")]
    MIC -- "one block every 160 ms" --> SM --> FAC
    FAC -- "lang=zh" --> ZH
    FAC -- "lang=en" --> EN
    ZH <--> KPU
    EN <--> KPU
    FAC -- "wake-up event" --> SM <--> UI
    SM <--> FS
```

**Role of the acoustic model**: The model does not directly recognize a specific word, but converts sound into a probability sequence of 「units」.
Any word can be written as a string of units —— 「Hello Xiao Nan」 = `n i h ao x iao n an`, English "Hey Kendryte" = `HH EY K EH N D R AY T` —— Therefore, without retraining the model, it can support any word.

### Streaming Detection

```{mermaid}
flowchart TD
    A["Microphone PCM<br/>2560 samples per chunk = 160 ms"] --> B{"Energy VAD<br/>Is someone speaking?"}
    B -- "No" --> X["Skip inference, saving compute"]
    B -- "Yes" --> C["log-Mel features<br/>One frame every 10 ms, 40 dimensions"]
    C --> D["KPU inference<br/>Input features from the most recent 0.96 s"]
    D --> E["Output unit probabilities<br/>One frame every 40 ms"]
    E --> F["Calculate a CTC-forward score for each wake word"]
    F --> G{"Two-stage decision"}
    G -- "Pass" --> H["Wake event"]
    G -- "Fail" --> I["Wait for the next chunk"]
```

| Stage | Implementation Details |
| --- | --- |
| Feature extraction | 512-point FFT, 10 ms frame shift, 40-dim Mel filter with normalization — identical to model training |
| Sliding-window inference | Inference window: 96 frames (0.96 s), slides and recomputes every 160 ms; model outputs 24 frames but only the central ones are used, avoiding inaccurate edge regions |
| Scoring | CTC forward algorithm: compute the probability that "the recent sound was pronounced as this sequence of units". Allows starting from any time, normalized by unit count, so long and short words can share the same standard |
| Multiple wake words | All words share a single KPU inference; each additional word only adds one scoring pass |
| Trigger | Continuous 2 frames meet the condition to trigger; same word triggers and cools 1.5 s, avoids arousing |
| Latency | About 0.3 s (model's right side needs 80 ms + one 160 ms processing step + compute time) |

### Two-Stage Decision: Why Similar Words Can Be Distinguished

The first stage averages scores across the whole phrase, which can mask differences between similar phrases. For example, "Xiaozhi Tongxue" and "Xiaonan Tongxue" share three of their four Chinese characters, and "Hey Ken" is a prefix of "Hey Kendryte". Before triggering, a second stage checks **each syllable**: it aligns the enrolled units to the last 1.6–2.0 seconds of audio, averages their scores within each syllable, and uses the **lowest syllable score**.

```{mermaid}
flowchart LR
    S["Stage 1<br/>Whole-word score > threshold<br/>and 2 consecutive frames"] --> V["Forced alignment<br/>Align the registered units<br/>one by one with the most recent audio"]
    V --> W["Score by syllable group<br/>Take the weakest syllable"]
    W --> T{"Is the weakest syllable<br/>good enough?"}
    T -- "Good enough" --> Y["Wake"]
    T -- "Not good enough" --> N["Block"]
```

- When the word is actually spoken, every syllable's score is close to 0 (log probability).
- For a similar word that differs by one syllable, that syllable's score will be significantly lower, so it gets blocked.
- Decision rule: `Lowest syllable score + α × (whole-word score − threshold) > verification threshold + δ`.
  - The verification threshold is −3.0 in Chinese and −6.0 in English; α and δ are determined by the sensitivity level.
  - The more the whole-word score exceeds the threshold, the looser the requirement on the weakest syllable, reducing missed wakes of the true word.
  - During enrollment, multiple possible unit sequences are decoded; during verification, the best-performing one is used, avoiding false misses caused by an inaccurate decode on some syllable.

### Enrollment: Learning a Word from 3 Recordings

```{mermaid}
flowchart TD
    R["Press the key to start recording<br/>Pause for 0.8 s after speaking to end automatically"] --> TR["Endpoint detection<br/>Extract speech based on energy, leaving 200 ms before and after"]
    TR --> QC{"Quality check<br/>Duration / Volume / Clipping / SNR"}
    QC -- "Failed" --> R
    QC -- "Passed" --> DEC["Beam search decoding<br/>Obtain several most likely unit sequences"]
    DEC --> MORE{"3 recordings completed?"}
    MORE -- "No" --> R
    MORE -- "Yes" --> MG["Combine the results of 3 recordings<br/>Keep the top 8 sequences and weight them"]
    MG --> LEN["Length gate + syllable segmentation"]
    LEN --> CAL["Calibrate this word's threshold"]
    CAL --> SIM{"With enrolled words<br/>Bidirectional similarity check"}
    SIM -- "Too similar" --> F["Prompt to choose another word"]
    SIM -- "Distinguishable" --> OK["Save kw_n.json<br/>Add to detection immediately"]
```

- **Recording and quality check**:
  - Continuously estimate ambient noise during idle; recording begins once the volume remains clearly above the noise floor for 0.32 s, and ends when it returns to near the noise floor after about 0.8 s.
  - SNR = speech energy ÷ ambient noise; both have the microphone's DC offset removed first.
  - If excessive clipping occurs, microphone gain is automatically reduced and saved; the same gain is used for both enrollment and detection.
- **Threshold calibration**: each word's threshold is computed individually; no single fixed value is used.
  - **Positive**: Using the sequences obtained from the recording of the 2 of these, to score the remaining segments, rotate three times (with a single method), which represents the score of "the word is actually said."
  - **Negatives**: split each recording into 3 segments, shuffle and reassemble them. Voice and phonemes are the same but the order is wrong, representing scores for "sounds similar but isn't".
  - **threshold**: Take the position between the two, closer to the negative case, i.e. `0.38 x Positive Mean + 0.62 x Negative Average`。
- **Two-way similarity check**: uses the current sensitivity level's two-stage rules with margin.
  - **Forward**: will the already-enrolled word trigger on the new recording?
  - **Backward**: will the new word trigger on the already-enrolled word's saved recording?
- **Additional checks**: at least 4 Chinese syllables, at least 3 English vowel nuclei and 6 phonemes, and even the worst recording exceeds the threshold.

### Application Flow

```{mermaid}
stateDiagram-v2
    state "Idle" as IDLE
    state "Ready to Enroll" as READY
    state "Recording" as RECORDING
    state "Computing" as COMPUTING
    state "Detecting" as DETECTING
    [*] --> IDLE: Start, load enroll/ for the current language
    IDLE --> READY: Enroll new word
    READY --> RECORDING: Record segment N
    RECORDING --> READY: Automatically ends when finished, clip and quality check
    READY --> COMPUTING: All 3 segments pass
    COMPUTING --> IDLE: Save successfully or show failure
    READY --> IDLE: Cancel enrollment
    RECORDING --> IDLE: Cancel enrollment
    COMPUTING --> IDLE: Cancel enrollment
    IDLE --> DETECTING: Start detection
    DETECTING --> IDLE: Stop detection
    IDLE --> IDLE: Switch language (free the old model and load the new model)
```

- **Single-threaded main loop**: each round fetches one audio chunk, processes it according to the current state, then refreshes the LVGL UI and reads the touch input; button callbacks only record actions, actual work runs in the main loop.
- **Enrollment computation in steps**: threshold calibration and similarity check proceed step by step; UI is refreshed and progress is shown between steps, so the interface stays responsive during computation.
- **Errors don't exit**: if the model or a file fails, the reason is shown and the current enrollment or detection is cancelled; the app remains usable.

---

## Development Interface

`openkws.py` wraps two native modules into a unified interface, **with Chinese and English differing only by one parameter**:

```python
import openkws

print(openkws.available())            # ('zh', 'en') — languages actually available in the firmware

eng = openkws.Engine("en", "/sdcard/examples/31-OPEN-KWS/")
eng.add_keyword(rec)                  # rec is the enrollment result dict
eng.set_tier(1)                       # Sensitivity tier (the calibrated value for this language)

# Microphone: 16 kHz, mono, 16 bit, 2560 samples per chunk (openkws.CHUNK)
for kw_id, score, th, start_ms, end_ms, weakest in eng.push(pcm):
    print("wake:", kw_id)             # Connect your own action here

eng.close()                           # Release the model before switching languages
eng = openkws.Engine("zh", ROOT)
```

Common interfaces:

| Interface | Function |
| --- | --- |
| `openkws.available()` | Tuple of languages available in the firmware |
| `openkws.PROFILES[lang]` | Constants for the language, including resource paths, verification thresholds, and sensitivity tiers |
| `Engine(lang, root)` | Load the model, frontend parameters, and unit table for the language; English also injects the language pack |
| `close()` | Release the model and KPU memory; must be called before switching languages |
| `push(pcm)` | Feed in one chunk of audio and return `(kw_id, score, threshold, start_ms, end_ms, weakest_syllable)`; `weakest_syllable` is always `None` for Chinese |
| `add_keyword / set_keywords / clear_keywords / keywords` | Manage wake words |
| `accepts(rec)` | Whether this enrollment record belongs to the current language (to prevent Chinese and English records from being mixed; see below) |
| `set_tier(i)` / `tier_bias(i)` | Apply sensitivity according to the language profile |
| `unit_text(rec)` | Render the primary hypothesis as readable symbols; English adds `\|` for each syllable |
| `enroll_begin / enroll_add / enroll_step / enroll_result / enroll_end` | Enrollment process |
| `enroll_confusion()` / `probe(rec, pcm)` | Similarity check during enrollment |
| `openkws.verify_threshold(rec)` / `openkws.syllables(rec)` | Read records of the two schemas |
| `openkws.level(pcm)` / `openkws.trim(pcm, lang)` | Volume/peak level and voice segment trimming |

When using the native modules directly, `eng.mod` is either `open_kws` or `open_kws_en`; both have the same 26 method names. For the complete enrollment and UI process, refer to `open_kws_app.py`.

```{note}
**`openkws.py` is in the same directory as the example program, so that directory must be added to `sys.path` before importing**: the IDE runs the script by **feeding it to the REPL's stdin** (you will see `File "<stdin>"` in the error),
so MicroPython has no "script directory" that it can automatically add to the search path. Directly using `import openkws` will result in `ImportError: no module named 'openkws'`.
```

`open_kws_app.py` does this at the very top of the file. Do the same when writing your own script that calls `openkws`:

```python
import sys
ROOT = "/sdcard/examples/31-OPEN-KWS/"
if ROOT[:-1] not in sys.path:
    sys.path.insert(0, ROOT[:-1])
import openkws
```

```{warning}
**Enrollment records cannot be mixed.** All English phoneme IDs fall within the valid range of the 59 Chinese classes, so feeding an English record to the Chinese engine **will not raise an error; it will silently calculate the wrong result**.
`accepts()` validates the record using `lang` / `units_sha1` / `n_units`. The application skips files that do not belong to the current language when loading. The two languages are also stored in separate directories (`enroll/zh/` and `enroll/en/`).
```

### UI Internationalization

The UI text is centralized in the `TEXT` dictionary at the top of `open_kws_app.py`, with two sets organized by language and **identical keys**:

```python
TEXT = {
    "zh": {"new": "注册新词", "detect": "开始检测", ...,
           "reason": {...}, "err": {...}},
    "en": {"new": "New word", "detect": "Start detect", ...,
           "reason": {...}, "err": {...}},
}
```

All text is accessed through `self.t("key")`, which performs a lookup based on the current language. When switching languages, `open_language()` **rebuilds the entire screen** (`build_ui()`), so static text that is “determined at creation time,” such as titles and sensitivity level names, is switched along with everything else. There is no need to maintain a separate reference for each control.

| Subtable | Purpose |
| --- | --- |
| Top-level keys | UI text such as buttons, titles, status messages, and error messages |
| `reason` | Translates recording quality reasons returned by the native module (`too short`, `clipped`…) into human-readable text |
| `err` | Translates registration errors returned by the native module (`wake word too short`…) into human-readable text |

`reason` / `err` cover **all** strings returned by the two native modules, so English source text will never appear unexpectedly in the Chinese UI.

**Parts that are not translated**: Serial-port `print()` debugging logs are always in English (they are intended for developers, making them easier to search for and paste into issues); the **Chinese** / **English** language buttons are conventionally written in their respective languages.

**Adding a language**: Add a set of text entries with the same keys to `TEXT`, add a language profile to `openkws.PROFILES` (model/resource paths, validation thresholds, sensitivity levels), and then register it in `openkws.LANGS` and `LANG_LABEL`; no other changes are needed in the rest of `open_kws_app.py`.

### Enrollment Result File

Each wake word has one `kw_<n>.json`. The two languages each retain their native schema (so the files are always readable by their respective modules); the English format is consistent with the PC tool `enroll_cli.py`, **so you can enroll them on a computer and then copy them to the board's `enroll/en/`**.

```text
// Chinese enroll/zh/kw_0.json
{ "kw_id": "kw_0", "lang": "zh", "units_sha1": "...", "n_units": 59,
  "hypotheses": [{"units": [21,38,25,31], "weight": 0.195}],
  "threshold": -3.1259, "verify_threshold": -3.0,
  "cooldown_ms": 1500, "confirm_frames": 2 }

// English enroll/en/kw_0.json
{ "kw_id": "kw_0", "lang": "en", "units_sha1": "ae006c197917", "n_units": 42,
  "hypotheses": [{"units": [18,15,22,13,25,11,30,8,33], "weight": 0.196}],
  "threshold": -2.3293, "cooldown_ms": 1500, "confirm_frames": 2,
  "verify": {"units": [18,15,22,13,25,11,30,8,33],
             "syllables": [2,3,4], "aggregate": "min", "threshold": -6.0},
  "tail": {"enabled": false, "w": 4, "theta_spike": 0.5} }
```

| Field | Description |
| --- | --- |
| `lang` / `units_sha1` / `n_units` | Records which language it belongs to; validated at load time to prevent Chinese and English entries from being mixed up |
| `hypotheses` | Unit sequences decoded during enrollment (the numbers correspond to line indices in `units.txt` / `units_en.txt`) and their weights |
| `threshold` | First-stage threshold, calibrated individually for each word |
| `verify_threshold` / `verify` | Second-stage base threshold; English additionally includes syllable segmentation results |
| `cooldown_ms` / `confirm_frames` | Trigger cooldown time, consecutive confirmation frame count |

---

## File Description

```text
31-OPEN-KWS/
├── open_kws_app.py         Sample program: LVGL UI, state machine, recording, language switching, enrollment file management
├── openkws.py              Unified Chinese and English interface (language profiles + event/log normalization)
│
├── zh/                     ── All Chinese materials ──
│   ├── units.txt           59 initial and final units
│   ├── assets/             Front-end parameters: window512 / mel_fb / cmvn_mean / cmvn_std
│   └── model/kws.kmodel    Model: 40×96 features → 24 frames × 59 classes (0.95 MB)
│
├── en/                     ── All English materials ──
│   ├── units_en.txt        42 ARPAbet units
│   ├── assets/             Front-end parameters: window512 / mel_fb / cmvn_*_en
│   │                       + langpack_en.json (enrollment language pack)
│   └── model/kws_en.kmodel Model: 40×96 features → 24 frames × 42 classes (1.64 MB)
│
├── enroll/                 Generated at runtime, separated by language
│   ├── zh/                 Chinese kw_<n>.json and recording kw_<n>_clip_<k>.wav
│   └── en/                 English, same as above
└── settings.json           Generated at runtime: microphone volume, last language used
```

The `zh/` and `en/` structures correspond one-to-one and are independently self-contained (unit list + front-end parameters + model), with no dependency on each other — when the Kconfig switch for a language is disabled, the entire subdirectory, together with its `enroll/<lang>/`, is excluded from the image.

```{warning}
The parameters in `assets/` must match the model in the same directory. **Do not modify or mix them across languages**: `window512.npy` and `mel_fb.npy` are byte-for-byte identical on both sides, but the CMVN parameters differ, and mixing them will make all outputs incorrect.
```

The modules are controlled by menuconfig's `CanMV Micropython Components Configurations`: `ENABLE_MODULE_OPEN_KWS` (Chinese) and `ENABLE_MODULE_OPEN_KWS_EN` (English), both enabled by default.
When one of them is disabled, the corresponding model and resources are removed from the image, and the button for that language does not appear in the UI; if both are disabled, this example is not included.

The English model uses DS-CNN + 39 ARPAbet phoneme CTC, undergoes domain adaptation using actual K230 samples, and is compiled with nncase 2.11.0 into a uint8 quantized kmodel; measured results are shown in the figures given in the "Differences between Chinese and English" and "Sensitivity" sections.
The firmware implementations are located in `src/canmv/port/3rd-party/open_kws/` and `open_kws_en/`, respectively.

## Test

```text
# Run in the IDE, or execute in the serial REPL
/sdcard/examples/31-OPEN-KWS/test_openkws.py
```

Actually invoke the interface on the board. **No screen, touch, or microphone is needed**; all signals are synthesized; **the registration directory is not written**, so your registered words will not be affected after the run.
28 test cases (each language is run once), with the results printed to the serial port. The last line is either `ALL PASSED` or `FAILED` followed by the list of failures.

The test cases cover only places where **silent errors can occur** — loading a model or normalization parameters for a different language, loading registrations from a different set of unit tables, and failing to return the model to the KPU when switching languages: once these break, the system still appears normal, but produces garbage results.
Bound argument validation, setters that merely echo back values, and debug views that are never called are not included: if they break, an error is raised immediately.

| Group | Per language | What is tested |
| --- | --- | --- |
| Engine | 1 | Loading, self-description, **three consecutive release-and-rebuild cycles** (the core of language switching) |
| Cross-language | 2 | A model/resources from another language are rejected; foreign registrations are rejected while existing registrations remain usable |
| Wake words | 2 | Adding, deleting, and replacing words and the upper limit; 8 types of invalid records are combined into one case; syllables are re-derived when grouping does not match |
| Streaming | 3 | Six-field events and clocks, **VAD gating**, and no false wake-ups from noise |
| Registration | 4 | The state machine runs to completion; the endpoint must be a record or one of the 7 known errors |
| English rules | 1 (English only) | Syllable segmentation and `\|` rendering |

There are also 3 module-level test cases that run only once: the interface and constants, audio utilities, and reading the two record formats.

```{note}
**It checks interface behavior, not numerical correctness.** No reference values are compared throughout — if numerical errors occur in algorithms such as front-end processing, sliding windows, or scoring (for example, mixed-up CMVN parameters or an incorrect FFT), interface behavior will still appear normal, and this test will still PASS.
Actual wake-up rates cannot be tested either, as that requires a microphone and a human voice. For now, the correctness of algorithm changes can only be determined from actual wake-up performance.
```

## Tunable Parameters

All tunable parameters are gathered in the "Configurable Parameters" section at the beginning of `open_kws_app.py`, grouped by purpose. Modify one place to take effect.

**Language and Screen**

| Parameter | Default | Description |
| --- | --- | --- |
| `LANG_DEFAULT` | `"zh"` | Language on first startup (the previous selection is remembered thereafter) |
| `DISPLAY_MODE` | `"VIRT"` | Display mode: `"VIRT"` / `"LCD"` / `"HDMI"` / `"AUTO"` |
| `DISPLAY_SIZE` | None | Specify resolution, e.g. `(480, 800)`; None for auto-select or default resolution; use it to specify the target screen when there are multiple LCDs |
| `TOUCH_ROTATE` | None | LCD touch rotation (set when screen and touch orientation are inconsistent) |
| `VIRT_SIZE` | (800, 480) | Resolution of the IDE virtual screen |
| `UI_MAX` | (1280, 720) | Maximum UI resolution; larger screens display centered |

**Audio**

| Parameter | Default | Description |
| --- | --- | --- |
| `MIC_VOLUME` | 100 | Initial microphone volume |
| `AUTO_MIC_GAIN` | True | Automatically lower microphone volume when recording clips and save |
| `MIC_VOLUME_STEP` / `MIC_VOLUME_MIN` | 10 / 40 | Step and lower limit for automatic volume reduction |
| `WAKE_SOUND` | `"chime"` | Wake-up prompt sound: `"chime"` built-in prompt / 16 kHz mono wav path / None to disable |
| `SPEAKER_VOLUME` | 85 | Prompt sound volume |

**Enrollment and Recording**

| Parameter | Default | Description |
| --- | --- | --- |
| `N_CLIPS` | 3 | Number of enrollment recordings per word |
| `REC_END_SILENCE` / `REC_MAX_CHUNKS` / `REC_WAIT_CHUNKS` | 5 / 25 / 44 | Recording auto-end: silence duration after speech (0.8 s), max recording (4 s), wait-for-speech timeout (7 s), unit is one block of 160 ms |
| `REC_ONSET_CHUNKS` / `REC_MIN_VOICED` | 2 / 4 | Speech onset requires 0.32 s continuously; recording does not end before 0.64 s of speech is captured |
| `SPEECH_RATIO` / `SPEECH_ABS` | 2.5 / 0.03 | Volume considered as speech: multiple above noise floor, or above absolute volume |
| `SAVE_CLIPS` | True | Save enrollment recordings; when disabled, no reverse similarity check is performed |
| `CONFUSION_MARGIN` / `VERIFY_CONFUSION_MARGIN` | −0.15 / −0.5 | Margin for enrollment similarity check, smaller is stricter |

**Interface**

| Parameter | Default | Description |
| --- | --- | --- |
| `WAKE_SHOW_MS` | 1500 | Wake-up prompt display duration (ms) |
| `CONFIRM_MS` | 5000 | Validity period of the secondary confirmation for deletion/clearing (ms) |
| `CHART_MIN` / `CHART_MAX` | −8.0 / 2.0 | Score curve vertical-axis range (score − threshold) |

Recording quality thresholds are at the top of `openkws.py` and are shared by Chinese and English: `MIN_SNR_DB` 3.0 (reject if below this), `WARN_SNR_DB` 10.0 (accept if below this but indicate a noisy environment), `CLIP_RATIO_MAX` 0.005 (maximum clipping ratio).
Values such as sensitivity tiers, verification thresholds, models, and resource paths that vary **by language** are in `PROFILES` in the same file. UI colors, fonts, etc. are also in the configuration section and can be adjusted as needed.

## Usage Suggestions

- **Keep the enrollment environment as consistent as possible with the usage environment**: same microphone, similar distance and volume.
- **Choose words**: For Chinese, more than 4 characters; for English, more than 3 syllables, preferably a combination of two words ("Hey Kendryte"); avoid everyday catchphrases, with obvious pronunciation differences between words.
- **Easily confused sounds**: words distinguished only by sounds that the model itself easily confuses (Chinese lan/nan, in/ing, ai/an; English unstressed syllables) are hard to distinguish even with two passes; recommended to avoid.
- **Adjust sensitivity**: if missed wake-ups are frequent, switch to "Sensitive"; if false wake-ups are frequent, switch to "Conservative".
- **Known limitations of English**: the model's K230 adaptation data likely comes from the same speaker, while performance with other accents remains to be verified; false wake-ups caused by Chinese speech are approximately 2 times those caused by English speech; it is recommended to use Conservative when someone speaks Chinese in the environment.
- **Backup**: re-flashing firmware will clear `enroll/`; back up any wake words you want to keep.
