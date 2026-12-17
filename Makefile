PYTHONPATH:=${PWD}/tests/:${PWD}:${PYTHONPATH}
CURRENT_BRANCH:=$(shell git rev-parse --abbrev-ref HEAD)
NODE_ENV?=production
.PHONY: help runonce run i18n docs docs-serve
.DEFAULT_GOAL := help
CORES?=$(shell (nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 1) | awk '{ v = int($$1 * 0.75); print (v < 1 ? 1 : v) }')
DOCS_PORT?=18001

ifeq ($(wildcard .python-version),)
    PYTHON_VERSION = ""
else
    PYTHON_VERSION = $(shell head -1 .python-version)
endif

ifeq ($(wildcard .initialized),)
    INITIALIZED = 0
else
    INITIALIZED = 1
endif

guard-%:
	@if [ "${${*}}" = "" ]; then \
		echo "Environment variable $* not set"; \
        exit 1; \
    fi


define BROWSER_PYSCRIPT
import os, webbrowser, sys

from urllib.request import pathname2url

webbrowser.open("file://" + pathname2url(os.path.abspath(sys.argv[1])))
endef
export BROWSER_PYSCRIPT

define PRINT_HELP_PYSCRIPT
import re, sys

for line in sys.stdin:
	match = re.match(r'^([a-zA-Z0-9_-]+):.*?## (.*)$$', line)
	if match:
		target, help = match.groups()
		print("%-20s %s" % (target, help))
endef
export PRINT_HELP_PYSCRIPT

BROWSER := python -c "$$BROWSER_PYSCRIPT"

help:
	@python -c "$$PRINT_HELP_PYSCRIPT" < $(MAKEFILE_LIST)

lint:  ## code lint
	pre-commit run --all-files

docs:  ## build the documentation into site/
	uv run zensical build --clean

docs-serve: ## Serve the documentation locally on http://localhost:${DOCS_PORT:-18001}, reloading on changes
	uv run zensical serve --dev-addr localhost:${DOCS_PORT}

clean: ## clean development tree
	rm -fr ${BUILDDIR} build dist src/*.egg-info .coverage coverage.xml .eggs .pytest_cache *.egg-info
	find src -name __pycache__ -o -name "*.py?" -o -name "*.orig" -prune | xargs rm -rf
	find tests -name __pycache__ -o -name "*.py?" -o -name "*.orig" -prune | xargs rm -rf
	find src/_other_/locale -name django.mo | xargs rm -f

fullclean:
	rm -fr .tox .cache .venv node_modules
	$(MAKE) clean


test-fast: ## runtest integration and unit tests in parallel
	pytest -n ${CORES} -m "selenium or not selenium" --no-cov --headless

test-cov: ## run tests with coverage
	@pytest -m "selenium or not selenium" tests --create-db --junitxml=`pwd`/~build/pytest.xml -vv \
        --cov-report=xml:`pwd`/~build/coverage.xml --cov-report=html --cov-report=term \
        --cov-config=tests/.coveragerc \
        --cov=bitcaster-django
	@if [ "${BROWSERCMD}" != "" ]; then \
    	${BROWSERCMD} `pwd`/~build/coverage/index.html ; \
    fi

outdated:  ## Generates .outdated.txt and .tree.txt files
	uv tree > .tree.txt
	uv pip list --outdated > .outdated.txt

develop:  ## Setup develop environment
	@if [ ! -e .venv ]; then \
		uv venv -p 3.15 --clear && uv sync ; \
		uv tool install -qq pre-commit ; \
		uv tool install -qq ruff ; \
		uv tool install -qq ty ; \
		pre-commit install -qq ty ; \
	fi
	@if [ ! -e .envrc ]; then \
		echo "Looks like this is the first time you are running this command"; \
		echo '1: run '\''cp .envrc.example .envrc && ./manage.py env --develop | sed -E "s/=\['\''([^'\'']*)'\'', *'\''([^'\'']*)'\''\]/=\"\1,\2\"/" > .env'\'''; \
		echo "2: edit .env according to your local environment"; \
		echo "3: run 'direnv allow' if you change the .env"; \
		echo "4: run './manage.py migrate && ./manage.py runserver localhost:8000' to apply DB migrations and run the server"; \
		echo "5: run 'make su' to create demo superuser admin/123"; \
    fi
