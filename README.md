# dbt & DuckDB Data Pipeline

<p align="center">
  <strong>A lightweight analytical data pipeline built with dbt, DuckDB and SQL.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Python-3.14%2B-blue?logo=python&logoColor=white" alt="Python"/>
  <img src="https://img.shields.io/badge/dbt-Data%20Transformation-FF694B?logo=dbt&logoColor=white" alt="dbt"/>
  <img src="https://img.shields.io/badge/DuckDB-Analytical%20Database-FFF000?logo=duckdb&logoColor=black" alt="DuckDB"/>
  <img src="https://img.shields.io/badge/SQL-Models-blue?logo=postgresql&logoColor=white" alt="SQL"/>
  <img src="https://img.shields.io/badge/Package%20Manager-uv-DE5FE9?logo=astral&logoColor=white" alt="uv"/>
</p>

---

## Overview

This project explores how to build and structure a modern data transformation pipeline using **dbt (Data Build Tool)** and **DuckDB**.

The objective is to demonstrate the fundamentals of Analytics Engineering by organizing SQL transformations into modular, reusable and maintainable models, while using DuckDB as a lightweight analytical database.

Rather than relying on a complex cloud infrastructure, this project focuses on a simple and accessible local development environment.

It was developed as a hands-on learning project inspired by the following tutorial:

[Building a Data Pipeline with dbt and DuckDB – YouTube](https://www.youtube.com/watch?v=1Bf049kXV2g&t=4069s)

## Architecture

The project separates the Python package, the dbt analytics project, supporting scripts and CI configuration.

### High-level workflow

```mermaid
flowchart TD
    A["Source Data"] --> B["DuckDB"]
    B --> C["dbt"]
    C --> D["SQL Transformation Models"]
    D --> E["Analytical Tables"]
    E --> F["Data Analysis"]
```

*Conceptual representation of the dbt and DuckDB transformation workflow.*

### Technology stack

| Technology | Purpose |
|---|---|
| **Python** | Project environment and supporting code |
| **dbt** | SQL-based data transformation and modeling |
| **DuckDB** | Lightweight analytical database |
| **SQL** | Data querying and transformation logic |
| **uv** | Python dependency and project management |
| **GitHub Actions** | Continuous integration configuration |

## Project Structure

```text
dbt-duckdb-pipeline/
│
├── .github/
│   └── workflows/             # GitHub Actions workflows
│
├── analytics/                 # dbt analytics project
│   ├── models/                # SQL transformation models
│   ├── seeds/                 # CSV seed data
│   ├── macros/                # Reusable dbt macros
│   └── dbt_project.yml        # dbt project configuration
│
├── ci/                        # CI-related configuration
│
├── scripts/                   # Supporting scripts
│
├── src/
│   └── dbt_duckdb_pipeline/   # Python package
│
├── ui/                        # User interface resources
│
├── pyproject.toml             # Python project configuration
├── uv.lock                    # Locked dependencies
├── .python-version            # Python version configuration
└── README.md
```

## Core Technologies

### DuckDB

[DuckDB](https://duckdb.org/) is an in-process analytical database designed for efficient analytical queries.

It provides:
- Fast analytical SQL queries.
- A lightweight, serverless architecture.
- Local data processing.
- Easy integration with Python and data formats such as CSV and Parquet.

### dbt (Data Build Tool)

[dbt](https://www.getdbt.com/) is used to structure and manage SQL transformations.

Its main benefits include:
- Modular SQL models.
- Reusable transformations.
- Dependency management between models.
- Data documentation.
- Built-in data testing capabilities.

### Python & uv

Python provides the project environment, while [uv](https://docs.astral.sh/uv/) manages dependencies and the development environment.

## Getting Started

### Prerequisites

Make sure you have the following installed:

- Python 3.14 or newer.
- [uv](https://docs.astral.sh/uv/getting-started/installation/).
- Git.

### 1. Clone the repository

```bash
git clone https://github.com/hadrien-chicault/dbt-duckdb-pipeline.git

cd dbt-duckdb-pipeline
```

### 2. Install dependencies

Synchronize the project environment using uv:

```bash
uv sync
```

This installs the dependencies defined in `pyproject.toml` and `uv.lock`.

### 3. Configure dbt

The dbt project is located in the `analytics/` directory.

Before running dbt, make sure that a compatible DuckDB profile is configured in your dbt profiles configuration.

The profile name expected by the project is `analytics`, as defined in `analytics/dbt_project.yml`.

Example profile structure (adapt the database path to your environment):

```yaml
analytics:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: dev.duckdb
      threads: 4
```

The profile should be available to dbt through its standard profiles configuration.

### 4. Validate the configuration

```bash
uv run dbt debug --project-dir analytics
```

This checks the dbt project and its connection configuration.

### 5. Run dbt transformations

Execute the SQL models:

```bash
uv run dbt run --project-dir analytics
```

### 6. Run data tests

```bash
uv run dbt test --project-dir analytics
```

### 7. Generate documentation

```bash
uv run dbt docs generate --project-dir analytics
```

To serve the generated documentation locally:

```bash
uv run dbt docs serve --project-dir analytics
```

## dbt Project Configuration

The dbt project is configured through `analytics/dbt_project.yml`.

Its main configuration includes:

- **Project name:** `analytics`
- **Profile:** `analytics`
- **Model directory:** `models`
- **Seed directory:** `seeds`
- **Macro directory:** `macros`
- **Default materialization:** `table`

The default table materialization means that dbt models are built as tables in the configured analytical database.

## Learning Objectives

This project aims to develop practical knowledge of:

- Building SQL-based data transformation pipelines.
- Understanding the role of DuckDB in analytical workloads.
- Using dbt to organize transformation logic.
- Structuring modular and reusable SQL models.
- Understanding dependencies between data models.
- Managing Python environments with uv.
- Exploring data testing and documentation practices.
- Discovering the fundamentals of Analytics Engineering.

## Possible Future Improvements

Potential extensions to this project include:

- Adding automated data ingestion from external sources.
- Implementing more comprehensive dbt data quality tests.
- Improving model documentation and lineage.
- Adding automated CI checks for dbt models.
- Integrating data visualization tools.
- Exploring incremental model materialization.
- Adding a reproducible end-to-end execution workflow.

## Learning Resources

- [dbt Documentation](https://docs.getdbt.com/)
- [DuckDB Documentation](https://duckdb.org/docs/)
- [uv Documentation](https://docs.astral.sh/uv/)
- [Building a Data Pipeline with dbt and DuckDB – YouTube Tutorial](https://www.youtube.com/watch?v=1Bf049kXV2g&t=4069s)

## Author

**Hadrien Chicault**

GitHub: [@hadrien-chicault](https://github.com/hadrien-chicault)

---

<p align="center">
  <i>Exploring modern data engineering and analytics engineering, one pipeline at a time.</i>
</p>