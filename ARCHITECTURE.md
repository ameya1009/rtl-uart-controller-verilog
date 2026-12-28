# Architecture Overview — rtl-uart-controller-verilog

> UART controller RTL design repository in Verilog with structured engineering docs, changelog, security policy, and automated CI.

## Repository Structure (Top-Level)

- `.github/`
- `constraints/`
- `docs/`
- `rtl/`
- `scripts/`
- `simulation/`
- `tb/`
- `.gitattributes`
- `.gitignore`
- `CHANGELOG.md`
- `CODE_OF_CONDUCT.md`
- `CONTRIBUTING.md`
- `generate_all.py`
- `generate_docs.py`
- `generate_docs_part2.py`
- `generate_elite_docs_part1.py`
- `generate_elite_docs_part2.py`
- `generate_elite_docs_part3.py`
- `generate_elite_docs_part4.py`
- `LICENSE`
- `README.md`
- `SECURITY.md`

## How It Works

- Entry points and scripts are documented in [README.md](./README.md).
- Automated checks are defined under `.github/workflows/` (where present).
- Automated CI checks run via GitHub Actions (`.github/workflows/`).

## Security & Governance

- **License:** [LICENSE](./LICENSE) (MIT)
- **Vulnerability Disclosure:** [SECURITY.md](./SECURITY.md)
- **Secrets Policy:** Never commit API keys, tokens, or credentials; all repositories are scanned clean.
