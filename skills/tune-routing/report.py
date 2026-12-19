"""Summarise how Claude Code routed work, from local transcripts. Read-only, no network.

Usage: python report.py [days]
"""
import collections
import datetime as dt
import glob
import json
import os
import re
import sys

BASE = os.path.join(os.path.expanduser("~"), ".claude", "projects")
REDO = re.compile(
    r"\b(not working|doesn'?t work|didn'?t work|still (not|broken|wrong)|that'?s wrong|"
    r"undo|revert|i (said|told you|asked)|not what i)\b", re.I)


def rows(path):
    with open(path, encoding="utf-8", errors="ignore") as fh:
        for line in fh:
            try:
                row = json.loads(line)
            except ValueError:
                continue
            if isinstance(row, dict):
                yield row


def when(row):
    try:
        return dt.datetime.fromisoformat(row["timestamp"].replace("Z", "+00:00"))
    except (KeyError, ValueError, AttributeError, TypeError):
        return None


def blocks(row):
    content = (row.get("message") or {}).get("content")
    return [b for b in content if isinstance(b, dict)] if isinstance(content, list) else []


def prompt_text(row):
    """Text the user typed, or None for tool results and automatic messages."""
    if row.get("type") != "user" or row.get("isMeta") or row.get("isSidechain"):
        return None
    content = (row.get("message") or {}).get("content")
    if isinstance(content, list):
        content = " ".join(b.get("text", "") for b in content
                           if isinstance(b, dict) and b.get("type") == "text")
    if not isinstance(content, str):
        return None
    content = content.strip()
    if not content or content.startswith(("<", "[", "This session is being continued")):
        return None
    return re.sub(r"\s+", " ", content)


def usage_by_message(path, since):
    """Yield (model, effort, usage) once per API message; streamed rows repeat the id."""
    seen = {}
    for row in rows(path):
        if row.get("type") != "assistant":
            continue
        stamp = when(row)
        if stamp is None or stamp < since:
            continue
        msg = row.get("message") or {}
        if msg.get("model") in (None, "<synthetic>"):
            continue
        seen[msg.get("id") or row.get("uuid")] = (
            msg["model"], row.get("effort") or "-", msg.get("usage") or {})
    return seen.values()


def main():
    try:
        days = int(sys.argv[1]) if len(sys.argv) > 1 else 14
        if days < 1:
            raise ValueError
    except ValueError:
        sys.exit("Usage: python report.py [days], where days is a whole number above 0")
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    since = dt.datetime.now(dt.timezone.utc) - dt.timedelta(days=days)

    main_use, agent_use = collections.defaultdict(lambda: [0, 0, 0]), {}
    tools, skills, calls = collections.Counter(), collections.Counter(), collections.Counter()
    prompts, redo, heavy = 0, [], []
    sessions = 0

    for path in glob.glob(os.path.join(BASE, "*", "*.jsonl")):
        if os.path.getmtime(path) < since.timestamp():
            continue
        project = os.path.basename(os.path.dirname(path))
        if "scratchpad" in project:
            continue
        sessions += 1
        lookups, ask = 0, ""
        for row in rows(path):
            stamp = when(row)
            if stamp is None or stamp < since:
                continue
            text = prompt_text(row)
            if text:
                if lookups >= 15:
                    heavy.append((lookups, project, ask))
                lookups, ask = 0, text
                prompts += 1
                if REDO.search(text):
                    redo.append((project, text))
            if row.get("type") == "assistant" and not row.get("isSidechain"):
                for block in blocks(row):
                    if block.get("type") != "tool_use":
                        continue
                    name, data = block.get("name", "?"), block.get("input") or {}
                    tools[name] += 1
                    if name in ("Read", "Grep", "Glob", "WebSearch", "WebFetch"):
                        lookups += 1
                    if name == "Skill":
                        skills[data.get("skill")] += 1
                    if name == "Agent":
                        calls[(data.get("subagent_type") or "general-purpose",
                               data.get("model") or "default",
                               data.get("effort") or "default")] += 1
        if lookups >= 15:
            heavy.append((lookups, project, ask))
        for model, effort, use in usage_by_message(path, since):
            total = main_use[(model, effort)]
            total[0] += 1
            total[1] += use.get("output_tokens") or 0
            total[2] += (use.get("input_tokens") or 0) + (use.get("cache_creation_input_tokens") or 0)

    for path in glob.glob(os.path.join(BASE, "*", "*", "subagents", "**", "agent-*.jsonl"), recursive=True):
        if os.path.getmtime(path) < since.timestamp() or "scratchpad" in path:
            continue
        try:
            with open(path[:-6] + ".meta.json", encoding="utf-8") as fh:
                kind = json.load(fh).get("agentType") or "unknown"
        except (OSError, ValueError):
            kind = "unknown"
        ran = set()
        for model, effort, use in usage_by_message(path, since):
            total = agent_use.setdefault((kind, model, effort), [0, 0, 0])
            if (model, effort) not in ran:
                ran.add((model, effort))
                total[0] += 1
            total[1] += use.get("output_tokens") or 0
            total[2] += (use.get("input_tokens") or 0) + (use.get("cache_creation_input_tokens") or 0)

    print(f"Last {days} days: {sessions} sessions, {prompts} prompts\n")
    print("MAIN SESSION (model, effort: replies, output tokens, new input tokens)")
    for (model, effort), (n, out, new) in sorted(main_use.items(), key=lambda x: -x[1][1]):
        print(f"  {model}, {effort}: {n}, {out:,}, {new:,}")
    print("\nAGENTS THAT RAN (agent, model, effort: runs, output tokens, new input tokens)")
    for (kind, model, effort), (n, out, new) in sorted(agent_use.items(), key=lambda x: -x[1][1]):
        print(f"  {kind}, {model}, {effort}: {n}, {out:,}, {new:,}")
    installed = {os.path.basename(p)[:-3] for p in
                 glob.glob(os.path.join(os.path.dirname(BASE), "agents", "*.md"))}
    print("  never used:", ", ".join(sorted(installed - {k[0] for k in agent_use})) or "none")
    print("\nAGENT CALLS FROM MAIN (agent, model, effort asked for)")
    for key, n in calls.most_common():
        print(f"  {', '.join(key)}: {n}")
    print("\nSKILLS:", ", ".join(f"{k} x{n}" for k, n in skills.most_common()) or "none")
    print("TOP TOOLS:", ", ".join(f"{k} x{n}" for k, n in tools.most_common(10)) or "none")
    print("\nREQUESTS WHERE MAIN DID 15+ LOOKUPS ITSELF")
    for n, project, ask in sorted(heavy, reverse=True)[:10]:
        print(f"  {n} lookups | {project[-25:]} | {ask[:110]}")
    print("\nPOSSIBLE CORRECTIONS (rough keyword match, check before trusting)")
    for project, text in redo[-15:]:
        print(f"  {project[-25:]} | {text[:140]}")


if __name__ == "__main__":
    main()
