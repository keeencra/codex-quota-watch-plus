"""Read bounded, recorded changes and recognizable test commands for one turn."""
import asyncio
from pathlib import PurePath
import re
import shlex

from . import conversation as c


def command_result_group(command):
    if not isinstance(command, str):
        return None
    try:
        args = shlex.split(command)
        if len(args) == 3 and args[1] in ('-c', '-lc') and PurePath(args[0]).name in ('sh', 'bash', 'zsh'):
            command = args[2]
            args = shlex.split(command)
    except ValueError:
        return None
    if not args or re.search(r'[;&|<>$`\n]', command):
        return None
    program = PurePath(args[0]).name
    if program == 'pytest' or (re.fullmatch(r'python(?:3(?:\.\d+)?)?', program) and args[1:3] == ['-m', 'pytest']):
        return 'tests', 'pytest'
    if args[1:2] == ['test'] and program in ('swift', 'cargo', 'go', 'npm'):
        return 'tests', program + ' test'
    if args[1:2] == ['build'] and program in ('swift', 'cargo', 'go'):
        return 'builds', program + ' build'
    if program == 'npm' and args[1:3] == ['run', 'build']:
        return 'builds', 'npm run build'
    if program == 'cmake' and args[1:2] == ['--build']:
        return 'builds', 'cmake --build'
    if program == 'xcodebuild' and args[-1] in ('build', 'test') and not any(
            option in args for option in ('-showBuildSettings', '-list', '-showdestinations', '-dry-run')):
        action = args[-1]
        return ('builds' if action == 'build' else 'tests'), 'xcodebuild ' + action
    return None


def failure_hint(runner, item):
    """Translate known diagnostics locally. Never put a raw output line in the response."""
    code = item.get('exitCode')
    if code == 0 or (code is None and item.get('status') != 'failed'):
        return None
    if runner == 'pytest' and code in (2, 3, 4, 5):
        return {2: '测试收集出错或执行中断', 3: 'pytest 内部错误',
                4: 'pytest 参数或配置错误', 5: '没有收集到测试'}[code]
    output = item.get('aggregatedOutput')
    if not isinstance(output, str):
        return None
    tail = output[-32000:].lower()
    for signature, hint in (
        ('modulenotfounderror:', 'Python 模块未找到'),
        ('no such module', '编译器未找到依赖模块'),
        ('undefined symbols for architecture', '链接时找不到符号'),
        ('no space left on device', '磁盘空间不足'),
        ('assertionerror', '测试断言失败'),
        ('failed to build module', '依赖模块编译失败'),
    ):
        if signature in tail:
            return hint
    return None


async def read_review(thread_id, turn_id):
    if not c.THREAD_ID.fullmatch(turn_id):
        raise c.ConversationMissing()
    endpoint = c.local_endpoint()
    c.check_thread(thread_id)
    try:
        result = await asyncio.wait_for(_collect(endpoint, thread_id, turn_id), 8)
    except c.ConversationMissing:
        raise
    except Exception:
        raise c.ConversationUnavailable() from None
    c.check_thread(thread_id)
    return result


async def _collect(endpoint, thread_id, turn_id):
    files = []
    commands = {'tests': [], 'builds': []}
    limited = found = False
    budget = 32000
    cursor = None
    async with c.rpc_connection(endpoint) as rpc:
        for _ in range(6):
            params = {'threadId': thread_id, 'turnId': turn_id, 'limit': 24, 'sortDirection': 'desc'}
            if cursor:
                params['cursor'] = cursor
            page = await rpc('thread/items/list', params)
            for row in page['data']:
                if row.get('turnId') != turn_id:
                    raise c.ConversationUnavailable()
                found = True
                item = row['item']
                if item['type'] == 'fileChange':
                    for change in item['changes']:
                        if len(files) >= 40:
                            limited = True
                            break
                        diff = change['diff']
                        preview = diff[:min(4000, budget)]
                        budget -= len(preview)
                        files.append({'name': PurePath(change['path']).name[:200],
                                      'kind': change['kind']['type'], 'status': item['status'],
                                      'diff': preview, 'truncated': len(diff) > len(preview)})
                elif item['type'] == 'commandExecution':
                    classified = command_result_group(item.get('command'))
                    if classified:
                        group, runner = classified
                        if len(commands[group]) < 40:
                            record = {'runner': runner, 'status': item['status'], 'exitCode': item.get('exitCode')}
                            hint = failure_hint(runner, item)
                            if hint:
                                record['diagnostic'] = hint
                            commands[group].append(record)
                        else:
                            limited = True
            cursor = page.get('nextCursor')
            if not cursor:
                break
    if not found:
        raise c.ConversationMissing()
    return {'threadID': thread_id, 'turnID': turn_id, 'files': files, **commands,
            'limited': limited or bool(cursor)}
