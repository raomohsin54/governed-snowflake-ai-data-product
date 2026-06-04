import streamlit as st
from snowflake.snowpark.context import get_active_session

st.set_page_config(
    page_title="Governed Logistics AI Assistant",
    page_icon="🚚",
    layout="wide"
)

session = get_active_session()

st.title("Governed Logistics AI Assistant")
st.caption(
    "Snowflake AI data product using Semantic View, Cortex Search, Cortex LLM, and governed routing."
)

st.markdown("""
This app demonstrates a governed AI assistant pattern:

- **Structured analytics** questions use governed metrics from a Snowflake Semantic View.
- **Policy questions** use Cortex Search over operational policy documents.
- **Combined questions** use both structured analytics and policy grounding.
- **Routed assistant** chooses the backend pattern based on the question.
""")

tab1, tab2, tab3, tab4 = st.tabs([
    "Structured Analytics",
    "Policy Search",
    "Combined Answer",
    "Routed Assistant"
])

with tab1:
    st.subheader("Structured Analytics Q&A")
    structured_question = st.text_area(
        "Ask a structured analytics question",
        value="Which ship modes have the highest late shipment rate?",
        key="structured_question"
    )

    if st.button("Ask Structured Analytics", key="ask_structured"):
        with st.spinner("Running governed semantic analytics..."):
            result = session.sql(
                "CALL AI_DATA_PRODUCT_DEV.SEMANTIC.ASK_STRUCTURED_ANALYTICS(?)",
                params=[structured_question]
            ).collect()[0][0]
            st.markdown(result)

with tab2:
    st.subheader("Policy Search Q&A")
    policy_question = st.text_area(
        "Ask a policy question",
        value="What evidence is required before a finance adjustment is approved?",
        key="policy_question"
    )

    if st.button("Ask Policy Search", key="ask_policy"):
        with st.spinner("Retrieving policy context with Cortex Search..."):
            result = session.sql(
                "CALL AI_DATA_PRODUCT_DEV.DOCS.ASK_POLICY_QUESTION(?)",
                params=[policy_question]
            ).collect()[0][0]
            st.markdown(result)

with tab3:
    st.subheader("Combined Analytics + Policy Q&A")
    combined_question = st.text_area(
        "Ask a combined question",
        value="Which ship modes have the highest late shipment rate and what policy applies to late shipment escalation?",
        key="combined_question"
    )

    if st.button("Ask Combined Assistant", key="ask_combined"):
        with st.spinner("Combining governed metrics with policy grounding..."):
            result = session.sql(
                "CALL AI_DATA_PRODUCT_DEV.EVALUATION.ASK_COMBINED_ANALYTICS_AND_POLICY(?)",
                params=[combined_question]
            ).collect()[0][0]
            st.markdown(result)

with tab4:
    st.subheader("Routed AI Assistant")
    routed_question = st.text_area(
        "Ask any approved logistics analytics or policy question",
        value="Which ship modes have the highest late shipment rate?",
        key="routed_question"
    )

    if st.button("Ask Routed Assistant", key="ask_routed"):
        with st.spinner("Selecting governed route and generating answer..."):
            result = session.sql(
                "CALL AI_DATA_PRODUCT_DEV.EVALUATION.ASK_LOGISTICS_AI_ASSISTANT(?)",
                params=[routed_question]
            ).collect()[0][0]
            st.markdown(result)

st.divider()

st.subheader("Verified Business Questions")

verified_questions = session.sql("""
    SELECT
        QUESTION_ID,
        QUESTION_TYPE,
        QUESTION_TEXT,
        EXPECTED_SOURCE_OBJECT
    FROM AI_DATA_PRODUCT_DEV.EVALUATION.VERIFIED_BUSINESS_QUESTIONS
    ORDER BY QUESTION_ID
""").to_pandas()

st.dataframe(verified_questions, use_container_width=True)

st.subheader("Evaluation Results")

evaluation_results = session.sql("""
    SELECT
        QUESTION_ID,
        QUESTION_TYPE,
        EVALUATION_STATUS,
        REVIEW_NOTES,
        EVALUATED_AT
    FROM AI_DATA_PRODUCT_DEV.EVALUATION.AI_ANSWER_EVALUATION_RESULTS
    ORDER BY EVALUATED_AT DESC
""").to_pandas()

st.dataframe(evaluation_results, use_container_width=True)