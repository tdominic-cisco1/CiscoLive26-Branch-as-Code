#!/usr/bin/env python3
"""Generate a minimal Yamale schema stubs from a merged NAC YAML.

The goal is to expose only the keys actually present while using 'any' for values,
so validation succeeds without publishing the full private schema.

Strategy:
1. Load the merged YAML (supports top-level quoted keys produced by some renderers).
2. Walk the structure collecting key paths up to a configurable depth per top-level segment.
3. Emit a Yamale multi-document schema with a root mapping plus stub blocks.

Limitations:
- Does not attempt to infer types (everything is 'any').
- Lists of mappings: we merge keys across all list items.
- Scalars are ignored beyond recording their parent key.

Usage:
  python scripts/generate_min_schema.py \
      --input workspaces/merged_configuration.nac.yaml \
      --output .schema.generated.yaml \
      --root-key meraki

Then run:
  nac-validate --non-strict workspaces/merged_configuration.nac.yaml --schema .schema.generated.yaml

You can post-edit the generated file to tighten specific sections.
"""
from __future__ import annotations
import argparse
import collections
import sys
import yaml
from pathlib import Path

# Ensure safe loader handles unknown tags
try:
    from yaml import CSafeLoader as SafeLoader  # type: ignore
except Exception:  # pragma: no cover
    from yaml import SafeLoader  # type: ignore


def merge_key_sets(accum: dict[str, set[str]], section: str, keys: set[str]):
    accum.setdefault(section, set()).update(keys)


def collect_keys(node, prefix: tuple[str, ...], collected: dict[tuple[str, ...], set[str]]):
    """Recursively collect child keys for mapping nodes.

    For lists, examine each element; for mappings, record their keys.
    """
    if isinstance(node, dict):
        collected.setdefault(prefix, set()).update(node.keys())
        for k, v in node.items():
            collect_keys(v, prefix + (k,), collected)
    elif isinstance(node, list):
        for item in node:
            collect_keys(item, prefix, collected)
    else:
        # scalar – nothing deeper
        return


def build_stub_block(name: str, keys: set[str], indent: int = 0) -> str:
    ind = '  ' * indent
    lines = [f"{ind}{name}:"]
    for k in sorted(keys):
        # Basic key: any(required=False) to keep permissive
        lines.append(f"{ind}  {k}: any(required=False)")
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description="Generate minimal Yamale schema from merged NAC YAML")
    parser.add_argument('--input', required=True, help='Path to merged configuration YAML')
    parser.add_argument('--output', required=True, help='Destination schema file path')
    parser.add_argument('--root-key', default='meraki', help='Top-level root key (default: meraki)')
    parser.add_argument('--max-depth', type=int, default=3, help='Depth of path to emit as separate blocks (default: 3)')
    args = parser.parse_args()

    in_path = Path(args.input)
    if not in_path.is_file():
        print(f"Input file not found: {in_path}", file=sys.stderr)
        sys.exit(1)

    with in_path.open('r', encoding='utf-8') as f:
        data = yaml.load(f, Loader=SafeLoader)

    collected: dict[tuple[str, ...], set[str]] = {}
    collect_keys(data, tuple(), collected)

    # Filter only paths starting with root-key (if provided)
    root_prefix = (args.root_key,) if args.root_key else tuple()
    blocks: list[str] = []

    # Root document header
    blocks.append('---')
    # Provide root mapping referencing the root-key include
    blocks.append(f"{args.root_key}: include('{args.root_key}')")
    blocks.append('defaults: any(required=False)')
    blocks.append('---')

    # Build blocks up to depth
    for path, keys in sorted(collected.items()):
        if not path:
            continue
        if root_prefix and path[:1] != root_prefix:
            continue
        depth = len(path)
        if depth > args.max_depth:
            continue
        name = '_'.join(path)
        # Exclude leaf where no child keys (redundant)
        if not keys:
            continue
        blocks.append(build_stub_block(name, keys))

    out_text = '\n'.join(blocks) + '\n'
    out_path = Path(args.output)
    out_path.write_text(out_text, encoding='utf-8')
    print(f"Minimal schema written to {out_path} (blocks: {len(blocks)-2})")


if __name__ == '__main__':
    main()
