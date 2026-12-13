from datetime import datetime, timedelta, timezone
import os
from pathlib import Path
import re
import tempfile


ROOT = Path(__file__).resolve().parents[1]
CHANGELOG_PATH = ROOT / "CHANGELOG.md"
CHANGELOG_START = "<!-- mirror-changelog:start -->"
CHANGELOG_END = "<!-- mirror-changelog:end -->"
RETENTION_HOURS = 30 * 24
UTC_PLUS_8 = timezone(timedelta(hours=8))
TASK_LABELS = {"sync": "同步镜像", "cleanup": "清理镜像"}
RECORD_LINE = re.compile(rf"- (\S+) (?:{'|'.join(TASK_LABELS.values())})：\S.*")
MANAGED_REGION = re.compile(
    rf"^{re.escape(CHANGELOG_START)}\n(.*?)^{re.escape(CHANGELOG_END)}$", re.MULTILINE | re.DOTALL,
)


def _timestamp(value):
    if value is None:
        value = datetime.now(UTC_PLUS_8)
    if value.tzinfo is None or value.utcoffset() is None:
        raise ValueError("CHANGELOG 时间戳必须包含时区")
    return value.astimezone(UTC_PLUS_8).replace(microsecond=0)


def _record_timestamp(value):
    try:
        parsed = datetime.fromisoformat(value)
    except ValueError as error:
        raise ValueError(f"CHANGELOG 记录时间戳无效：{value!r}") from error
    if parsed.tzinfo is None or parsed.utcoffset() is None:
        raise ValueError("CHANGELOG 记录时间戳必须包含时区")
    return parsed


def _parse_records(region):
    records = []
    for line in region.splitlines():
        if not line.strip():
            continue
        match = RECORD_LINE.fullmatch(line)
        if not match or "<!--" in line:
            raise ValueError("CHANGELOG managed 区域包含无法解析的内容")
        records.append((_record_timestamp(match[1]), line))
    return records


def _read_document(path):
    try:
        text = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return f"# 自动任务日志\n\n{CHANGELOG_START}\n", f"{CHANGELOG_END}\n", []
    except (OSError, UnicodeError) as error:
        raise ValueError(f"无法读取 {path.name}：{error}") from error
    if text.count(CHANGELOG_START) != 1 or text.count(CHANGELOG_END) != 1:
        raise ValueError(f"{path.name} managed 区域缺失或重复")
    region = MANAGED_REGION.search(text)
    if not region:
        raise ValueError(f"{path.name} managed 区域标记格式或顺序无效")
    return text[:region.start(1)], text[region.end(1):], _parse_records(region[1])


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


def append_record(task, items, path=CHANGELOG_PATH, now=None):
    if task not in TASK_LABELS:
        raise ValueError(f"不支持的 CHANGELOG 任务类型：{task!r}")
    if not isinstance(items, (list, tuple)) or any(
        not isinstance(item, str) or not item or item != item.strip() or item.splitlines() != [item] or "<!--" in item
        for item in items
    ):
        raise ValueError("CHANGELOG 操作明细必须是非空单行文本的列表或元组")
    if not items:
        return
    path = Path(path)
    current = _timestamp(now)
    prefix, suffix, records = _read_document(path)
    cutoff = current - timedelta(hours=RETENTION_HOURS)
    records.insert(0, (current, f"- {current.isoformat()} {TASK_LABELS[task]}：{'、'.join(items)}"))
    records.sort(key=lambda record: record[0], reverse=True)
    lines = [line for timestamp, line in records if timestamp >= cutoff]
    _write_atomically(path, prefix + "\n".join(lines) + "\n" + suffix)

