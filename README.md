# nw_dw_6830202436
นางสาวณัฐฐธิดา พันสวัสดิ์

# **Command Lines**
- Create python env. with the name: .venv
`python -m venv .venv`

```python
python -m venv .venv 
source .venv/bin/activate
pip install -r requirements.txt
python scripts/data_extract.py
dbt run
dbt test

print('Hello World')
```

`dbt test` runs five custom SQL validation tests in `tests/`, along with schema tests for keys, source systems, and fact-to-dimension relationships.
