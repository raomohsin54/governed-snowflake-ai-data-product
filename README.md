# Governed Snowflake AI Data Product

## Project Overview

This project demonstrates a future-facing Snowflake AI data product pattern that combines governed structured analytics with document-grounded AI search.

It builds on trusted logistics analytics mart tables from a previous dbt + Snowflake project and adds a governed semantic and AI consumption layer using Snowflake Cortex capabilities.

The goal is not just to build a chatbot. The goal is to show how trusted data, governed metrics, enterprise documents, and AI can be combined into a controlled business-facing data product.

## What This Project Demonstrates

This project demonstrates:

* Governed structured analytics using a Snowflake Semantic View
* Business metric access through controlled analytics procedures
* Document-grounded Q&A using Cortex Search
* Cortex LLM-based answer generation with source grounding
* Combined analytics and policy reasoning
* Streamlit business-facing AI assistant
* Verified business questions and AI evaluation result logging
* Reusable Snowflake stored procedures for routing and answering questions

## Business Use Case

The project simulates a logistics analytics and operations support use case.

Business users can ask questions such as:

* Which ship modes have the highest late shipment rate?
* What evidence is required before a finance adjustment is approved?
* What should happen if proof of delivery is missing?
* Which ship modes have the highest late shipment rate and what policy applies to late shipment escalation?

The assistant routes each question to the correct governed backend pattern:

* Structured analytics questions use governed metrics from the Semantic View.
* Policy questions use Cortex Search over operational policy documents.
* Combined questions use both structured analytics and policy-grounded context.

## Architecture

```text
Trusted Snowflake Mart Tables
        ↓
Project 2 RAW Views
        ↓
Governed Analytics View
        ↓
Snowflake Semantic View
        ↓
Structured Analytics Q&A

Operational Policy Documents
        ↓
Policy Document Table
        ↓
Document Chunking Table
        ↓
Cortex Search Service
        ↓
Document-grounded Policy Q&A

Semantic Metrics + Policy Retrieval
        ↓
Cortex LLM Synthesis
        ↓
Combined Analytics + Policy Answer

Structured Q&A + Policy Q&A + Combined Q&A
        ↓
Router Procedure
        ↓
Streamlit AI Assistant
        ↓
Business-facing AI Data Product
```

## Project Screenshots

### Streamlit AI Assistant Home

![Streamlit home](screenshots/01_streamlit_home.png)

### Structured Analytics Answer

![Structured analytics answer](screenshots/02_structured_analytics_answer.png)

### Policy Search Answer

![Policy search answer](screenshots/03_policy_search_answer.png)

### Combined Analytics and Policy Answer

![Combined answer](screenshots/04_combined_answer.png)

### Routed Assistant Answer

![Routed assistant answer](screenshots/05_routed_assistant_answer.png)

### Cortex Search Service

![Cortex Search service](screenshots/06_cortex_search_service.png)

## Core Components

### 1. Trusted Analytics Layer

The project reuses trusted logistics-style mart tables from a previous dbt + Snowflake analytics engineering project:

* `FCT_ORDER_LINE_ITEMS`
* `DIM_CUSTOMERS`
* `DIM_SUPPLIERS`
* `DIM_PARTS`
* `DIM_GEOGRAPHY`

These tables are exposed into this project through RAW views in:

```text
AI_DATA_PRODUCT_DEV.RAW
```

### 2. Governed Analytics View

A governed analytics view joins the fact and dimension tables into a business-friendly analytics layer:

```text
AI_DATA_PRODUCT_DEV.SEMANTIC.VW_LOGISTICS_ORDER_ANALYTICS
```

This view exposes fields such as:

* Customer region
* Supplier region
* Market segment
* Ship mode
* Net item revenue
* Gross item revenue
* Late shipment count
* Order line count
* Days to ship
* Days from order to receipt

### 3. Snowflake Semantic View

A Snowflake Semantic View defines governed metrics and dimensions for structured analytics.

Example governed metrics:

* `total_net_revenue`
* `total_gross_revenue`
* `late_shipments`
* `late_shipment_rate`
* `avg_days_to_ship`
* `avg_days_order_to_receipt`

Example dimensions:

* `customer_region`
* `customer_nation`
* `market_segment`
* `supplier_name`
* `supplier_region`
* `ship_mode`
* `order_priority`

### 4. Cortex Search for Policy Documents

Operational policy documents are loaded into Snowflake, split into searchable chunks, and indexed using Cortex Search.

Policy documents include:

* Delivery Exception Policy
* Finance Adjustment Policy
* Late Shipment Escalation SOP
* Proof of Delivery Policy

The Cortex Search service retrieves relevant policy chunks for grounded answers.

### 5. Grounded Policy Q&A

The policy Q&A procedure uses:

```text
Cortex Search → Retrieved context → Cortex LLM → Source-grounded answer
```

Example question:

```text
What evidence is required before a finance adjustment is approved?
```

Expected source:

```text
Finance Adjustment Policy
```

### 6. Structured Analytics Q&A

Structured analytics questions are answered through governed Semantic View metrics.

Example question:

```text
Which ship modes have the highest late shipment rate?
```

The answer uses:

* Governed metric: `late_shipment_rate`
* Governed metric: `late_shipments`
* Dimension: `ship_mode`

### 7. Combined Analytics + Policy Answer

Combined questions use both structured metrics and policy retrieval.

Example question:

```text
Which ship modes have the highest late shipment rate and what policy applies to late shipment escalation?
```

The assistant combines:

* Ship mode late shipment rates from the Semantic View
* Escalation rules from the Late Shipment Escalation SOP

### 8. Routed AI Assistant

A single router procedure routes questions to the correct backend:

* Structured Analytics
* Policy Search
* Combined Analytics and Policy

Main router:

```text
AI_DATA_PRODUCT_DEV.EVALUATION.ASK_LOGISTICS_AI_ASSISTANT
```

### 9. Streamlit AI Assistant

The Streamlit app provides four tabs:

* Structured Analytics
* Policy Search
* Combined Answer
* Routed Assistant

It also displays:

* Verified business questions
* AI answer evaluation results

## Evaluation Framework

The project includes an evaluation layer for AI answer testing.

### Verified Business Questions

The verified questions table defines approved business questions, expected source objects, expected metrics, expected dimensions, and review notes.

Example question types:

* Structured Analytics
* Policy Search
* Combined Analytics and Policy

### AI Answer Evaluation Results

The evaluation results table records:

* Question ID
* Question text
* Generated answer
* Expected source object
* Evaluation status
* Review notes
* Evaluation timestamp

This demonstrates the future testing pattern for AI data products: not only testing tables, but also testing whether AI answers are grounded, governed, and reviewable.

## Key Snowflake Objects

### Database

```text
AI_DATA_PRODUCT_DEV
```

### Schemas

```text
RAW
DOCS
SEMANTIC
APP
EVALUATION
```

### Main Tables and Views

```text
DOCS.POLICY_DOCUMENTS
DOCS.POLICY_DOCUMENT_CHUNKS
SEMANTIC.VW_LOGISTICS_ORDER_ANALYTICS
EVALUATION.VERIFIED_BUSINESS_QUESTIONS
EVALUATION.AI_ANSWER_EVALUATION_RESULTS
```

### Cortex Search Service

```text
DOCS.POLICY_SEARCH_SERVICE
```

### Semantic View

```text
SEMANTIC.LOGISTICS_ANALYTICS_SEMANTIC_VIEW
```

### Stored Procedures

```text
DOCS.ASK_POLICY_QUESTION
SEMANTIC.ASK_STRUCTURED_ANALYTICS
EVALUATION.ASK_COMBINED_ANALYTICS_AND_POLICY
EVALUATION.ASK_LOGISTICS_AI_ASSISTANT
```

### Streamlit App

```text
APP.GOVERNED_LOGISTICS_AI_ASSISTANT
```

## Example Results

### Structured Analytics Result

Question:

```text
Which ship modes have the highest late shipment rate?
```

Example answer:

```text
MAIL: late shipment rate 50.48% (432,822 late shipments)
TRUCK: late shipment rate 50.46% (432,418 late shipments)
REG AIR: late shipment rate 50.42% (432,071 late shipments)
```

### Policy Search Result

Question:

```text
What evidence is required before a finance adjustment is approved?
```

Example source:

```text
Finance Adjustment Policy
```

### Combined Answer Result

Question:

```text
Which ship modes have the highest late shipment rate and what policy applies to late shipment escalation?
```

Example answer combines:

* Top ship modes by late shipment rate
* Late Shipment Escalation SOP
* Escalation triggers
* Required escalation details

## Tech Stack

* Snowflake
* Snowflake Cortex
* Cortex Search
* Cortex LLM
* Snowflake Semantic View
* Snowflake Streamlit
* SQL
* GitHub
* AI evaluation patterns
* Governed analytics architecture

## Project Outcome

This project demonstrates how to build a governed Snowflake AI data product that combines:

* Trusted structured data
* Governed business metrics
* Semantic modelling
* Document-grounded retrieval
* Cortex LLM answer generation
* Business-facing Streamlit experience
* Verified business questions
* AI answer evaluation logging

It shows a future-facing enterprise pattern where AI does not answer from raw tables or ungrounded prompts, but from governed metrics and source-grounded enterprise documents.

## Author

Mohsin Mukhtiar
