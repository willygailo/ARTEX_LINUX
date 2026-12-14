#!/usr/bin/env python3
"""ARTEX helper wrapper & output parser for Nuclei (nuclei).

Usage:
  python3 run_nuclei.py run --target <TARGET> [--outdir recon/nuclei] [--timeout 100] [--dry-run]
  python3 run_nuclei.py parse --input <RAW_OUTPUT_FILE> [--output summary.json]
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

TOOL_NAME = 'nuclei'
BINARY = 'nuclei'
DEFAULT_TIMEOUT = 100
DEFAULT_OUTFILE = 'nuclei.jsonl'
PARSER_MODE = 'jsonl'
ACCEPT_EXIT_CODES = [0]
EXTRA_PATHS = [
    str(Path.home() / "go" / "bin"),
    str(Path.home() / ".local" / "bin"),
    str(Path.home() / "google-cloud-sdk" / "bin"),
    "/usr/local/bin",
    "/usr/sbin",
    "/usr/bin",
]


def resolve_binary(name: str) -> str | None:
    env_path = os.pathsep.join(EXTRA_PATHS + [os.environ.get("PATH", "")])
    return shutil.which(name, path=env_path)


def build_command(binary_path: str, args: argparse.Namespace, out_path: Path) -> list[str]:
    target = args.target
    cmd = [binary_path]
    tpl = args.wordlist or str(Path.home() / "nuclei-templates" / "http" / "misconfiguration")
    if Path(target).is_file():
        cmd += ["-l", target]
    else:
        cmd += ["-u", target]
    cmd += ["-t", tpl, "-severity", "low,medium,high,critical", "-etags", "dos,fuzz,intrusive", "-rl", str(args.rate), "-c", "10", "-timeout", "8", "-silent", "-jsonl", "-o", str(out_path)]
    if args.proxy:
        cmd += ["-proxy", args.proxy]
    if args.extra:
        cmd.extend(args.extra)
    return cmd


def parse_output(in_path: Path) -> dict:
    if not in_path.exists():
        return {"tool": TOOL_NAME, "source": str(in_path), "count": 0, "items": [], "note": "output file not found"}
    raw = in_path.read_text(encoding="utf-8", errors="replace")
    items: list = []
    meta: dict = {"tool": TOOL_NAME, "source": str(in_path), "parser": PARSER_MODE}

    if PARSER_MODE == "jsonl":
        for line in raw.splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                items.append(json.loads(line))
            except json.JSONDecodeError:
                items.append({"raw": line})
    elif PARSER_MODE == "json":
        try:
            data = json.loads(raw)
            if isinstance(data, list):
                items = data
            elif isinstance(data, dict):
                for key in ("results", "vulnerabilities", "matches", "Results", "hosts", "items", "server_scan_results"):
                    if key in data and isinstance(data[key], list):
                        items = data[key]
                        meta["container_key"] = key
                        break
                if not items:
                    items = [data]
        except json.JSONDecodeError:
            items = [{"raw": ln} for ln in raw.splitlines() if ln.strip()]
    elif PARSER_MODE == "nmap_xml":
        try:
            root = ET.fromstring(raw)
            for host in root.findall("host"):
                addr_el = host.find("address")
                addr = addr_el.attrib.get("addr", "") if addr_el is not None else ""
                ports = []
                for p in host.findall(".//port"):
                    st = p.find("state")
                    if st is not None and st.attrib.get("state") == "open":
                        svc = p.find("service")
                        ports.append({
                            "port": int(p.attrib.get("portid", 0)),
                            "proto": p.attrib.get("protocol", "tcp"),
                            "service": svc.attrib.get("name", "") if svc is not None else "",
                            "product": svc.attrib.get("product", "") if svc is not None else "",
                            "version": svc.attrib.get("version", "") if svc is not None else "",
                        })
                items.append({"host": addr, "open_ports": ports})
        except ET.ParseError as exc:
            meta["parse_error"] = str(exc)
    elif PARSER_MODE == "lynis_dat":
        for line in raw.splitlines():
            if line.startswith(("hardening_index=", "warning[]=", "suggestion[]=")):
                k, _, v = line.partition("=")
                items.append({"type": k.rstrip("[]"), "detail": v})
    else:
        seen = set()
        for line in raw.splitlines():
            clean = line.strip()
            if clean and clean not in seen:
                seen.add(clean)
                items.append(clean)

    meta["count"] = len(items)
    meta["preview"] = items[:40]
    meta["truncated"] = len(items) > 40
    return meta


def cmd_run(args: argparse.Namespace) -> int:
    outdir = Path(args.outdir)
    out_path = outdir / DEFAULT_OUTFILE
    bin_path = resolve_binary(BINARY) or BINARY
    cmd = build_command(bin_path, args, out_path)

    if args.dry_run:
        print(json.dumps({
            "tool": TOOL_NAME,
            "binary_found": resolve_binary(BINARY) is not None,
            "command": cmd,
            "output_file": str(out_path),
            "timeout_s": args.timeout,
        }, indent=2))
        return 0

    if not resolve_binary(BINARY):
        print(f"[!] Required binary not found on PATH: {BINARY}", file=sys.stderr)
        return 127

    outdir.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["PATH"] = os.pathsep.join(EXTRA_PATHS + [env.get("PATH", "")])

    try:
        proc = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=args.timeout,
            env=env,
        )
    except subprocess.TimeoutExpired:
        print(f"[!] {TOOL_NAME} exceeded timeout ({args.timeout}s); partial output may exist in {out_path}", file=sys.stderr)
        return 124

    if False and proc.stdout:
        out_path.write_text(proc.stdout, encoding="utf-8")

    summary = parse_output(out_path)
    summary["exit_code"] = proc.returncode
    summary_path = outdir / "summary.json"
    summary_path.write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")

    print(f"[+] {TOOL_NAME} finished (exit={proc.returncode}, items={summary['count']}) -> {summary_path}")
    if proc.stderr.strip() and proc.returncode not in ACCEPT_EXIT_CODES:
        print(proc.stderr.strip()[:500], file=sys.stderr)
    return 0 if proc.returncode in ACCEPT_EXIT_CODES else proc.returncode


def cmd_parse(args: argparse.Namespace) -> int:
    summary = parse_output(Path(args.input))
    text = json.dumps(summary, indent=2, ensure_ascii=False)
    if args.output:
        outp = Path(args.output)
        outp.parent.mkdir(parents=True, exist_ok=True)
        outp.write_text(text, encoding="utf-8")
        print(f"[+] Parsed {summary['count']} item(s) -> {outp}")
    else:
        print(text)
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=f"ARTEX helper wrapper & parser for {TOOL_NAME}")
    sub = parser.add_subparsers(dest="action", required=True)

    p_run = sub.add_parser("run", help="Run tool with ARTEX-safe defaults")
    p_run.add_argument("--target", "-t", required=True, help='Single live URL (https://...) or path to live URLs file')
    p_run.add_argument("--outdir", "-o", default=f"recon/{TOOL_NAME}", help="Output directory")
    p_run.add_argument("--timeout", type=int, default=DEFAULT_TIMEOUT, help=f"Timeout in seconds (default: {DEFAULT_TIMEOUT})")
    p_run.add_argument("--rate", type=int, default=30, help="Rate/concurrency cap where supported")
    p_run.add_argument("--proxy", default="", help="Optional HTTP/SOCKS proxy URL")
    p_run.add_argument("--wordlist", default='/home/willygailo/nuclei-templates/http/misconfiguration', help="Optional wordlist/rules path")
    p_run.add_argument("--dry-run", action="store_true", help="Print resolved command JSON without executing")
    p_run.add_argument("extra", nargs="*", help="Extra tool flags passed after '--'")
    p_run.set_defaults(func=cmd_run)

    p_parse = sub.add_parser("parse", help="Parse raw tool output into compact ARTEX summary JSON")
    p_parse.add_argument("--input", "-i", required=True, help="Path to raw tool output file")
    p_parse.add_argument("--output", "-o", default="", help="Optional output summary.json path")
    p_parse.set_defaults(func=cmd_parse)

    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
