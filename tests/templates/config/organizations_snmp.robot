
*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains %}
{% for organization in domain.organizations %}

{% set snmp = organization.snmp %}
Verify {{ organization.name }}/snmp/v2c{% if snmp.v2c is defined %}
    [Setup]   Get Meraki Data   /organizations/{organizationId}/snmp   ['{{ organization.name }}']   snmp
    Should Be Equal As Strings   ${snmp}[v2cEnabled]   {{ snmp.v2c }}

{% else %}
    Skip    snmp.v2c is not defined
{% endif %}
Verify {{ organization.name }}/snmp/v3{% if snmp.v3 is defined %}
    [Setup]   Get Meraki Data   /organizations/{organizationId}/snmp   ['{{ organization.name }}']   snmp
    Should Be Equal As Strings   ${snmp}[v3Enabled]   {{ snmp.v3 }}

{% else %}
    Skip    snmp.v3 is not defined
{% endif %}
Verify {{ organization.name }}/snmp/v3_auth_mode{% if snmp.v3_auth_mode is defined %}
    [Setup]   Get Meraki Data   /organizations/{organizationId}/snmp   ['{{ organization.name }}']   snmp
    Should Be Equal As Strings   ${snmp}[v3AuthMode]   {{ snmp.v3_auth_mode }}

{% else %}
    Skip    snmp.v3_auth_mode is not defined
{% endif %}
Verify {{ organization.name }}/snmp/v3_priv_mode{% if snmp.v3_priv_mode is defined %}
    [Setup]   Get Meraki Data   /organizations/{organizationId}/snmp   ['{{ organization.name }}']   snmp
    Should Be Equal As Strings   ${snmp}[v3PrivMode]   {{ snmp.v3_priv_mode }}

{% else %}
    Skip    snmp.v3_priv_mode is not defined
{% endif %}
Verify {{ organization.name }}/snmp/peer_ips{% if snmp.peer_ips is defined %}
    [Setup]   Get Meraki Data   /organizations/{organizationId}/snmp   ['{{ organization.name }}']   snmp
    ${evaluated}=    Evaluate    {{ snmp.peer_ips }}
    ${validated}=    Validate Subset     ${snmp}[peerIps]    ${evaluated}
    Should Be True   ${validated}

{% else %}
    Skip    snmp.peer_ips is not defined
{% endif %}

{% endfor %}
{% endfor %}
