# Final Project — Emotion Detector

AI-based web application built with Watson NLP's EmotionPredict service and Flask.

## Project Structure

```
final_project/
├── EmotionDetection/
│   ├── __init__.py
│   └── emotion_detection.py
├── templates/
│   └── index.html
├── server.py
├── test_emotion_detection.py
└── README.md
```

## Tasks Completed

1. Clone the project repository
2. Emotion detection application using Watson NLP
3. Output formatted with five emotion scores plus the dominant emotion
4. Packaged as `EmotionDetection`
5. Unit tests in `test_emotion_detection.py`
6. Flask web deployment via `server.py`
7. Error handling for status code 400 (blank input returns `None` values)
8. Static code analysis with pylint (10/10)

## Run Locally

```bash
python server.py
```

Open http://localhost:5000 in a browser.
