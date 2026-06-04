# Architecture Notes

## Why this project exists

Traditional analytics projects focus on tables, dashboards, and reports. Future-facing AI data products require an additional governed layer that allows AI systems to safely reason over business metrics and enterprise documents.

This project demonstrates that pattern in Snowflake.

## Key design principle

AI should not answer directly from raw tables.

Instead:

1. Structured data should be exposed through governed metrics and semantic definitions.
2. Unstructured documents should be retrieved through source-grounded search.
3. The AI interface should show enough context for business users to trust the response.

## Architecture Pattern

```text
Trusted Data Products
        ↓
Semantic Definitions
        ↓
Natural Language Analytics

Trusted Documents
        ↓
Cortex Search
        ↓
Source-grounded Answers

Analytics + Documents
        ↓
Business AI Assistant