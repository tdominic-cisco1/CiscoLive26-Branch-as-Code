*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains | default([], true) %}
{% for organization in domain.organizations | default([], true) %}
{% for network in organization.networks | default([], true) %}

{% set appliance_traffic_shaping = network.appliance.traffic_shaping | default({}, true) %}
{% set uplink_bandwidth_limits = appliance_traffic.uplink_bandwidth_limits | default({}, true) %}

{% for interface, limits in uplink_bandwidth_limits.items() %}
Verify {{ organization.name }}/networks/{{ network.name }}/appliance.traffic_shaping.uplink_bandwidth_limits/{{ interface }}
{% if limits is not none %}

    [Setup]   Get Meraki Data   /networks/{networkId}/appliance/trafficShaping/uplinkBandwidth   ['{{ organization.name }}', '{{ network.name }}']   appliance_traffic_shaping_uplink_bandwidth

    # Evaluate expected limits from config
    ${evaluated}=    Evaluate    {{ limits }}

    # Skip if actual interface is not configured in API
    ${actual_interface}=    Get From Dictionary    ${appliance_traffic_shaping_uplink_bandwidth}[bandwidthLimits]    {{ interface }}    default=None
    Run Keyword If    '${actual_interface}' == 'None'    Skip    Interface {{ interface }} is not configured

    # Normalize actual values: convert None to 0
    ${actual}=    Set Variable If    ${actual_interface} is None    0    ${actual_interface}

    # Normalize expected values: convert None or "0" to 0
    ${expected}=    Set Variable If    ${evaluated} in [None, "0"]    0    ${evaluated}

    # Validate
    ${validated}=    Validate Subset     ${actual}    ${expected}
    Should Be True   ${validated}

{% else %}
    Skip    Interface {{ interface }} is not defined in template
{% endif %}
{% endfor %}

{% endfor %}
{% endfor %}
{% endfor %}
