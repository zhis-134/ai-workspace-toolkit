# narration.json schema and best practices

## Schema

```json
[
  {
    "id": 1,
    "text": "一句解说文案",
    "image_prompt": "给 ImageGen 的英文或中文提示词"
  }
]
```

- `id`: 必须连续从 1 开始
- `text`: 单句长度控制在 8-25 秒（约 35-100 个汉字），方便字幕阅读和画面切换
- `image_prompt`: 描述要具体，避免文字（AI 图片里的文字常乱码）；明确“竖版构图/vertical 9:16 composition”

## Best practices

1. Hook first 3 seconds: sentence 1 must pose a question, state a shocking fact, or show strong emotion.
2. One image per sentence: the video cuts on every narration sentence; this mimics popular Douyin explain accounts.
3. Avoid text in images: if labels are needed, burn them in with ffmpeg drawtext later.
4. Total duration: aim for 45-90 seconds. Short videos improve completion rate; very short videos reduce ad-monetization eligibility.
5. Subtitle chunks: long sentences are automatically split by the composer, but keep each clause meaningful.
