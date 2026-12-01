"""Native desktop queue handoff. Never resume/start/steer in our app-server.

The durable receipt stores only identifiers, a content digest and timestamps.
The native Codex queue owns message text. An ambiguous attempt is never resent.
"""
import asyncio
from contextlib import closing
import hashlib
import os
from pathlib import Path
import sqlite3
import subprocess
import time

from . import conversation as c
from .task_events import state_dir


class MessageConflict(Exception):
    pass


class InvalidMessage(Exception):
    pass


class ReceiptStore:
    def __init__(self):
        root = state_dir() / 'conversation'
        root.mkdir(parents=True, exist_ok=True, mode=0o700)
        self.path = root / 'receipts.sqlite3'
        with self.connection() as db:
            db.execute('''CREATE TABLE IF NOT EXISTS receipts (
                request_id TEXT PRIMARY KEY, thread_id TEXT NOT NULL,
                digest TEXT NOT NULL, status TEXT NOT NULL, queue_id TEXT,
                turn_id TEXT, reply_id TEXT, created REAL NOT NULL)''')
        self.path.chmod(0o600)

    def connection(self):
        db = sqlite3.connect(self.path, timeout=3, isolation_level=None)
        db.row_factory = sqlite3.Row
        return closing(db)

    def claim(self, thread_id, request_id, text):
        digest = hashlib.sha256(text.encode('utf-8')).hexdigest()
        with self.connection() as db:
            db.execute('BEGIN IMMEDIATE')
            row = db.execute('SELECT * FROM receipts WHERE request_id=?', (request_id,)).fetchone()
            if row:
                if row['thread_id'] != thread_id or row['digest'] != digest:
                    raise MessageConflict()
                return dict(row), False
            db.execute('INSERT INTO receipts VALUES (?,?,?,?,NULL,NULL,NULL,?)',
                       (request_id, thread_id, digest, 'uncertain', time.time()))
            db.execute('COMMIT')
        return self.get(thread_id, request_id), True

    def get(self, thread_id, request_id):
        with self.connection() as db:
            row = db.execute('SELECT * FROM receipts WHERE request_id=? AND thread_id=?',
                             (request_id, thread_id)).fetchone()
        if row is None:
            raise c.ConversationMissing()
        return dict(row)

    def update(self, thread_id, request_id, status, *, queue_id=None, turn_id=None, reply_id=None):
        # Never downgrade a receipt when concurrent polls finish out of order.
        rank = {'uncertain': 0, 'queued': 1, 'delivered': 2, 'replied': 3}
        with self.connection() as db:
            db.execute('BEGIN IMMEDIATE')
            row = db.execute('SELECT * FROM receipts WHERE request_id=? AND thread_id=?',
                             (request_id, thread_id)).fetchone()
            if row and rank[status] >= rank[row['status']]:
                db.execute('''UPDATE receipts SET status=?,queue_id=COALESCE(?,queue_id),
                    turn_id=COALESCE(?,turn_id),reply_id=COALESCE(?,reply_id)
                    WHERE request_id=? AND thread_id=?''',
                    (status, queue_id, turn_id, reply_id, request_id, thread_id))
            db.execute('COMMIT')
        return self.get(thread_id, request_id)


def receipt_view(row):
    return {k: row[k] for k in ('request_id', 'thread_id', 'status', 'queue_id', 'turn_id', 'reply_id')}


def validate_message(request_id, text):
    if not isinstance(request_id, str) or not c.THREAD_ID.fullmatch(request_id):
        raise InvalidMessage()
    if not isinstance(text, str) or not text.strip() or len(text.encode('utf-8')) > 8000 or '\0' in text:
        raise InvalidMessage()


def wake_desktop(thread_id):
    # Fixed application/URL shape: no shell, prompt, credentials or user-selected URL.
    if not c.THREAD_ID.fullmatch(thread_id):
        raise InvalidMessage()
    result = subprocess.run(['/usr/bin/open', '-g', '-a', '/Applications/ChatGPT.app',
                             'codex://threads/wake/' + thread_id],
                            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                            stderr=subprocess.DEVNULL, timeout=4, check=False)
    if result.returncode:
        raise c.ConversationUnavailable()


async def submit_message(thread_id, request_id, text):
    validate_message(request_id, text)
    endpoint = c.local_endpoint()
    if os.environ.get('CODEX_CONVERSATION_SEND_ENABLED') != '1':
        raise c.ConversationUnavailable()
    c.check_thread(thread_id)
    store = ReceiptStore()
    try:
        existing = store.get(thread_id, request_id)
    except c.ConversationMissing:
        existing = None
    if existing:
        if existing['digest'] != hashlib.sha256(text.encode('utf-8')).hexdigest():
            raise MessageConflict()
        return receipt_view(existing)
    # Preflight must succeed before claiming an attempt. A failure here is safe to retry.
    try:
        await asyncio.wait_for(preflight(endpoint, thread_id), 4)
    except Exception:
        raise c.ConversationUnavailable() from None
    c.check_thread(thread_id)
    row, first = store.claim(thread_id, request_id, text)
    if not first:
        return receipt_view(row)
    # The claim is committed before I/O. Even a process crash must not re-enqueue.
    try:
        queue_id = await asyncio.wait_for(enqueue(endpoint, thread_id, request_id, text), 5)
        row = store.update(thread_id, request_id, 'queued', queue_id=queue_id)
        await asyncio.to_thread(wake_desktop, thread_id)
    except Exception:
        # A missing response does NOT prove the native queue rejected the message.
        pass
    return receipt_view(store.get(thread_id, request_id))


async def preflight(endpoint, thread_id):
    async with c.rpc_connection(endpoint) as rpc:
        thread = (await rpc('thread/read', {'threadId': thread_id, 'includeTurns': False})).get('thread', {})
        if (thread.get('id') != thread_id or thread.get('canAcceptDirectInput') is False
                or thread.get('parentThreadId') or thread.get('attachedToThreadId')):
            raise c.ConversationUnavailable()


async def enqueue(endpoint, thread_id, request_id, text):
    async with c.rpc_connection(endpoint) as rpc:
        c.check_thread(thread_id)
        result = await rpc('thread/queue/add', {'threadId': thread_id,
            'clientUserMessageId': request_id, 'input': [{'type': 'text', 'text': text}]})
        queued = result.get('queuedSubmission', {})
        if queued.get('clientUserMessageId') != request_id or not isinstance(queued.get('id'), str):
            raise c.ConversationUnavailable()
        return queued['id']


async def message_status(thread_id, request_id):
    if not c.THREAD_ID.fullmatch(request_id):
        raise InvalidMessage()
    endpoint = c.local_endpoint()
    c.check_thread(thread_id)
    store = ReceiptStore()
    row = store.get(thread_id, request_id)
    if row['status'] == 'replied':
        return receipt_view(row)
    try:
        found = await asyncio.wait_for(reconcile(endpoint, thread_id, request_id, row), 7)
        c.check_thread(thread_id)
        if found:
            row = store.update(thread_id, request_id, **found)
    except c.ConversationMissing:
        raise
    except Exception:
        pass  # Retain the last proven state; never turn a transport error into success.
    return receipt_view(row)


async def reconcile(endpoint, thread_id, request_id, receipt):
    async with c.rpc_connection(endpoint) as rpc:
        turn_id, reply_id, cursor = receipt['turn_id'], None, None
        rows = []
        # Search bounded recent history. If a known turn exists, query that exact turn.
        for _ in range(3):
            params = {'threadId': thread_id, 'limit': 100, 'sortDirection': 'desc'}
            if turn_id:
                params['turnId'] = turn_id
            if cursor:
                params['cursor'] = cursor
            page = await rpc('thread/items/list', params)
            data = page.get('data', [])
            rows.extend(data)
            for item_row in data:
                item = item_row.get('item', {})
                if item.get('type') == 'userMessage' and item.get('clientId') == request_id:
                    turn_id = item_row['turnId']
            cursor = page.get('nextCursor')
            if turn_id or not cursor:
                break
        if turn_id:
            for item_row in rows:
                if item_row.get('turnId') == turn_id:
                    visible = c.visible_reply(item_row)
                    if visible and visible['phase'] == 'final_answer':
                        reply_id = visible['id']
                        break
            return {'status': 'replied' if reply_id else 'delivered', 'turn_id': turn_id, 'reply_id': reply_id}
        # Queue acceptance proves only queued, not that the desktop has consumed it.
        cursor = None
        for _ in range(3):
            params = {'threadId': thread_id, 'limit': 100}
            if cursor:
                params['cursor'] = cursor
            page = await rpc('thread/queue/list', params)
            for queued in page.get('data', []):
                if queued.get('clientUserMessageId') == request_id:
                    return {'status': 'queued', 'queue_id': queued['id']}
            cursor = page.get('nextCursor')
            if not cursor:
                break
    return None
