uv run jupyter lab \
  --ip=127.0.0.1 \
  --port=8888

echo "Open http://127.0.0.1:8888 in your browser"
echo "Remote access jupyter: ssh -L 8888:127.0.0.1:8888 user@your-server"
