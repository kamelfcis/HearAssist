# Hear Assist Proposal Deck

## Output

- `Hear_Assist_Proposal_Premium.pptx`

## Regenerate

From project root:

```bash
python scripts/generate_proposal_pptx.py
```

## Notes

- The generator uses `python-pptx`.
- Project logo is loaded from `logo.png` at repository root.
- Tool logos are downloaded automatically to `docs/presentation/assets/tool_logos/` when available.
- UML and analysis references used in the deck are under:
  - `docs/uml/`
  - `docs/architecture/`
  - `docs/analysis/database_system_analysis.md`
