import asyncio
import json
import pytest
from codex_watch_agent import conversation as c
from codex_watch_agent.codex_catalog import DesktopCatalog

THREAD = '00000000-0000-0000-0000-000000000001'


def run(awaitable):
    return asyncio.run(awaitable)


def row(kind='agentMessage', text='Visible answer', **kw):
    return {'turnId': 'turn', 'item': {'id': 'item', 'type': kind, 'text': text, **kw}}


@pytest.fixture
def enabled(monkeypatch):
    monkeypatch.setenv('CODEX_CONVERSATION_READ_ENABLED', '1')
    monkeypatch.setenv('CODEX_CONVERSATION_WS_URL', 'ws://127.0.0.1:12345')
    catalog = DesktopCatalog()
    catalog.available = True
    catalog[THREAD] = {'archived': False}
    monkeypatch.setattr(c, 'read_catalog', lambda home: catalog)
    return catalog


def test_text_allowlist_and_limits():
    for kind in ('reasoning', 'commandExecution', 'mcpToolCall', 'userMessage'):
        assert c.visible_reply(row(kind)) is None
    assert c.visible_reply(row(phase='analysis')) is None
    assert c.visible_reply(row(moderation={'moderated': True})) is None
    assert c.visible_reply(row(text=' ')) is None
    reply = c.visible_reply(row(text='x' * 12001, phase='final_answer'))
    assert reply['truncated'] and len(reply['text']) == 12000
    assert set(reply) == {'id', 'turn_id', 'text', 'phase', 'truncated'}


@pytest.mark.parametrize('url', ['wss://127.0.0.1:1234', 'ws://example.com:1234',
    'ws://127.0.0.1:1234/private', 'ws://user@127.0.0.1:1234',
    'ws://127.0.0.1:1234?token=secret', 'ws://127.0.0.1:bad'])
def test_reject_nonlocal_or_credential_endpoints(enabled, monkeypatch, url):
    monkeypatch.setenv('CODEX_CONVERSATION_WS_URL', url)
    with pytest.raises(c.ConversationUnavailable):
        c.local_endpoint()


def test_disabled_by_default(monkeypatch):
    monkeypatch.delenv('CODEX_CONVERSATION_READ_ENABLED', raising=False)
    with pytest.raises(c.ConversationUnavailable):
        run(c.read_replies(THREAD))


def test_missing_archived_and_unreadable_catalog(enabled):
    with pytest.raises(c.ConversationMissing):
        c.check_thread('../private')
    enabled[THREAD]['archived'] = True
    with pytest.raises(c.ConversationMissing):
        c.check_thread(THREAD)
    enabled.clear()
    with pytest.raises(c.ConversationMissing):
        c.check_thread(THREAD)
    enabled.available = False
    with pytest.raises(c.ConversationUnavailable):
        c.check_thread(THREAD)


def test_revalidate_after_read(enabled, monkeypatch):
    async def read(*args):
        enabled[THREAD]['archived'] = True
        return {}
    monkeypatch.setattr(c, '_read_replies', read)
    with pytest.raises(c.ConversationMissing):
        run(c.read_replies(THREAD))


def test_transport_errors_are_sanitized(enabled, monkeypatch):
    async def read(*args):
        raise ValueError('private transcript and local path')
    monkeypatch.setattr(c, '_read_replies', read)
    with pytest.raises(c.ConversationUnavailable) as err:
        run(c.read_replies(THREAD))
    assert str(err.value) == ''


def test_rpc_only_reads_and_filters_bounded_pages(enabled, monkeypatch):
    import websockets.asyncio.client
    sent = []
    class Socket:
        async def __aenter__(self): return self
        async def __aexit__(self, *args): pass
        async def send(self, value): sent.append(json.loads(value))
        async def recv(self):
            request = sent[-1]
            method = request['method']
            if method == 'initialize': result = {}
            elif method == 'thread/read': result = {'thread': {'id': THREAD}}
            else:
                assert method == 'thread/items/list'
                result = {'data': [row('reasoning'), row(phase='final_answer')], 'nextCursor': 'next'}
            return json.dumps({'id': request['id'], 'result': result})
    monkeypatch.setattr(websockets.asyncio.client, 'connect', lambda *a, **k: Socket())
    result = run(c.read_replies(THREAD))
    assert result['thread_id'] == THREAD and not result['can_send']
    assert len(result['replies']) == 1 and result['limited']
    assert [r['method'] for r in sent].count('thread/items/list') == 3
    assert set(r['method'] for r in sent) == {'initialize', 'initialized', 'thread/read', 'thread/items/list'}


def test_gateway_auth_and_unavailable(monkeypatch):
    from fastapi.testclient import TestClient
    from codex_watch_agent import public_gateway as g
    monkeypatch.setattr(g.settings, 'watch_token', 'conversation_test_123456789012345')
    monkeypatch.delenv('CODEX_CONVERSATION_READ_ENABLED', raising=False)
    client = TestClient(g.app)
    path = f'/tasks/{THREAD}/replies'
    assert client.get(path).status_code == 401
    headers = {'x-watch-token': g.settings.watch_token}
    response = client.get(path, headers=headers)
    assert response.status_code == 503 and response.headers['cache-control'] == 'no-store'
    assert client.get(path, headers={**headers, 'Origin': 'https://example.com'}).status_code == 403
    assert client.post(path, headers=headers, json={'text': 'do something'}).status_code == 405
