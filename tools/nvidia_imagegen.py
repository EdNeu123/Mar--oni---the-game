#!/usr/bin/env python3
"""Gera imagens do MARÉ ONI com FLUX 3 Image Klein na NVIDIA.

A chave é lida de NVIDIA_API_KEY (ambiente do processo ou perfil do Windows).
Nunca grave a chave neste repositório.

Exemplos:
    python tools/nvidia_imagegen.py --list
    python tools/nvidia_imagegen.py --preset comandante-yasumasa
    python tools/nvidia_imagegen.py --preset comandante-yasumasa,pantano-yasumasa
    python tools/nvidia_imagegen.py --preset all --force
    python tools/nvidia_imagegen.py --prompt "..." --name teste
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import requests
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_PROMPTS = Path(__file__).with_name("mare-oni-image-prompts.json")
DEFAULT_OUTDIR = ROOT / "custom"
ENDPOINT = "https://ai.api.nvidia.com/v1/genai/black-forest-labs/flux-3-image-klein"
MODEL = "black-forest-labs/flux-3-image-klein"
MIN_DIM = 512
MAX_DIM = 1568
DIM_STEP = 16
MAX_AREA = 1_062_400
MAX_PROMPT = 2_000
MAX_STEPS = 50


def read_windows_user_env(name: str) -> str | None:
    """Lê uma variável de ambiente do perfil do usuário no Windows."""
    if sys.platform != "win32":
        return None
    try:
        import winreg

        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Environment") as key:
            value, _ = winreg.QueryValueEx(key, name)
            return str(value) if value else None
    except (FileNotFoundError, OSError):
        return None


def api_key() -> str:
    value = os.environ.get("NVIDIA_API_KEY") or read_windows_user_env("NVIDIA_API_KEY")
    if not value:
        raise SystemExit(
            "NVIDIA_API_KEY não encontrada. Defina a variável no perfil do usuário "
            "ou no ambiente antes de executar."
        )
    return value


def slugify(value: str) -> str:
    value = re.sub(r"[^a-zA-Z0-9_-]+", "-", value.strip()).strip("-_").lower()
    return value or "imagem"


def validate_dimensions(width: int, height: int) -> None:
    for label, value in (("width", width), ("height", height)):
        if not (MIN_DIM <= value <= MAX_DIM):
            raise ValueError(f"{label} deve ficar entre {MIN_DIM} e {MAX_DIM}: {value}")
        if value % DIM_STEP:
            raise ValueError(f"{label} deve ser múltiplo de {DIM_STEP}: {value}")
    if width * height > MAX_AREA:
        raise ValueError(
            f"width*height={width * height} excede o limite de {MAX_AREA} pixels."
        )


def load_catalog(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as handle:
        data = json.load(handle)
    if not isinstance(data, dict) or not isinstance(data.get("presets"), list):
        raise ValueError(f"Catálogo inválido: {path}")
    return data


def build_records(
    catalog: dict[str, Any],
    selected: list[str],
    prompt: str | None,
    name: str,
    args: argparse.Namespace,
) -> list[dict[str, Any]]:
    defaults = catalog.get("defaults", {})
    presets = {item["id"]: item for item in catalog["presets"]}

    if prompt:
        record = {
            "id": slugify(name),
            "title": name,
            "category": "custom",
            "prompt": prompt,
            "width": args.width or defaults.get("width", 1024),
            "height": args.height or defaults.get("height", 1024),
            "steps": args.steps or defaults.get("steps", 50),
        }
        return [record]

    if not selected:
        raise ValueError("Informe --preset, --all ou --prompt.")

    if "all" in selected:
        ids = list(presets)
    else:
        ids = []
        for value in selected:
            ids.extend(part.strip() for part in value.split(",") if part.strip())

    missing = [preset_id for preset_id in ids if preset_id not in presets]
    if missing:
        raise ValueError("Preset(s) desconhecido(s): " + ", ".join(missing))

    records = []
    for preset_id in ids:
        record = dict(presets[preset_id])
        if args.width:
            record["width"] = args.width
        if args.height:
            record["height"] = args.height
        if args.steps:
            record["steps"] = args.steps
        records.append(record)
    return records


def print_catalog(catalog: dict[str, Any]) -> None:
    print(f"Modelo: {MODEL}")
    print(f"{'ID':34} {'Categoria':14} {'Tamanho':11} Título")
    for item in catalog["presets"]:
        width = item.get("width", catalog["defaults"]["width"])
        height = item.get("height", catalog["defaults"]["height"])
        print(
            f"{item['id']:34} {item.get('category', '-'):14} "
            f"{width}x{height:<5} {item.get('title', '')}"
        )


def request_image(
    record: dict[str, Any], timeout: int, max_retries: int
) -> tuple[bytes, str | None]:
    prompt = str(record["prompt"]).strip()
    width = int(record["width"])
    height = int(record["height"])
    steps = int(record.get("steps", 50))

    if not prompt:
        raise ValueError(f"Prompt vazio em {record['id']}")
    if len(prompt) > MAX_PROMPT:
        raise ValueError(f"Prompt de {record['id']} excede {MAX_PROMPT} caracteres.")
    if not (1 <= steps <= MAX_STEPS):
        raise ValueError(f"steps de {record['id']} deve ficar entre 1 e {MAX_STEPS}.")
    validate_dimensions(width, height)

    payload = {
        "prompt": prompt,
        "width": width,
        "height": height,
        "steps": steps,
        "samples": 1,
    }
    headers = {
        "Authorization": f"Bearer {api_key()}",
        "Accept": "application/json",
        "Content-Type": "application/json",
    }

    last_error = "falha desconhecida"
    for attempt in range(max_retries + 1):
        response = requests.post(
            ENDPOINT, headers=headers, json=payload, timeout=timeout
        )
        request_id = response.headers.get("nvcf-reqid")
        if response.ok:
            try:
                body = response.json()
                artifact = body["artifacts"][0]
                encoded = artifact.get("base64") or ""
                if not encoded:
                    raise ValueError(
                        "artefato vazio"
                        + (
                            f" (finishReason={artifact.get('finishReason')})"
                            if artifact.get("finishReason")
                            else ""
                        )
                    )
                return base64.b64decode(encoded, validate=True), request_id
            except (ValueError, KeyError, IndexError, TypeError) as exc:
                last_error = f"Resposta sem imagem válida: {exc}"
                if attempt < max_retries:
                    delay = 5 * (attempt + 1)
                    print(f"  {last_error} — nova tentativa em {delay}s", file=sys.stderr)
                    time.sleep(delay)
                    continue
                raise RuntimeError(last_error) from exc

        try:
            detail = response.json()
        except ValueError:
            detail = response.text[:600]
        last_error = f"HTTP {response.status_code}: {detail}"

        if response.status_code not in {429, 500, 502, 503, 504}:
            break
        if attempt < max_retries:
            delay = 5 * (attempt + 1)
            print(f"  {last_error} — nova tentativa em {delay}s", file=sys.stderr)
            time.sleep(delay)

    raise RuntimeError(last_error)


def save_image(
    record: dict[str, Any],
    image_bytes: bytes,
    request_id: str | None,
    outdir: Path,
) -> Path:
    outdir.mkdir(parents=True, exist_ok=True)
    stem = slugify(str(record["id"]))

    # O endpoint devolve JPEG hoje. A extensão acompanha o formato real.
    fmt_to_ext = {"JPEG": "jpg", "PNG": "png", "WEBP": "webp"}
    temp = outdir / f".{stem}.part"
    temp.write_bytes(image_bytes)
    try:
        with Image.open(temp) as image:
            image.verify()
        with Image.open(temp) as image:
            width, height = image.size
            fmt = (image.format or "JPEG").upper()
        ext = fmt_to_ext.get(fmt, "jpg")
        destination = outdir / f"{stem}.{ext}"
        temp.replace(destination)
    finally:
        if temp.exists():
            temp.unlink()

    digest = hashlib.sha256(destination.read_bytes()).hexdigest()
    metadata = {
        "id": record["id"],
        "title": record.get("title", record["id"]),
        "category": record.get("category", "custom"),
        "model": MODEL,
        "endpoint": ENDPOINT,
        "prompt": record["prompt"],
        "requested_width": record["width"],
        "requested_height": record["height"],
        "steps": record.get("steps", 50),
        "generated_width": width,
        "generated_height": height,
        "format": fmt,
        "file": destination.name,
        "sha256": digest,
        "nvidia_request_id": request_id,
        "generated_at": datetime.now(timezone.utc).isoformat(),
    }
    sidecar = destination.with_suffix(".json")
    sidecar.write_text(
        json.dumps(metadata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    return destination


def generate(records: list[dict[str, Any]], args: argparse.Namespace) -> int:
    outdir = args.outdir.resolve()
    failures = 0
    for index, record in enumerate(records, start=1):
        stem = slugify(str(record["id"]))
        existing = list(outdir.glob(f"{stem}.*"))
        existing = [path for path in existing if path.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp"}]
        if existing and not args.force:
            print(f"[{index}/{len(records)}] SKIP {existing[0].name} (use --force)")
            continue

        print(
            f"[{index}/{len(records)}] GERAR {stem} "
            f"({record['width']}x{record['height']}, {record.get('steps', 50)} steps)"
        )
        if args.dry_run:
            print(f"  prompt: {record['prompt']}")
            continue

        try:
            image_bytes, request_id = request_image(
                record, timeout=args.timeout, max_retries=args.max_retries
            )
            destination = save_image(record, image_bytes, request_id, outdir)
            print(f"  OK {destination}")
        except Exception as exc:  # noqa: BLE001 - o CLI deve continuar no lote
            failures += 1
            print(f"  ERRO {stem}: {exc}", file=sys.stderr)
            if not args.continue_on_error:
                break
    return 1 if failures else 0


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Gera imagens do MARÉ ONI com NVIDIA FLUX 3 Image Klein."
    )
    parser.add_argument("--preset", action="append", default=[], help="ID do preset; aceita vírgulas e repetição.")
    parser.add_argument("--all", action="store_true", help="Gera todos os presets do catálogo.")
    parser.add_argument("--prompt", help="Prompt avulso para uma imagem.")
    parser.add_argument("--name", default="custom", help="Nome do arquivo ao usar --prompt.")
    parser.add_argument("--outdir", type=Path, default=DEFAULT_OUTDIR)
    parser.add_argument("--width", type=int)
    parser.add_argument("--height", type=int)
    parser.add_argument("--steps", type=int)
    parser.add_argument("--timeout", type=int, default=180)
    parser.add_argument("--max-retries", type=int, default=2)
    parser.add_argument("--force", action="store_true", help="Substitui imagens existentes.")
    parser.add_argument("--dry-run", action="store_true", help="Mostra o plano sem chamar a API.")
    parser.add_argument("--continue-on-error", action="store_true")
    parser.add_argument("--list", action="store_true", help="Lista os presets.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    catalog = load_catalog(DEFAULT_PROMPTS)

    if args.list:
        print_catalog(catalog)
        return 0

    selected = list(args.preset)
    if args.all:
        selected.append("all")
    try:
        records = build_records(catalog, selected, args.prompt, args.name, args)
    except ValueError as exc:
        print(f"Erro: {exc}", file=sys.stderr)
        return 2

    if not args.dry_run:
        # Falha cedo e sem chamar o endpoint quando a credencial não existe.
        api_key()
    return generate(records, args)


if __name__ == "__main__":
    raise SystemExit(main())
