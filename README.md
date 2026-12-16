# dbt DuckDB Pipeline

A data engineering project built with **dbt Core**, **DuckDB**, and **MetricFlow** to transform, document, test, and analyse job posting data collected by a web scraper.

The project demonstrates how raw data can be transformed into analytics-ready datasets and exposed through a semantic layer, allowing users to query business metrics without writing SQL for every analysis.

---

# [📚 Documentation]( https://hadrien-chicault.github.io/dbt-duckdb-pipeline/)

## 1. Project Overview

### Objectives

The project aims to:

- Transform scraped job posting data into clean and structured datasets.
- Build reusable analytical models using dbt.
- Track job posting observations over time.
- Analyse job postings by company, location, role, and remote status.
- Define reusable business metrics through dbt's Semantic Layer.
- Query metrics locally using MetricFlow.
- Validate data models and semantic definitions.

### Technology Stack

| Technology | Purpose |
|---|---|
| Python | Project environment and data tooling |
| dbt Core | Data transformation and testing |
| DuckDB | Local analytical database |
| dbt-duckdb | dbt adapter for DuckDB |
| MetricFlow | Semantic layer and metric queries |
| GitHub Actions | Automated CI validation |
| YAML | dbt model documentation and semantic definitions |
| SQL | Data transformations |

### Architecture

```text
             Job Scraper
                  |
                  v
             Raw Data
                  |
                  v
             DuckDB
                  |
                  v
             dbt Core
                  |
          Data Transformations
                  |
                  v
          Analytics Models
                  |
          +-------+-------+
          |               |
          v               v
      SQL Models     Semantic Layer
                          |
                          v
                      MetricFlow
                          |
                          v
                   Analytical Queries
```

MetricFlow translates metric requests into analytical queries against the underlying data warehouse.

---

## 2. Project Structure

The dbt project is located in the `analytics/` directory.

```text
dbt-duckdb-pipeline/
│
├── .venv/
│
├── analytics/
│   ├── models/
│   │   ├── schema.yml
│   │   ├── dim_time_spine.sql
│   │   ├── jobs_per_month.sql
│   │   ├── top_locations.sql
│   │   └── monthly_summary.sql
│   │
│   ├── dbt_project.yml
│   └── ...
│
├── .github/
│   └── workflows/
│
└── README.md
```

The exact list of models may evolve as the project grows.

### Main files

| File | Description |
|---|---|
| `dbt_project.yml` | Main dbt project configuration |
| `schema.yml` | Model documentation, tests, semantic model and metrics |
| `dim_time_spine.sql` | Daily date spine used by MetricFlow |
| `jobs_per_month.sql` | Monthly posting counts by role |
| `top_locations.sql` | Most frequent job posting locations |
| `monthly_summary.sql` | Monthly analytical summary |

---

## 3. Data Model

The central model is `job_postings`.

### Grain

One row represents **one scraper observation of a job posting**.

A posting can be collected multiple times. Consequently, the same `job_id` can appear in several rows.

This distinction is important:

- An observation is one record collected by the scraper.
- A job posting is identified by its `job_id`.
- The number of observations is not necessarily equal to the number of unique job postings.

### Important columns

| Column | Description |
|---|---|
| `job_id` | Identifier assigned to the job posting |
| `job_title` | Job title |
| `company_name` | Employer name |
| `job_location` | Job location |
| `job_via` | Source or platform |
| `job_posted_at` | Original publication date, stored as text |
| `job_schedule_type` | Employment schedule |
| `job_work_from_home` | Indicates whether the posting is flagged as remote |
| `search_date` | Date when the scraper collected the posting |
| `search_term` | Role or keyword used by the scraper |

### Important distinction between dates

The project contains two different date concepts.

**`search_date`**

The date on which the scraper collected the posting.

This is the current default time dimension used by MetricFlow.

**`job_posted_at`**

The original publication date provided by the source.

This column is currently stored as `VARCHAR`. It is therefore not configured as a time dimension.

The two dates must not be confused: collection date and original publication date represent different business events.

---

## 4. dbt Analytical Models

### `jobs_per_month`

Provides monthly job posting counts by search role.

Typical analytical use cases:

- Track the evolution of job postings by role.
- Compare demand between different search terms.
- Identify monthly trends.

### `top_locations`

Identifies the ten most frequent job posting locations.

Typical analytical use cases:

- Identify geographical concentrations.
- Compare job market activity across locations.

### `monthly_summary`

Provides a monthly summary containing:

- Total postings.
- Remote postings.
- Percentage of remote postings.

Typical analytical use cases:

- Monitor remote work trends.
- Compare monthly activity.
- Build dashboard indicators.

### `dim_time_spine`

A daily date dimension used by MetricFlow.

The current time spine covers:

- Start date: 2020-01-01
- End date: 2035-12-31
- Granularity: day

It provides a continuous time reference for time-based metric calculations.

---

## 5. Semantic Layer

The semantic model is defined directly in `models/schema.yml`.

There is no need to maintain a second semantic model definition in a separate `semantic_models.yml` file.

The semantic layer describes how business metrics and dimensions should be interpreted.

### Semantic model: `job_postings`

The semantic model is based on the `job_postings` dbt model.

Its primary entity is:

```yaml
primary_entity: posting_observation
```

The primary entity represents an individual scraper observation.

### Dimensions

Dimensions provide the attributes used to group and filter metrics.

The main dimensions are:

| Dimension | Type | Description |
|---|---|---|
| `job_id` | Categorical | Job posting identifier |
| `job_title` | Categorical | Job title |
| `company_name` | Categorical | Employer |
| `job_location` | Categorical | Location |
| `job_via` | Categorical | Posting source |
| `job_schedule_type` | Categorical | Employment schedule |
| `job_work_from_home` | Categorical | Remote work indicator |
| `search_term` | Categorical | Search role |
| `search_date` | Time | Scraping date |

The default aggregation time dimension is:

```yaml
agg_time_dimension: search_date
```

This means that `metric_time` refers to `search_date` for metrics using the model's default aggregation time dimension.

### Metrics

The semantic model currently exposes the following core metrics.

#### `posting_observations`

Counts the total number of scraper observations.

```yaml
- name: posting_observations
  type: simple
  agg: count
  expr: 1
```

Business meaning:

Total number of records collected by the scraper.

#### `distinct_job_ids`

Counts the number of distinct job identifiers.

```yaml
- name: distinct_job_ids
  type: simple
  agg: count_distinct
  expr: job_id
```

Business meaning:

Number of unique non-null job posting identifiers.

This metric is useful for distinguishing the number of collected observations from the number of unique postings.

#### `remote_posting_observations`

Counts observations flagged as remote.

```yaml
- name: remote_posting_observations
  type: simple
  agg: sum
  expr: "CASE WHEN job_work_from_home THEN 1 ELSE 0 END"
```

Business meaning:

Number of scraper observations where the remote work indicator is true.

### Metric interpretation

| Metric | Business meaning |
|---|---|
| `posting_observations` | Total collected observations |
| `distinct_job_ids` | Unique job identifiers |
| `remote_posting_observations` | Observations flagged as remote |

These metrics are evaluated dynamically by MetricFlow according to the requested dimensions and filters.

---

## 6. Local Installation

The project uses a Python virtual environment.

### Requirements

- Windows 11
- Git Bash
- Python
- dbt Core
- dbt-duckdb
- dbt-metricflow

The development environment has been tested with:

| Component | Version |
|---|---|
| Python | 3.14.3 |
| dbt Core | 1.12.8 |
| dbt-duckdb | 1.12.0 |
| dbt-metricflow | 0.16.0 |

### Activate the virtual environment

From the repository root:

```bash
source .venv/Scripts/activate
```

Check the Python environment:

```bash
which python
python --version
dbt --version
mf --help
```

### Configure dbt

The dbt profile is stored outside the project:

```text
~/.dbt/profiles.yml
```

The profile name used by the project is:

```yaml
analytics:
```

The profile must be configured for the DuckDB target used by the local project.

Do not commit credentials or secrets to Git.

### Configure MetricFlow environment variables

From the `analytics/` directory:

```bash
cd analytics
```

Set the project and profile paths:

```bash
export DBT_PROJECT_DIR="$PWD"
export DBT_PROFILES_DIR="$HOME/.dbt"
```

These variables tell MetricFlow where to find:

- The dbt project.
- The dbt profile configuration.

They must be set again when opening a new Git Bash session.

---

## 7. Running dbt

### Parse the project

```bash
dbt parse
```

This checks the dbt project configuration and compiles its metadata.

It is also important after changing semantic definitions.

### Build the models

```bash
dbt build
```

This runs the selected dbt models and their associated tests.

### Run tests only

```bash
dbt test
```

### Validate the Semantic Layer

```bash
mf validate-configs
```

This validates:

- Semantic model configuration.
- Dimensions.
- Entities.
- Measures.
- Metrics.
- Compatibility with the data warehouse.

A successful validation should report zero errors.

---

## 8. MetricFlow: Discovering Available Metrics and Dimensions

MetricFlow provides commands to explore the semantic model.

### List metrics

```bash
mf list metrics
```

This displays the available metrics and their dimensions.

### List dimensions

```bash
mf list dimensions
```

This displays the dimensions available for metric queries.

### List entities

```bash
mf list entities
```

This displays the entities defined in the semantic graph.

These commands are useful when discovering the available query vocabulary instead of guessing dimension names.

---

## 9. Querying Metrics with MetricFlow

MetricFlow allows users to query metrics without writing SQL manually.

The general syntax is:

```bash
mf query --metrics <metric_name>
```

To group a metric:

```bash
mf query \
  --metrics <metric_name> \
  --group-by <dimension_name>
```

### 9.1 Query the total number of observations

```bash
mf query --metrics posting_observations
```

Returns the total number of observations in the dataset.

### 9.2 Query observations by month

```bash
mf query \
  --metrics posting_observations \
  --group-by metric_time__month
```

Returns the number of observations for each month.

### 9.3 Query distinct job identifiers

```bash
mf query --metrics distinct_job_ids
```

Returns the number of unique job identifiers.

### 9.4 Query remote observations by month

```bash
mf query \
  --metrics remote_posting_observations \
  --group-by metric_time__month
```

Returns monthly counts of observations flagged as remote.

### 9.5 Query observations by company

```bash
mf query \
  --metrics posting_observations \
  --group-by posting_observation__company_name
```

Returns the number of observations per employer.

### 9.6 Query observations by location

```bash
mf query \
  --metrics posting_observations \
  --group-by posting_observation__job_location
```

Returns the number of observations per location.

### 9.7 Combine multiple dimensions

```bash
mf query \
  --metrics posting_observations \
  --group-by metric_time__month,posting_observation__company_name
```

Returns the number of observations per company and month.

---

## 10. Understanding MetricFlow Query Syntax

MetricFlow uses a naming convention to identify dimensions.

### Categorical dimensions

The general pattern is:

```text
<entity>__<dimension>
```

Examples from this project:

```text
posting_observation__company_name
posting_observation__job_title
posting_observation__job_location
posting_observation__job_id
```

The entity identifies the semantic model context, while the dimension identifies the attribute.

### Time dimensions

Time dimensions can be grouped at different granularities.

The general syntax is:

```text
metric_time__<granularity>
```

Supported granularities include:

| Syntax | Meaning |
|---|---|
| `metric_time__day` | Daily aggregation |
| `metric_time__week` | Weekly aggregation |
| `metric_time__month` | Monthly aggregation |
| `metric_time__quarter` | Quarterly aggregation |
| `metric_time__year` | Yearly aggregation |

For example:

```bash
mf query --metrics posting_observations --group-by metric_time__year
```

This returns yearly observation counts.

**Important:** `metric_time` uses the metric's configured aggregation time dimension. In this project, the default is `search_date`, not `job_posted_at`.

For additional details, consult the official MetricFlow documentation:

- https://docs.getdbt.com/docs/build/metricflow-commands
- https://docs.getdbt.com/docs/build/semantic-models
- https://docs.getdbt.com/docs/build/dimensions

---

## 11. Data Quality and Validation

Data quality is managed through dbt tests and MetricFlow validation.

### dbt tests

The project uses tests such as:

- `not_null`
- `unique`

For example, the `monthly_summary` model tests that `month` is unique and not null.

### Semantic validation

Run:

```bash
mf validate-configs
```

This checks the semantic definitions against the actual warehouse.

A successful validation is essential before relying on metric query results.

### Important data type consideration

The `job_posted_at` column is currently a string.

MetricFlow cannot safely generate date granularities from this column without an appropriate date conversion.

For now:

- Use `search_date` for time-based queries.
- Preserve `job_posted_at` as the original source value.
- Introduce a separate parsed date column if publication-date analysis is required in the future.

This avoids silently confusing collection dates with publication dates.

---

## 12. Continuous Integration

GitHub Actions is used to automate project validation.

The CI workflow should execute dbt commands in the correct project directory and use a CI-specific profile.

A typical validation command is:

```bash
uv run dbt build --profiles-dir ../ci
```

The CI environment must contain:

- The correct dbt dependencies.
- The DuckDB adapter.
- The project files.
- A valid CI profile.
- A single definition of the `job_postings` semantic model.

The semantic model is defined in `models/schema.yml`. A duplicate definition in another YAML file will cause a compilation error.

---

## 13. Current Limitations

The current architecture is designed for local analytical development.

### Local MetricFlow queries

MetricFlow can query the configured DuckDB warehouse locally.

### No hosted Semantic Layer API

This project does not currently use dbt Cloud's hosted Semantic Layer API.

Local MetricFlow querying should not be confused with a centrally hosted API available to external applications.

### No dedicated BI integration yet

The metrics can be queried from the command line.

A future integration with a BI tool or application could provide access to these metrics for business users.

### Publication date analysis

Publication-date analysis requires converting `job_posted_at` into a valid date type while preserving the original source value.

---

## 14. Future Improvements

Potential next steps include:

1. Parse `job_posted_at` into a dedicated date column.
2. Add publication-date-based metrics.
3. Add more semantic dimensions and business metrics.
4. Improve data quality tests.
5. Connect a BI tool such as Metabase or Power BI.
6. Automate data refreshes.
7. Provide a controlled interface for business users to explore metrics.
8. Add documentation and examples for common analytical questions.

---

## 15. Useful Commands Reference

| Task | Command |
|---|---|
| Activate environment | `source .venv/Scripts/activate` |
| Check dbt | `dbt --version` |
| Check MetricFlow | `mf --help` |
| Parse project | `dbt parse` |
| Build models | `dbt build` |
| Run tests | `dbt test` |
| Validate semantics | `mf validate-configs` |
| List metrics | `mf list metrics` |
| List dimensions | `mf list dimensions` |
| List entities | `mf list entities` |
| Query a metric | `mf query --metrics posting_observations` |
| Query by month | `mf query --metrics posting_observations --group-by metric_time__month` |

---

## 16. Conclusion

This project demonstrates an end-to-end local analytics workflow built around dbt and DuckDB.

dbt provides the transformation and testing framework, while MetricFlow adds a semantic layer that defines reusable business metrics and makes them queryable through a consistent interface.

The distinction between scraper observations and unique job postings is central to the analytical model.

By defining this logic once in the semantic layer, the project creates a foundation for consistent reporting, reusable metrics, and future BI integrations.

**Project status:** Local dbt and MetricFlow setup validated against DuckDB. Further development can focus on publication-date analysis and downstream consumption of metrics.