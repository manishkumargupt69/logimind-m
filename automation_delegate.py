#!/usr/bin/env python3
import argparse
import json
import os
import subprocess
import sys
import textwrap
import urllib.request
from typing import Optional


def run(cmd: str, cwd: Optional[str]) -> str:
    p = subprocess.run(
        cmd,
        cwd=cwd,
        shell=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    return p.stdout.strip()


def read_file(path: str, max_chars: int) -> str:
    with open(path, "r", encoding="utf-8", errors="replace") as f:
        data = f.read()
    if len(data) > max_chars:
        return data[:max_chars] + "\n\n[TRUNCATED]\n"
    return data


def http_post_json(url: str, payload: dict) -> dict:
    body = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=body,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=300) as resp:
        return json.loads(resp.read().decode("utf-8"))


def build_prompt(task: str, context_blocks: list[dict]) -> str:
    context_json = json.dumps(context_blocks, ensure_ascii=False, indent=2)
    return textwrap.dedent(
        f"""
        You are a senior coding assistant.
        Return ONLY valid JSON. No markdown, no prose outside JSON.

        Task:
        {task}

        Context (JSON array; each item has type/title/content):
        {context_json}

        Output JSON schema:
        {{
          "summary": "string",
          "actions": ["string", "..."],
          "risks": ["string", "..."],
          "questions": ["string", "..."],
          "suggested_patches": [
            {{
              "file": "relative/or/absolute/path",
              "reason": "string",
              "patch": "unified diff or pseudo-diff string"
            }}
          ]
        }}

        Rules:
        - If context is insufficient, add items to "questions".
        - Keep "actions" concrete and ordered.
        - Keep patches minimal.
        """
    ).strip()


def extract_json_text(text: str) -> str:
    s = text.strip()
    if s.startswith("```"):
        lines = s.splitlines()
        if len(lines) >= 3 and lines[0].startswith("```") and lines[-1].strip() == "```":
            s = "\n".join(lines[1:-1]).strip()
            if s.startswith("json"):
                s = "\n".join(s.splitlines()[1:]).strip()

    if s.startswith("{") and s.endswith("}"):
        return s

    start = s.find("{")
    end = s.rfind("}")
    if start != -1 and end != -1 and end > start:
        return s[start : end + 1].strip()

    return s


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--task", required=True, help="What you want the local model to do")
    ap.add_argument("--model", default=os.getenv("OLLAMA_MODEL", "qwen2.5-coder:14b"))
    ap.add_argument("--host", default=os.getenv("OLLAMA_HOST", "http://localhost:11434"))
    ap.add_argument("--cwd", default=None, help="Working directory for git/cmd context")
    ap.add_argument("--file", action="append", default=[], help="File path to include (repeatable)")
    ap.add_argument("--max-file-chars", type=int, default=20000)
    ap.add_argument("--diff", action="store_true", help="Include `git diff`")
    ap.add_argument("--status", action="store_true", help="Include `git status -sb`")
    ap.add_argument("--cmd", action="append", default=[], help="Run a command and include output (repeatable)")
    ap.add_argument("--print-prompt", action="store_true")
    ap.add_argument("--print-raw", action="store_true")
    ap.add_argument("--save-log", default=None, help="Path to append JSONL logs of prompt/response")
    args = ap.parse_args()

    ctx: list[dict] = []

    if args.status:
        ctx.append({"type": "git", "title": "git status -sb", "content": run("git status -sb", args.cwd)})

    if args.diff:
        ctx.append({"type": "git", "title": "git diff", "content": run("git diff", args.cwd)})

    for c in args.cmd:
        ctx.append({"type": "command", "title": c, "content": run(c, args.cwd)})

    for fpath in args.file:
        ctx.append({"type": "file", "title": fpath, "content": read_file(fpath, args.max_file_chars)})

    prompt = build_prompt(args.task, ctx)

    if args.print-prompt:
        sys.stderr.write("=== PROMPT BEGIN ===\n")
        sys.stderr.write(prompt + "\n")
        sys.stderr.write("=== PROMPT END ===\n")

    result = http_post_json(
        f"{args.host.rstrip('/')}/api/generate",
        {"model": args.model, "prompt": prompt, "stream": False},
    )

    text = result.get("response", "").strip()
    if args.print-raw:
        sys.stderr.write("=== RAW RESPONSE BEGIN ===\n")
        sys.stderr.write(text + "\n")
        sys.stderr.write("=== RAW RESPONSE END ===\n")

    json_text = extract_json_text(text)

    try:
        parsed = json.loads(json_text)
    except Exception:
        sys.stderr.write("Model did not return valid JSON. Raw output below:\n\n")
        sys.stderr.write(text + "\n")
        sys.exit(2)
    if args.save-log:
        try:
            with open(args.save-log, "a", encoding="utf-8") as lf:
                record = {
                    "model": args.model,
                    "host": args.host,
                    "task": args.task,
                    "prompt": prompt,
                    "raw_response": text,
                    "parsed": parsed,
                }
                lf.write(json.dumps(record, ensure_ascii=False) + "\n")
        except Exception as e:
            sys.stderr.write(f"Failed to write log: {e}\n")




if __name__ == "__main__":
    main()
