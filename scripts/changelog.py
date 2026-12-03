from datetime import datetime, timedelta, timezone
import json
import os
from pathlib import Path
import tempfile


ROOT = Path(__file__).resolve().parents[1]
CHANGELOG_PATH = ROOT / "CHANGELOG.md"
CHANGELOG_START = "<!-- mirror-changelog:start -->"
CHANGELOG_END = "<!-- mirror-changelog:end -->"
RECORD_PREFIX = "<!-- mirror-changelog:record "
RECORD_SUFFIX = " -->"
RECORD_END = "<!-- mirror-changelog:record:end -->"
RETENTION_HOURS = 30 * 24
UTC_PLUS_8 = timezone(timedelta(hours=8))
TASK_LABELS = {"sync": "同步", "cleanup": "清理"}
FIELD_LABELS = {
    "repository": "仓库",
    "status": "状态",
    "checked_packages": "检查包数",
    "change_status": "变化状态",
    "changed_packages": "变化包",
    "unchanged_packages": "无变化包",
    "release_results": "Release 操作",
    "release_tags": "Release",
    "written_files": "文件操作",
    "readme_updated": "README 展示表",
    "mode": "清理模式",
    "cutoff": "清理时间截止",
    "protected_count": "受保护标签数",
    "candidate_releases": "候选 Release",
    "deleted_releases": "实际删除 Release",
    "skipped_releases": "跳过 Release",
}


def _timestamp(value):
    if value is None:
        value = datetime.now(UTC_PLUS_8)
    if value.tzinfo is None or value.utcoffset() is None:
        raise ValueError("CHANGELOG 时间戳必须包含时区")
    return value.astimezone(UTC_PLUS_8).replace(microsecond=0)


def _record_timestamp(value):
    if not isinstance(value, str):
        raise ValueError("CHANGELOG 记录缺少有效时间戳")
    try:
        parsed = datetime.fromisoformat(value)
    except ValueError as error:
        raise ValueError(f"CHANGELOG 记录时间戳无效：{value!r}") from error
    if parsed.tzinfo is None or parsed.utcoffset() is None:
        raise ValueError("CHANGELOG 记录时间戳必须包含时区")
    return parsed


def _validate_record(record):
    if not isinstance(record, dict) or record.get("task") not in TASK_LABELS or record.get("status") != "success":
        raise ValueError("CHANGELOG managed 区域包含无效记录元数据")
    return _record_timestamp(record.get("timestamp"))


def _parse_records(region):
    lines = region.splitlines()
    records = []
    index = 0
    while index < len(lines):
        if not lines[index].strip():
            index += 1
            continue
        start = lines[index].strip()
        if not start.startswith(RECORD_PREFIX) or not start.endswith(RECORD_SUFFIX):
            raise ValueError("CHANGELOG managed 区域包含无法解析的内容")
        payload = start[len(RECORD_PREFIX):-len(RECORD_SUFFIX)]
        try:
            record = json.loads(payload)
        except (TypeError, ValueError) as error:
            raise ValueError("CHANGELOG 记录元数据不是有效 JSON") from error
        timestamp = _validate_record(record)
        block = [lines[index]]
        index += 1
        while index < len(lines):
            line = lines[index]
            if line.strip() == RECORD_END:
                block.append(line)
                index += 1
                break
            if line.strip().startswith(RECORD_PREFIX):
                raise ValueError("CHANGELOG 记录缺少结束标记")
            block.append(line)
            index += 1
        else:
            raise ValueError("CHANGELOG 记录缺少结束标记")
        records.append((timestamp, "\n".join(block)))
    return records


def _read_document(path):
    if not path.exists():
        return "# 自动任务日志\n\n" + CHANGELOG_START, CHANGELOG_END + "\n", []
    try:
        text = path.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as error:
        raise ValueError(f"无法读取 {path.name}：{error}") from error
    if text.count(CHANGELOG_START) != 1 or text.count(CHANGELOG_END) != 1:
        raise ValueError(f"{path.name} managed 区域缺失或重复")
    start = text.index(CHANGELOG_START)
    end = text.index(CHANGELOG_END)
    if start > end:
        raise ValueError(f"{path.name} managed 区域顺序无效")
    region_start = start + len(CHANGELOG_START)
    prefix = text[:region_start]
    suffix = text[end:]
    return prefix, suffix, _parse_records(text[region_start:end])


def _display_value(value):
    if isinstance(value, list):
        if not value:
            return "无"
        return "、".join(_display_value(item) for item in value)
    if isinstance(value, dict):
        return f"`{json.dumps(value, ensure_ascii=False, sort_keys=True)}`"
    if value is True:
        return "已更新"
    if value is False:
        return "未更新"
    if value == "success":
        return "成功"
    if value == "delete":
        return "删除"
    if value == "no-change":
        return "无变化"
    if isinstance(value, str):
        return f"`{value}`"
    return str(value)


def _record_block(record):
    metadata = json.dumps(record, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    lines = [f"{RECORD_PREFIX}{metadata}{RECORD_SUFFIX}", f"### {record['timestamp']} · {TASK_LABELS[record['task']]}"]
    for key, value in record.items():
        if key in {"timestamp", "task"}:
            continue
        lines.append(f"- {FIELD_LABELS.get(key, key)}：{_display_value(value)}")
    lines.append(RECORD_END)
    return "\n".join(lines)


def _write_atomically(path, text):
    descriptor, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8", newline="\n") as output:
            output.write(text)
            output.flush()
            os.fsync(output.fileno())
        os.replace(temporary, path)
    except BaseException:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        raise


def append_record(task, details, path=CHANGELOG_PATH, now=None):
    if task not in TASK_LABELS:
        raise ValueError(f"不支持的 CHANGELOG 任务类型：{task!r}")
    if not isinstance(details, dict) or "timestamp" in details or "task" in details:
        raise ValueError("CHANGELOG 记录详情必须是未包含 timestamp/task 的对象")
    if details.get("status") != "success":
        raise ValueError("CHANGELOG 记录状态必须为 success")
    path = Path(path)
    current = _timestamp(now)
    record = {"timestamp": current.isoformat(), "task": task, **details}
    prefix, suffix, previous = _read_document(path)
    cutoff = current - timedelta(hours=RETENTION_HOURS)
    kept = [block for timestamp, block in previous if timestamp.astimezone(UTC_PLUS_8) >= cutoff]
    blocks = [*kept, _record_block(record)]
    region = "\n".join(blocks)
    text = f"{prefix}\n{region}\n{suffix}"
    _write_atomically(path, text)

