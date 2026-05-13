#!/bin/bash
# Paste this entire file into the IBM Skills Network lab terminal,
# inside your cloned final_project directory.

set -e

mkdir -p EmotionDetection templates

cat > EmotionDetection/__init__.py <<'PYEOF'
"""EmotionDetection package - exposes emotion_detector for the Flask app."""
from .emotion_detection import emotion_detector
PYEOF

cat > EmotionDetection/emotion_detection.py <<'PYEOF'
"""Emotion detection module using Watson NLP EmotionPredict service."""
import json
import requests


def emotion_detector(text_to_analyze):
    """Send text to Watson NLP and return the five emotion scores plus the dominant emotion."""
    url = ('https://sn-watson-emotion.labs.skills.network/v1/'
           'watson.runtime.nlp.v1/NlpService/EmotionPredict')
    headers = {"grpc-metadata-mm-model-id": "emotion_aggregated-workflow_lang_en_stock"}
    payload = {"raw_document": {"text": text_to_analyze}}

    response = requests.post(url, json=payload, headers=headers, timeout=30)

    if response.status_code == 400:
        return {
            'anger': None,
            'disgust': None,
            'fear': None,
            'joy': None,
            'sadness': None,
            'dominant_emotion': None
        }

    formatted_response = json.loads(response.text)
    emotions = formatted_response['emotionPredictions'][0]['emotion']

    anger = emotions['anger']
    disgust = emotions['disgust']
    fear = emotions['fear']
    joy = emotions['joy']
    sadness = emotions['sadness']

    dominant_emotion = max(
        {'anger': anger, 'disgust': disgust, 'fear': fear,
         'joy': joy, 'sadness': sadness}.items(),
        key=lambda item: item[1]
    )[0]

    return {
        'anger': anger,
        'disgust': disgust,
        'fear': fear,
        'joy': joy,
        'sadness': sadness,
        'dominant_emotion': dominant_emotion
    }
PYEOF

cat > server.py <<'PYEOF'
"""Flask server that exposes the emotion detector as a web endpoint."""
from flask import Flask, render_template, request
from EmotionDetection.emotion_detection import emotion_detector

app = Flask("Emotion Detector")


@app.route("/emotionDetector")
def emot_detector():
    """Run emotion detection on the text supplied via the query string."""
    text_to_analyze = request.args.get('textToAnalyze')
    response = emotion_detector(text_to_analyze)

    if response['dominant_emotion'] is None:
        return "Invalid text! Please try again."

    return (
        f"For the given statement, the system response is "
        f"'anger': {response['anger']}, "
        f"'disgust': {response['disgust']}, "
        f"'fear': {response['fear']}, "
        f"'joy': {response['joy']} and "
        f"'sadness': {response['sadness']}. "
        f"The dominant emotion is {response['dominant_emotion']}."
    )


@app.route("/")
def render_index_page():
    """Render the landing page."""
    return render_template('index.html')


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
PYEOF

cat > test_emotion_detection.py <<'PYEOF'
"""Unit tests for the emotion_detector function."""
import unittest
from EmotionDetection.emotion_detection import emotion_detector


class TestEmotionDetector(unittest.TestCase):
    """Verify the dominant emotion for each canonical statement."""

    def test_joy(self):
        result = emotion_detector('I am glad this happened')
        self.assertEqual(result['dominant_emotion'], 'joy')

    def test_anger(self):
        result = emotion_detector('I am really mad about this')
        self.assertEqual(result['dominant_emotion'], 'anger')

    def test_disgust(self):
        result = emotion_detector('I feel disgusted just hearing about this')
        self.assertEqual(result['dominant_emotion'], 'disgust')

    def test_sadness(self):
        result = emotion_detector('I am so sad about this')
        self.assertEqual(result['dominant_emotion'], 'sadness')

    def test_fear(self):
        result = emotion_detector('I am really afraid that this will happen')
        self.assertEqual(result['dominant_emotion'], 'fear')


if __name__ == '__main__':
    unittest.main()
PYEOF

cat > templates/index.html <<'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Emotion Detector</title>
    <script src="https://code.jquery.com/jquery-3.4.1.min.js"></script>
    <script>
        function RunSentimentAnalysis() {
            var textToAnalyze = document.getElementById("textToAnalyze").value;
            $.ajax({
                url: "/emotionDetector?textToAnalyze=" + encodeURIComponent(textToAnalyze),
                type: "GET",
                success: function(response) {
                    document.getElementById("system_response").innerHTML = response;
                },
                error: function() {
                    document.getElementById("system_response").innerHTML = "Request failed.";
                }
            });
        }
    </script>
</head>
<body style="font-family: Arial, sans-serif; padding: 40px;">
    <h1 style="color: #FF61C7;">Emotion Detector</h1>
    <br><br>
    <textarea id="textToAnalyze" rows="4" cols="60"></textarea>
    <br><br>
    <button onclick="RunSentimentAnalysis()">Run Sentiment Analysis</button>
    <br><br>
    <div id="system_response"></div>
</body>
</html>
HTMLEOF

cat > README.md <<'MDEOF'
# Final Project - Emotion Detector

AI-based web application built with Watson NLP EmotionPredict and Flask.

## Structure
- EmotionDetection/  package with the detector
- server.py          Flask server
- test_emotion_detection.py  unit tests
- templates/index.html       UI

## Run
python3.11 server.py
MDEOF

echo "All files created."
ls -R
