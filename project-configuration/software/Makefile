.PHONY: install dev test lint format typecheck clean

install:
	uv sync --frozen

dev:
	uv run uvicorn app.main:app --reload

test:
	uv run pytest -v --cov

lint:
	uv run ruff check .

format:
	uv run ruff format .

typecheck:
	uv run mypy src

clean:
	rm -rf .pytest_cache .mypy_cache .ruff_cache
