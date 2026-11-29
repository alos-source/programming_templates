*** Settings ***
Documentation     Acceptance test suite template for larger end-to-end or system workflows.
...               Keep complex logic in Python keyword libraries or .resource files.
Resource          ../resources/common.resource
Suite Setup       Initialize Test Environment
Suite Teardown    Cleanup Test Environment
Test Teardown     Reset Test State


*** Variables ***
${EXPECTED_STATUS}    OK


*** Test Cases ***
Workflow Succeeds With Valid Input
    [Documentation]    Verifies the end-to-end happy path across system boundaries.
    [Tags]    smoke    acceptance
    ${workspace}=    Create Sample Workspace
    ${result}=       Run Target Workflow    ${workspace}
    Should Be Equal As Strings    ${result.status}    ${EXPECTED_STATUS}

Workflow Rejects Missing Input Gracefully
    [Documentation]    Verifies clear error reporting when required input is missing.
    [Tags]    negative    acceptance
    ${result}=    Run Target Workflow Expecting Failure    missing_file.json
    Should Contain    ${result.error}    not found
