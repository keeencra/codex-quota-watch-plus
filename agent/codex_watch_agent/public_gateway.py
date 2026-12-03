"""Small authenticated entry point for an HTTPS tunnel.

Run on loopback port 8788. Keep the existing LAN agent on 8787; the tunnel
must point here, rather than exposing diagnostics and raw usage endpoints.
"""
from typing import Annotated
import asyncio
import json
import re
import socket
from pathlib import Path

import httpx
import uvicorn
from fastapi import Depends, FastAPI, HTTPException, Query, Request
from fastapi.responses import JSONResponse

from .main import lifespan, require_token, settings
from .models import safe_error_summary
from .task_events import save_bark_config, TaskEventStore
from .task_dashboard import task_dashboard
from .approvals import ApprovalStore, ApprovalConflict
from .needs_you import build_needs_you_snapshot, write_needs_you_snapshot


app = FastAPI(lifespan=lifespan, docs_url=None, redoc_url=None, openapi_url=None)


@app.middleware("http")
async def prevent_caching(request, call_next):
    response = await call_next(request)
    response.headers["Cache-Control"] = "no-store"
    response.headers["X-Content-Type-Options"] = "nosniff"
    return response


@app.get("/health")
async def health():
    return {"ok": True}


MONITOR_SOCKET = Path.home() / 'Library/Application Support/CodexQuotaWatch/monitor/status.sock'


@app.get('/mac-status', dependencies=[Depends(require_token)])
def mac_status():
    # The Mac app serves a single anonymous reading and closes the stream.
    try:
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as channel:
            channel.settimeout(3)
            channel.connect(str(MONITOR_SOCKET))
            with channel.makefile('rb') as stream:
                return json.loads(stream.read(16384))
    except (OSError, ValueError):
        raise HTTPException(status_code=503, detail="Mac monitor unavailable") from None


def approval_view(row):
    return {key: row[key] for key in ('id', 'nonce', 'fingerprint', 'project', 'tool', 'details', 'expires', 'status', 'decision')}


@app.get('/approvals', dependencies=[Depends(require_token)])
def approvals():
    store = ApprovalStore()
    return {'enabled': store.enabled(), 'requests': [approval_view(row) for row in store.pending()]}


@app.get('/tasks', dependencies=[Depends(require_token)])
def tasks():
    dashboard = task_dashboard(TaskEventStore())
    try:
        approvals = ApprovalStore().pending()
    except Exception:
        # A damaged approval database must not hide the task inbox.
        approvals = []
    dashboard['needs_you'] = build_needs_you_snapshot(
        dashboard.get('tasks', []),
        approvals,
    )
    try:
        write_needs_you_snapshot(dashboard['needs_you'])
    except OSError:
        # Status display must remain available even if the local cache is unwritable.
        pass
    return dashboard


@app.get('/tasks/{thread_id}/replies', dependencies=[Depends(require_token)])
async def task_replies(thread_id: str, request: Request):
    from .conversation import read_replies, ConversationMissing, ConversationUnavailable
    if request.headers.get('origin'):
        raise HTTPException(status_code=403, detail='Native client required')
    try:
        return await read_replies(thread_id)
    except ConversationMissing:
        raise HTTPException(status_code=404, detail='Chat unavailable') from None
    except ConversationUnavailable:
        raise HTTPException(status_code=503, detail='Chat replies unavailable') from None


@app.get('/tasks/{thread_id}/turns/{turn_id}/review', dependencies=[Depends(require_token)])
async def turn_review(thread_id: str, turn_id: str, request: Request):
    from .turn_review import read_review
    from .conversation import ConversationMissing, ConversationUnavailable
    if request.headers.get('origin'):
        raise HTTPException(status_code=403, detail='Native client required')
    try:
        return await read_review(thread_id, turn_id)
    except ConversationMissing:
        raise HTTPException(status_code=404, detail='Turn unavailable') from None
    except ConversationUnavailable:
        raise HTTPException(status_code=503, detail='Review unavailable') from None


@app.post('/tasks/{thread_id}/messages', dependencies=[Depends(require_token)])
async def send_task_message(thread_id: str, request: Request):
    from .conversation import ConversationMissing, ConversationUnavailable
    from .conversation_send import submit_message, MessageConflict, InvalidMessage
    if request.headers.get('origin'):
        raise HTTPException(status_code=403, detail='Native client required')
    body = bytearray()
    async for chunk in request.stream():
        body.extend(chunk)
        if len(body) > 16000:
            raise HTTPException(status_code=413, detail='Message too large')
    try:
        payload = json.loads(body)
        if not isinstance(payload, dict) or set(payload) != {'request_id', 'text'}:
            raise InvalidMessage()
        return await submit_message(thread_id, payload['request_id'], payload['text'])
    except (ValueError, InvalidMessage):
        raise HTTPException(status_code=400, detail='Invalid message') from None
    except MessageConflict:
        raise HTTPException(status_code=409, detail='Request identifier already used') from None
    except ConversationMissing:
        raise HTTPException(status_code=404, detail='Chat unavailable') from None
    except ConversationUnavailable:
        raise HTTPException(status_code=503, detail='Desktop conversation unavailable') from None


@app.get('/tasks/{thread_id}/messages/{request_id}', dependencies=[Depends(require_token)])
async def task_message_status(thread_id: str, request_id: str, request: Request):
    from .conversation import ConversationMissing, ConversationUnavailable
    from .conversation_send import message_status, InvalidMessage
    if request.headers.get('origin'):
        raise HTTPException(status_code=403, detail='Native client required')
    try:
        return await message_status(thread_id, request_id)
    except InvalidMessage:
        raise HTTPException(status_code=400, detail='Invalid request identifier') from None
    except ConversationMissing:
        raise HTTPException(status_code=404, detail='Receipt unavailable') from None
    except ConversationUnavailable:
        raise HTTPException(status_code=503, detail='Desktop conversation unavailable') from None


@app.get('/approvals/{request_id}', dependencies=[Depends(require_token)])
def approval_status(request_id: str):
    try:
        return approval_view(ApprovalStore().get(request_id))
    except ApprovalConflict:
        raise HTTPException(status_code=404, detail='Request unavailable') from None


@app.post('/approvals/{request_id}/decision', dependencies=[Depends(require_token)])
async def decide_approval(request_id: str, request: Request):
    # Native clients only. Approval details and capabilities are never sent to Bark.
    if request.headers.get('origin'):
        raise HTTPException(status_code=403, detail='Native client required')
    body = bytearray()
    async for chunk in request.stream():
        body.extend(chunk)
        if len(body) > 2048:
            raise HTTPException(status_code=413, detail='Decision too large')
    try:
        payload = json.loads(body)
        if not isinstance(payload, dict) or set(payload) != {'nonce', 'fingerprint', 'decision'} or not all(isinstance(v, str) for v in payload.values()):
            raise ValueError()
        if not re.fullmatch(r'[A-Za-z0-9_-]{43}', payload['nonce']) or not re.fullmatch(r'[a-f0-9]{64}', payload['fingerprint']):
            raise ValueError()
        store = ApprovalStore()
        if not store.enabled():
            raise ApprovalConflict('Remote approval disabled')
        status = await asyncio.to_thread(store.decide, request_id, **payload)
        return {'status': status}
    except ApprovalConflict:
        raise HTTPException(status_code=409, detail='Request expired, changed or already resolved') from None
    except ValueError:
        raise HTTPException(status_code=400, detail='Invalid decision') from None


@app.get("/watch", dependencies=[Depends(require_token)])
async def watch(force: Annotated[bool, Query()] = False):
    try:
        # Never forward a caller-selected URL, path, or headers to the agent.
        async with httpx.AsyncClient(timeout=25, trust_env=False, follow_redirects=False) as client:
            upstream = await client.get(
                f"http://127.0.0.1:{settings.port}/watch",
                params={"force": "1" if force else "0"},
                headers={"x-watch-token": settings.watch_token.strip()},
            )
        upstream.raise_for_status()
        payload = upstream.json()
        if not isinstance(payload, dict) or not isinstance(payload.get("codex"), dict):
            raise ValueError("Invalid snapshot")
        # Compact payload has no credentials. Keep error details sanitized too.
        payload["codex"]["error"] = safe_error_summary(payload["codex"].get("error"))
        return JSONResponse(payload)
    except (httpx.HTTPError, ValueError):
        raise HTTPException(status_code=503, detail="Mac quota service unavailable") from None


@app.post('/notifications/bark', dependencies=[Depends(require_token)])
async def configure_bark(request: Request):
    body = bytearray()
    async for chunk in request.stream():
        body.extend(chunk)
        if len(body) > 4096:
            raise HTTPException(status_code=413, detail='Configuration too large')
    try:
        payload = json.loads(body)
        if not isinstance(payload, dict):
            raise ValueError()
        await asyncio.to_thread(save_bark_config, payload.get('address'))
    except (ValueError, IndexError):
        raise HTTPException(status_code=400, detail='Invalid Bark address') from None
    return {'ok': True, 'provider': 'bark'}



@app.get("/antigravity", dependencies=[Depends(require_token)])
def antigravity_status():
    from .antigravity import AntigravityStore
    return AntigravityStore().snapshot()


def run():
    uvicorn.run("codex_watch_agent.public_gateway:app", host="127.0.0.1", port=8788, access_log=False)


if __name__ == "__main__":
    run()
