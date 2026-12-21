---
name: ai-douyin-explain-video
agent_created: true
description: Generate ready-to-upload Douyin/TikTok vertical explain videos from a narration script, using edge-tts for Chinese voiceover, ImageGen for visuals, and ffmpeg zoompan/subtitles for final composition.
---

# AI 抖音竖屏解说视频生成 Skill

## Overview

This skill turns a structured Chinese narration script into a 1080×1920 vertical explain video suitable for Douyin. It produces:

- Sentence-by-sentence TTS audio (edge-tts, Microsoft voices)
- An `.ass` subtitle file timed to the audio
- Ken-Burns-style motion over AI-generated images
- A final `.mp4` with subtitles burned in

Use this skill when the user asks for "make me a Douyin video", "AI 解说视频", "生成可上传抖音的视频", or similar direct-video requests.

## Workflow

### Step 1: Prepare the narration.json storyboard

Create `narration.json` in the working folder. Each object needs:

- `id`: 1-based scene number
- `text`: one sentence of narration (will be shown as one subtitle caption)
- `image_prompt`: prompt for ImageGen; should be vertical 9:16 style and contain NO text

Example:

```json
[
  {
    "id": 1,
    "text": "你有没有过这种经历……",
    "image_prompt": "写实摄影风格：办公室年轻人紧张流汗，竖版构图，不出现任何文字"
  }
]
```

### Step 2: Install dependencies

Voice synthesis sends narration to an online service. Use only content cleared for transmission. After approval, activate a Python venv and install:

```bash
python -m pip install edge-tts imageio-ffmpeg
```

`imageio-ffmpeg` provides the `ffmpeg` binary on Windows; macOS/Linux users need `ffmpeg` installed separately.

### Step 3: Generate voiceover + timeline

Run `scripts/edge_tts_voice.py` in the folder containing `narration.json`.

It outputs:
- `voice_{id}.mp3` for each sentence
- `timeline.json` with `start`, `dur`, `end`, `text` for every sentence

### Step 4: Generate images

Use ImageGen for each `image_prompt`. Save each generated image under `img{id}/` (or any `img*` folder). The compose script will look up images by keyword fragments.

### Step 5: Compose the final video

Run `scripts/ffmpeg_compose.py` in the same folder. It outputs `douyin_video_final.mp4`.

## Critical Notes

- **Compliance**: China's AI content labeling rules and Douyin's "AI generated" declaration should be respected. Advise the user to re-record the voiceover themselves for original content and to declare AI assistance honestly.
- **No BGM**: The generated video has no background music. Tell the user to add trending Douyin music in the app before publishing.
- **Watermark**: AI-generated images may contain a platform watermark. Retain required markings and use only assets cleared for publication.
- **Medical/legal topics**: Verify factual accuracy; add a disclaimer that the video is for popular science only and not medical/legal advice.

## Resources

- `scripts/edge_tts_voice.py` — generate sentence-level Chinese TTS and timeline
- `scripts/ffmpeg_compose.py` — compose images, audio, zoompan and subtitles
- `references/narration_schema.md` — full schema and best practices for the narration storyboard
