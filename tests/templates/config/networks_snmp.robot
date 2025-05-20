
*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains %}
{% for organization in domain.organizations %}
{% for network in organization.networks %}

{% set snmp = network.snmp %}
Verify {{ organization.name }}/networks/{{ network.name }}/snmp/access{% if snmp.access is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/snmp   ['{{ organization.name }}', '{{ network.name }}']   snmp
    Should Be Equal As Strings   ${snmp}[access]   {{ snmp.access }}

{% else %}
    Skip    snmp.access is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/snmp/users{% if snmp.users is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/snmp   ['{{ organization.name }}', '{{ network.name }}']   snmp
    ${evaluated}=    Evaluate    {{ snmp.users }}
    ${validated}=    Validate Subset     ${snmp}[users]    ${evaluated}
    Should Be True   ${validated}

{% else %}
    Skip    snmp.users is not defined
{% endif %}


{% endfor %}
{% endfor %}
{% endfor %}
