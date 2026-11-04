#!/usr/bin/env python3
"""Tiny obs-websocket v5 client (localhost, no auth). Usage: obs_ws.py <RequestType> [json requestData]; prints the JSON responseData."""
import json, sys, uuid, websocket
def call(req, data=None, timeout=3):
    ws = websocket.create_connection("ws://127.0.0.1:4455", timeout=timeout)
    try:
        json.loads(ws.recv())                                   # op 0 Hello
        ws.send(json.dumps({"op": 1, "d": {"rpcVersion": 1}}))  # Identify
        json.loads(ws.recv())                                   # op 2 Identified
        rid = uuid.uuid4().hex
        ws.send(json.dumps({"op": 6, "d": {"requestType": req, "requestId": rid, "requestData": data or {}}}))
        while True:
            m = json.loads(ws.recv())
            if m.get("op") == 7 and m["d"].get("requestId") == rid:
                st = m["d"]["requestStatus"]
                if not st.get("result"): raise RuntimeError(st.get("comment") or str(st.get("code")))
                return m["d"].get("responseData") or {}
    finally:
        ws.close()
if __name__ == "__main__":
    try:
        print(json.dumps(call(sys.argv[1], json.loads(sys.argv[2]) if len(sys.argv) > 2 else None)))
    except Exception as e:
        print(json.dumps({"error": str(e)})); sys.exit(1)
