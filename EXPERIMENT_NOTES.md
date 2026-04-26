# AlphaRTC Experiment Notes

Current defaults:

- Single-machine test first
- Receiver listens on `0.0.0.0:8000`
- Sender connects to `127.0.0.1:8000`
- Video only
- `640x360`, `30fps`, `yuv420p`

Files:

- `sender_static.json`
- `receiver_static.json`
- `sender_dynamic.json`
- `receiver_dynamic.json`

For dual-machine testing:

- Keep receiver `listening_ip` as `0.0.0.0`
- Change sender `send_to_ip` from `127.0.0.1` to the receiver machine's real LAN IP

Expected input files:

- `static.yuv`
- `dynamic.yuv`

Output files:

- `outputs/out_static.yuv`
- `outputs/out_dynamic.yuv`

Logs:

- `logs/sender_static.log`
- `logs/receiver_static.log`
- `logs/sender_dynamic.log`
- `logs/receiver_dynamic.log`
