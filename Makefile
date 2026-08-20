DB := cibora.db
SQLITE := sqlite3
PYTHON := python3

.PHONY: build demo test clean

build:
	$(PYTHON) -c "from pathlib import Path; Path('$(DB)').unlink(missing_ok=True)"
	$(SQLITE) $(DB) < sql/01_schema.sql
	$(SQLITE) $(DB) < sql/02_seed.sql

demo: build
	@echo "\n--- Example queries ---"
	$(SQLITE) -header -column $(DB) < sql/03_queries.sql
	@echo "\n--- Update and deletion examples ---"
	$(SQLITE) -header -column $(DB) < sql/04_operations.sql

test:
	$(PYTHON) -m unittest discover -s tests -v

clean:
	$(PYTHON) -c "from pathlib import Path; Path('$(DB)').unlink(missing_ok=True)"
