USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE DATABASE AI_DATA_PRODUCT_DEV;
USE SCHEMA DOCS;

TRUNCATE TABLE POLICY_DOCUMENTS;

INSERT INTO POLICY_DOCUMENTS (
    DOCUMENT_ID,
    DOCUMENT_NAME,
    DOCUMENT_TYPE,
    DOCUMENT_TEXT
)
SELECT
    'DOC_001',
    'Delivery Exception Policy',
    'Policy',
    $$
# Delivery Exception Policy

## Purpose

This policy defines how delivery exceptions must be recorded, reviewed, and resolved in logistics operations.

A delivery exception occurs when the actual delivery outcome does not match the planned delivery instruction, customer requirement, or operational schedule.

## Common delivery exception types

Delivery exceptions include:

- Customer not available at delivery location
- Incorrect delivery address
- Damaged goods identified before or during delivery
- Partial delivery
- Refused delivery
- Delivery completed outside the agreed delivery window
- Required proof of delivery not captured
- Driver unable to access delivery site
- Safety concern at delivery location

## Recording requirements

Every delivery exception must include:

- Order or consignment reference
- Delivery date
- Driver or carrier identifier
- Customer or site name
- Exception type
- Free-text explanation
- Supporting evidence where available
- Timestamp of exception capture

## Review process

Delivery exceptions must be reviewed by operations before finance adjustment or customer escalation.

The reviewer must confirm:

- The exception type is valid
- The explanation is complete
- Supporting evidence exists where required
- The exception is linked to the correct order or delivery record
- The exception has not already been resolved

## Resolution categories

Each delivery exception should be assigned one of the following resolution categories:

- No action required
- Reattempt delivery
- Customer follow-up required
- Finance adjustment required
- Compliance review required
- Escalate to operations manager

## Governance notes

Exceptions should not be deleted after resolution. The original exception record, reviewer decision, and resolution outcome must remain available for audit.

If the exception impacts invoice value, the record must be linked to the finance adjustment process.
$$
UNION ALL
SELECT
    'DOC_002',
    'Finance Adjustment Policy',
    'Policy',
    $$
# Finance Adjustment Policy

## Purpose

This policy defines the required controls for finance adjustments related to logistics operations.

Finance adjustments may be required when operational events affect invoice value, customer charges, driver pay, or supplier payments.

## When finance adjustment is required

A finance adjustment may be required for:

- Late delivery penalty
- Missed delivery
- Reattempt delivery
- Fuel levy correction
- Incorrect rate card application
- Manual charge correction
- Approved waiting time
- Cancelled job after dispatch
- Damaged goods handling charge
- Customer-approved surcharge

## Required evidence

Before a finance adjustment is approved, the following evidence must be available:

- Original order or consignment reference
- Operational event or exception record
- Adjustment reason
- Calculated adjustment amount
- Person requesting the adjustment
- Person approving the adjustment
- Approval timestamp
- Supporting document or comment where applicable

## Approval rules

Finance adjustments must not be approved by the same person who requested the adjustment.

Adjustments above the configured approval threshold must be reviewed by a finance manager.

Any adjustment linked to compliance or safety events must also be reviewed by operations management.

## Audit requirements

Every finance adjustment must retain:

- Original calculated amount
- Final approved amount
- Adjustment reason
- Approval status
- Approval timestamp
- User who approved the adjustment
- Change history

Finance adjustments must be traceable back to the operational source event.

## Rejection criteria

A finance adjustment should be rejected if:

- The operational event cannot be verified
- The adjustment reason is missing
- Required supporting evidence is absent
- The amount does not align with the approved rate card
- The requester and approver are the same person
$$
UNION ALL
SELECT
    'DOC_003',
    'Late Shipment Escalation SOP',
    'SOP',
    $$
# Late Shipment Escalation SOP

## Purpose

This SOP defines how late shipment events should be reviewed and escalated.

A shipment is considered late when the actual ship date is later than the committed ship date or when the delivery outcome falls outside the agreed service window.

## Late shipment review

Late shipment events should be reviewed daily by operations.

The review should consider:

- Customer priority
- Region or depot
- Supplier or carrier involved
- Shipment mode
- Number of days late
- Whether the delay was caused by internal operations, supplier delay, customer availability, or external factors

## Escalation triggers

A late shipment must be escalated when:

- The shipment is more than 2 days late
- The customer is marked as high priority
- The same supplier has repeated late shipments
- The same region has increasing late shipment rate
- The late shipment impacts invoice value
- The late shipment has a compliance or safety impact

## Escalation levels

Level 1: Operations team review  
Level 2: Operations manager review  
Level 3: Finance and customer service review  
Level 4: Executive review for repeated systemic issues

## Required escalation details

Each escalation must include:

- Order or shipment reference
- Customer name or customer segment
- Supplier or carrier
- Region
- Ship mode
- Committed ship date
- Actual ship date
- Number of days late
- Root cause category
- Recommended action

## Resolution actions

Possible resolution actions include:

- Customer communication
- Supplier performance review
- Finance adjustment review
- Delivery reattempt planning
- Route or depot process review
- No action required after review
$$
UNION ALL
SELECT
    'DOC_004',
    'Proof of Delivery Policy',
    'Policy',
    $$
# Proof of Delivery Policy

## Purpose

This policy defines the proof of delivery requirements for logistics operations.

Proof of delivery is required to confirm that goods were delivered according to customer, operational, and finance requirements.

## Acceptable proof of delivery

Acceptable proof of delivery may include:

- Customer signature
- Driver confirmation
- Timestamped delivery record
- Photo evidence
- GPS arrival and departure record
- Electronic proof of delivery event
- Scanned delivery document

## Required fields

A proof of delivery record should include:

- Order or consignment reference
- Delivery date and time
- Delivery location
- Customer or receiver name
- Driver or carrier identifier
- Proof type
- Capture timestamp
- Exception flag where applicable

## Missing proof of delivery

If proof of delivery is missing, the delivery must be flagged for review.

Missing proof of delivery may require:

- Driver follow-up
- Customer confirmation
- GPS event review
- Document search
- Finance hold
- Compliance review

## Finance impact

Invoices should not be finalised for deliveries requiring proof of delivery until the proof has been captured or an authorised exception has been approved.

If proof of delivery is unavailable but the delivery can be verified through other evidence, the reviewer must document the reason for approval.

## Audit requirements

Proof of delivery records must be retained and linked to the related delivery, invoice, and exception records.

Manual updates to proof of delivery status must include user, timestamp, reason, and approval status.
$$;