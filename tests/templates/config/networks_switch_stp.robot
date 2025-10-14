
*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains | default([], true) %}
{% for organization in domain.organizations | default([], true) %}
{% for network in organization.networks | default([], true) %}

{% set switch_stp = network.switch.stp | default({}, true) %}
Verify {{ organization.name }}/networks/{{ network.name }}/switch_stp/rstp{% if switch_stp.rstp is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/switch/stp   ['{{ organization.name }}', '{{ network.name }}']   switch_stp
    Should Be Equal As Strings   ${switch_stp}[rstpEnabled]   {{ switch_stp.rstp }}

{% else %}
    Skip    switch_stp.rstp is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/switch_stp/stp_bridge_priority{% if switch_stp.stp_bridge_priority is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/switch/stp   ['{{ organization.name }}', '{{ network.name }}']   switch_stp
    ${evaluated}=    Evaluate    {{ switch_stp.stp_bridge_priority }}
    ${validated}=    Validate Subset     ${switch_stp}[stpBridgePriority]    ${evaluated}
    Should Be True   ${validated}

{% else %}
    Skip    switch_stp.stp_bridge_priority is not defined
{% endif %}


{% endfor %}
{% endfor %}
{% endfor %}
