
*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains %}
{% for organization in domain.organizations %}
{% for network in organization.networks %}

{% set switch_mtu = network.switch.mtu %}
Verify {{ organization.name }}/networks/{{ network.name }}/switch_mtu/default_mtu_size{% if switch_mtu.default_mtu_size is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/switch/mtu   ['{{ organization.name }}', '{{ network.name }}', '{{ switch_mtu.name }}']   switch_mtu
    Should Be Equal As Strings   ${switch_mtu}[defaultMtuSize]   {{ switch_mtu.default_mtu_size }}

{% else %}
    Skip    switch_mtu.default_mtu_size is not defined
{% endif %}


{% endfor %}
{% endfor %}
{% endfor %}
