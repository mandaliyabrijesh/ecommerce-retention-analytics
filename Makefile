.PHONY: dbt

dbt:
	set -a; . ./.env; set +a; uv run dbt $(cmd) --project-dir dbt --profiles-dir dbt
