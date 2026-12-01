"""Opt-in replies and bounded RPC transport for the existing local app-server.

Never resume threads, start turns, or spawn a second app-server. No transcript
is persisted, logged, or included in notification/widget payloads.
"""
from contextlib import asynccontextmanager
import asyncio
import json
import os
from pathlib import Path
import re
from urllib.parse import urlsplit

from .codex_catalog import read_catalog

THREAD_ID = re.compile(r'[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}')


class ConversationUnavailable(Exception):
    pass


class ConversationMissing(Exception):
    pass


def local_endpoint():
    if os.environ.get('CODEX_CONVERSATION_READ_ENABLED') != '1':
        raise ConversationUnavailable()
    endpoint = os.environ.get('CODEX_CONVERSATION_WS_URL', '')
    try:
        parts = urlsplit(endpoint)
        valid = (parts.scheme == 'ws' and parts.hostname == '127.0.0.1'
                 and parts.port is not None and parts.username is None
                 and parts.password is None and parts.path in ('', '/')
                 and not parts.query and not parts.fragment)
    except ValueError:
        valid = False
    if not valid:
        raise ConversationUnavailable()
    return endpoint


def check_thread(thread_id):
    if not THREAD_ID.fullmatch(thread_id):
        raise ConversationMissing()
    home = Path(os.environ.get('CODEX_HOME', str(Path.home() / '.codex'))).expanduser().resolve()
    catalog = read_catalog(home)
    if not catalog.available:
        raise ConversationUnavailable()
    if thread_id not in catalog or catalog[thread_id].get('archived'):
        raise ConversationMissing()


async def read_replies(thread_id):
    endpoint = local_endpoint()
    check_thread(thread_id)
    try:
        result = await asyncio.wait_for(_read_replies(endpoint, thread_id), timeout=8)
    except Exception:
        # RPC errors can contain local paths and transcript fragments.
        raise ConversationUnavailable() from None
    # A chat archived/deleted while the request was running must not be shown.
    check_thread(thread_id)
    return result


@asynccontextmanager
async def rpc_connection(endpoint):
    from websockets.asyncio.client import connect
    async with connect(endpoint, open_timeout=2, close_timeout=1,
                       max_size=2 * 1024 * 1024, max_queue=4, proxy=None) as ws:
        sequence = 0

        async def rpc(method, params):
            nonlocal sequence
            sequence += 1
            await ws.send(json.dumps({'id': sequence, 'method': method, 'params': params}))
            while True:
                message = json.loads(await ws.recv())
                # Never answer an approval or other server-initiated request.
                if 'method' in message:
                    continue
                if message.get('id') == sequence:
                    if 'error' in message or not isinstance(message.get('result'), dict):
                        raise ConversationUnavailable()
                    return message['result']

        await rpc('initialize', {'clientInfo': {'name': 'codecompanion_replies', 'version': '0.1.0'},
                                 'capabilities': {'experimentalApi': True}})
        await ws.send(json.dumps({'method': 'initialized'}))
        yield rpc


async def _read_replies(endpoint, thread_id):
    async with rpc_connection(endpoint) as rpc:
        thread = (await rpc('thread/read', {'threadId': thread_id, 'includeTurns': False})).get('thread', {})
        if thread.get('id') != thread_id:
            raise ConversationUnavailable()
        replies, seen, cursor = [], set(), None
        limited = False
        for _ in range(3):
            params = {'threadId': thread_id, 'limit': 100, 'sortDirection': 'desc'}
            if cursor:
                params['cursor'] = cursor
            page = await rpc('thread/items/list', params)
            rows = page.get('data')
            if not isinstance(rows, list):
                raise ConversationUnavailable()
            for row in rows:
                reply = visible_reply(row)
                if reply and reply['id'] not in seen:
                    if len(replies) == 10:
                        limited = True
                        break
                    seen.add(reply['id'])
                    replies.append(reply)
            cursor = page.get('nextCursor')
            if limited or not cursor:
                break
            if len(replies) == 10:
                limited = True
                break
        limited = limited or bool(cursor)
        return {'thread_id': thread_id, 'replies': list(reversed(replies)),
                'limited': limited, 'can_send': os.environ.get('CODEX_CONVERSATION_SEND_ENABLED') == '1'}


def visible_reply(row):
    """Allow only visible assistant text; never tool output or reasoning."""
    if not isinstance(row, dict) or not isinstance(row.get('item'), dict):
        return None
    item = row['item']
    if item.get('type') != 'agentMessage' or item.get('phase') not in (None, 'commentary', 'partial_answer', 'final_answer'):
        return None
    # Honor moderation by withholding the original text, including unknown schemas.
    if item.get('moderation') is not None:
        return None
    text = item.get('text')
    if not isinstance(text, str) or not text.strip():
        return None
    if not isinstance(item.get('id'), str) or not isinstance(row.get('turnId'), str):
        return None
    return {'id': row['turnId'] + ':' + item['id'], 'turn_id': row['turnId'], 'text': text[:12000],
            'phase': item.get('phase') or 'unknown', 'truncated': len(text) > 12000}
