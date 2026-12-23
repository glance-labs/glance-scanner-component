#!/usr/bin/env python3
"""Runs shellcheck on the script inside templates/scan.yml, which other hooks see only as YAML."""

import subprocess
import sys

import yaml

with open("templates/scan.yml", encoding="utf-8") as template:
    _, jobs = yaml.safe_load_all(template)

scripts = [line for name, job in jobs.items() if not name.startswith(".") for line in job["script"]]
if not scripts:
    sys.exit("templates/scan.yml has no script to check")

sys.exit(subprocess.run(["shellcheck", "--shell=sh", "-"], input="\n".join(scripts), text=True).returncode)
