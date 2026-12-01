import asyncio
from concurrent.futures import ThreadPoolExecutor
from contextlib import asynccontextmanager
import json
import pytest
from codex_watch_agent import conversation as c
from codex_watch_agent import conversation_send as s
from codex_watch_agent.codex_catalog import DesktopCatalog

THREAD = '00000000-0000-0000-0000-000000000001'
REQUEST = '00000000-0000-0000-0000-000000000002'
OTHER = '00000000-0000-0000-0000-000000000003'
REAL_ENQUEUE = s.enqueue


def run(value): return asyncio.run(value)


@pytest.fixture
def enabled(monkeypatch):
    monkeypatch.setenv('CODEX_CONVERSATION_READ_ENABLED', '1')
    monkeypatch.setenv('CODEX_CONVERSATION_SEND_ENABLED', '1')
    monkeypatch.setenv('CODEX_CONVERSATION_WS_URL', 'ws://127.0.0.1:12345')
    catalog = DesktopCatalog(); catalog.available = True
    catalog[THREAD] = {'archived': False}
    monkeypatch.setattr(c, 'read_catalog', lambda home: catalog)
    async def preflight(*args): pass
    monkeypatch.setattr(s, 'preflight', preflight)
    calls = []
    async def enqueue(endpoint, thread, request, text):
        calls.append((thread, request, text))
        return 'queue-item'
    monkeypatch.setattr(s, 'enqueue', enqueue)
    monkeypatch.setattr(s, 'wake_desktop', lambda thread: None)
    return calls


def test_repeated_post_survives_restart_and_never_enqueues_twice(enabled):
    first = run(s.submit_message(THREAD, REQUEST, 'Private instruction'))
    second = run(s.submit_message(THREAD, REQUEST, 'Private instruction'))
    assert first == second and first['status'] == 'queued' and len(enabled) == 1
    raw = s.ReceiptStore().path.read_bytes()
    assert b'Private instruction' not in raw
    assert s.ReceiptStore().path.stat().st_mode & 0o777 == 0o600
    with pytest.raises(s.MessageConflict):
        run(s.submit_message(THREAD, REQUEST, 'Changed content'))
    assert len(enabled) == 1


def test_claim_serializes_concurrent_duplicates(enabled):
    store = s.ReceiptStore()
    with ThreadPoolExecutor(max_workers=8) as pool:
        results = list(pool.map(lambda _: store.claim(THREAD, REQUEST, 'test')[1], range(8)))
    assert results.count(True) == 1
    with pytest.raises(s.MessageConflict):
        store.claim(OTHER, REQUEST, 'test')


def test_ambiguous_enqueue_is_not_automatically_retried(enabled, monkeypatch):
    attempts = []
    async def lose_ack(*args):
        attempts.append(1)
        raise TimeoutError('potentially already committed')
    monkeypatch.setattr(s, 'enqueue', lose_ack)
    assert run(s.submit_message(THREAD, REQUEST, 'test'))['status'] == 'uncertain'
    assert run(s.submit_message(THREAD, REQUEST, 'test'))['status'] == 'uncertain'
    assert attempts == [1]


def test_lost_wake_is_queued_not_delivered(enabled, monkeypatch):
    def wake(thread): raise OSError('private path')
    monkeypatch.setattr(s, 'wake_desktop', wake)
    assert run(s.submit_message(THREAD, REQUEST, 'test'))['status'] == 'queued'


def test_preflight_failure_does_not_claim_or_send(enabled, monkeypatch):
    async def preflight(*args): raise RuntimeError('private details')
    monkeypatch.setattr(s, 'preflight', preflight)
    with pytest.raises(c.ConversationUnavailable):
        run(s.submit_message(THREAD, REQUEST, 'test'))
    with pytest.raises(c.ConversationMissing):
        s.ReceiptStore().get(THREAD, REQUEST)
    assert not enabled


def test_send_disabled_does_not_send(enabled, monkeypatch):
    monkeypatch.delenv('CODEX_CONVERSATION_SEND_ENABLED')
    with pytest.raises(c.ConversationUnavailable):
        run(s.submit_message(THREAD, REQUEST, 'test'))
    assert not enabled


@pytest.mark.parametrize('request_id,text', [('bad','test'),(REQUEST,''),(REQUEST,' '),
    (REQUEST,'x'*8001),(REQUEST,'字'*2667),(REQUEST,'a\0b'),(REQUEST,42)])
def test_validate_message(request_id, text):
    with pytest.raises(s.InvalidMessage): s.validate_message(request_id,text)


def fake_rpc(monkeypatch, rows, queue=None):
    calls = []
    @asynccontextmanager
    async def connection(endpoint):
        async def rpc(method, params):
            calls.append((method, params))
            if method == 'thread/items/list': return {'data': rows, 'nextCursor': None}
            if method == 'thread/queue/list': return {'data': queue or [], 'nextCursor': None}
            raise AssertionError('Unexpected mutation')
        yield rpc
    monkeypatch.setattr(c, 'rpc_connection', connection)
    return calls


def test_exact_client_id_and_turn_are_required_for_reply(enabled, monkeypatch):
    run(s.submit_message(THREAD, REQUEST, 'test'))
    rows = [
        {'turnId':'other-turn','item':{'type':'agentMessage','id':'wrong','text':'unrelated','phase':'final_answer'}},
        {'turnId':'ours','item':{'type':'userMessage','id':'user','clientId':REQUEST}},
        {'turnId':'ours','item':{'type':'agentMessage','id':'progress','text':'thinking','phase':'commentary'}}]
    fake_rpc(monkeypatch, rows)
    result = run(s.message_status(THREAD, REQUEST))
    assert result['status'] == 'delivered' and result['turn_id'] == 'ours' and result['reply_id'] is None
    rows.insert(0, {'turnId':'ours','item':{'type':'agentMessage','id':'answer','text':'done','phase':'final_answer'}})
    result = run(s.message_status(THREAD, REQUEST))
    assert result['status'] == 'replied' and result['reply_id'] == 'ours:answer'
    stale = s.ReceiptStore().update(THREAD, REQUEST, 'queued')
    assert stale['status'] == 'replied'


def test_uncertain_receipt_reconciles_queue_without_resend(enabled, monkeypatch):
    s.ReceiptStore().claim(THREAD, REQUEST, 'test')
    calls = fake_rpc(monkeypatch, [], [{'id':'queue-id','clientUserMessageId':REQUEST}])
    result = run(s.message_status(THREAD, REQUEST))
    assert result['status'] == 'queued' and result['turn_id'] is None
    assert not enabled and len(calls) == 2


def test_wrong_client_id_is_never_a_delivery(enabled, monkeypatch):
    s.ReceiptStore().claim(THREAD, REQUEST, 'test')
    fake_rpc(monkeypatch, [{'turnId':'other','item':{'type':'userMessage','clientId':OTHER}}])
    assert run(s.message_status(THREAD, REQUEST))['status'] == 'uncertain'


def test_receipt_is_bound_to_chat(enabled):
    s.ReceiptStore().claim(THREAD, REQUEST, 'test')
    with pytest.raises(c.ConversationMissing): s.ReceiptStore().get(OTHER, REQUEST)


def test_gateway_send_auth_origin_payload_and_status(enabled, monkeypatch):
    from fastapi.testclient import TestClient
    from codex_watch_agent import public_gateway as g
    monkeypatch.setattr(g.settings, 'watch_token', 'conversation_test_123456789012345')
    client = TestClient(g.app)
    path = f'/tasks/{THREAD}/messages'
    payload = {'request_id':REQUEST,'text':'test'}
    headers = {'x-watch-token':g.settings.watch_token}
    assert client.post(path,json=payload).status_code == 401
    assert client.post(path,headers={**headers,'Origin':'https://example.com'},json=payload).status_code == 403
    assert client.post(path,headers=headers,json={**payload,'model':'override'}).status_code == 400
    assert client.post(path,headers=headers,content='x'*16001).status_code == 413
    response = client.post(path,headers=headers,json=payload)
    assert response.status_code == 200 and response.json()['status'] == 'queued'
    assert response.headers['cache-control'] == 'no-store'
    assert 'digest' not in response.json() and 'text' not in response.json()
    assert client.post(path,headers=headers,json={**payload,'text':'different'}).status_code == 409
    fake_rpc(monkeypatch, [])
    assert client.get(path+'/'+REQUEST).status_code == 401
    assert client.get(path+'/'+OTHER,headers=headers).status_code == 404
    assert client.get(path+'/'+REQUEST,headers=headers).json()['status'] == 'queued'


def test_queue_rpc_has_no_permission_overrides(enabled, monkeypatch):
    calls=[]
    @asynccontextmanager
    async def connection(endpoint):
        async def rpc(method, params):
            calls.append((method, params))
            return {'queuedSubmission':{'id':'q','clientUserMessageId':REQUEST}}
        yield rpc
    monkeypatch.setattr(c,'rpc_connection',connection)
    # Exercise the real function despite the send fixture's transport stub.
    assert run(REAL_ENQUEUE('local',THREAD,REQUEST,'test')) == 'q'
    assert calls == [('thread/queue/add', {'threadId':THREAD,'clientUserMessageId':REQUEST,'input':[{'type':'text','text':'test'}]})]
