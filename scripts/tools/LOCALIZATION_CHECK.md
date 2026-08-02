# Localization Check

Run this before adding or committing new cards, enemies, events, shop entries, or UI text:

```powershell
python D:\company\game\game5\scripts\tools\check_localization.py
```

To auto-append missing translation keys as blank rows:

```powershell
python D:\company\game\game5\scripts\tools\check_localization.py --fix
```

The checker is read-only. It reports:

- translation keys referenced by scripts or data but missing from `localization/translations.csv`
- user-facing data fields such as `name`, `description`, `flavor_text`, `text`, or `label` that do not have a nearby `*_key` field

Expected success output:

```text
LOCALIZATION_CHECK_OK
```
