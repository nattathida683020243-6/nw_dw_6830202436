# nw_dw_6830202436
นางสาวณัฐฐธิดา พันสวัสดิ์

# **Command Lines**
- Create python env. with the name: .venv
`python -m venv .venv`

```python
python -m venv .venv
source .venv/Scripts/activate
python -m pip install -r requirements.txt
python scripts/data_extract.py

print('Hello World')
```

Run dbt from the project root:

```bash
dbt debug --profiles-dir .
dbt run --profiles-dir .
```

If Windows blocks `dbt.exe`, run the same commands through Python:

```bash
./.venv/Scripts/python.exe -c 'from dbt.cli.main import cli; cli()' debug --profiles-dir .
./.venv/Scripts/python.exe -c 'from dbt.cli.main import cli; cli()' run --profiles-dir .
```
