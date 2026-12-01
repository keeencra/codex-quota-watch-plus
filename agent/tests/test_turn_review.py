import asyncio
from contextlib import asynccontextmanager

import pytest
from codex_watch_agent import turn_review as review


def test_only_direct_test_invocations_are_classified():
    assert review.command_result_group("/bin/zsh -lc '/tmp/env/bin/python -m pytest tests'") == ('tests', 'pytest')
    assert review.command_result_group('swift test --filter Example') == ('tests', 'swift test')
    assert review.command_result_group('swift build') == ('builds', 'swift build')
    assert review.command_result_group('xcodebuild -scheme Demo build') == ('builds', 'xcodebuild build')
    assert review.command_result_group('xcodebuild -showBuildSettings build') is None
    for cmd in ('echo pytest', 'pytest || true', 'go version', 'npm install', 'printf "swift test"'):
        assert review.command_result_group(cmd) is None


def test_turn_evidence_is_scoped_and_bounded(monkeypatch):
    rows = [
        {'turnId':'turn', 'item':{'type':'fileChange', 'status':'completed',
         'changes':[{'path':'/private/project/test.py','diff':'a'*5000,'kind':{'type':'update'}}]}},
        {'turnId':'turn', 'item':{'type':'commandExecution','status':'completed',
         'command':'pytest','exitCode':1,'aggregatedOutput':'private output'}},
    ]
    @asynccontextmanager
    async def connection(endpoint):
        async def rpc(method, params):
            assert method == 'thread/items/list' and params['turnId'] == 'turn' and params['threadId'] == 'thread'
            return {'data':rows}
        yield rpc
    monkeypatch.setattr(review.c,'rpc_connection',connection)
    result = asyncio.run(review._collect('local','thread','turn'))
    assert result['files'][0]['name'] == 'test.py' and result['files'][0]['truncated']
    assert len(result['files'][0]['diff']) == 4000
    assert result['tests'] == [{'runner':'pytest','status':'completed','exitCode':1}]
    rows[0]['turnId'] = 'other'
    with pytest.raises(review.c.ConversationUnavailable):
        asyncio.run(review._collect('local','thread','turn'))


def test_failure_diagnostic_never_echoes_raw_output():
    item = {'exitCode': 1, 'aggregatedOutput': 'AssertionError: private test data'}
    assert review.failure_hint('pytest', item) == '测试断言失败'
    assert review.failure_hint('pytest', {**item, 'exitCode': 0}) is None
    assert review.failure_hint('pytest', {'exitCode': 5}) == '没有收集到测试'
    assert review.failure_hint('swift build', {'exitCode': 1, 'aggregatedOutput': 'private'}) is None
