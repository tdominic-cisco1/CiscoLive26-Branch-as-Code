*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains | default([], true) %}
{% for organization in domain.organizations | default([], true) %}
{% for network in organization.networks | default([], true) %}

{% set appliance_traffic_shaping_uplink_bandwidth_limits = network.appliance.traffic_shaping.uplink_bandwidth_limits | default({}, true) %}
Verify {{ organization.name }}/networks/{{ network.name }}/appliance.traffic_shaping.uplink_bandwidth_limits
{% if appliance_traffic_shaping_uplink_bandwidth_limits is not none %}

    [Setup]   Get Meraki Data   /networks/{networkId}/appliance/trafficShaping/uplinkBandwidth   ['{{ organization.name }}', '{{ network.name }}']   appliance_traffic_shaping_uplink_bandwidth

    # Evaluate expected limits from config
    ${evaluated}=    Evaluate    {{ appliance_traffic_shaping_uplink_bandwidth_limits }}

    # Normalize actual values: convert None to 0
    ${actual}=    Set Variable If    ${appliance_traffic_shaping_uplink_bandwidth}[bandwidthLimits] is None    0    ${appliance_traffic_shaping_uplink_bandwidth}[bandwidthLimits]

    # Normalize expected values: convert None or "0" to integer 0
    ${expected}=    Set Variable If    ${evaluated} in [None, "0"]    0    ${evaluated}

    # Validate
    ${validated}=    Validate Subset     ${actual}    ${expected}
    Should Be True   ${validated}

{% else %}
    Skip    appliance.traffic_shaping.uplink_bandwidth_limits is not defined
{% endif %}

{% endfor %}
{% endfor %}
{% endfor %}
