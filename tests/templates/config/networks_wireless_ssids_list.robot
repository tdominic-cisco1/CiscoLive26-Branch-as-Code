
*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains %}
{% for organization in domain.organizations %}
{% for network in organization.networks %}
{% for wireless_ssid in network.wireless.ssids %}

Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//number{% if wireless_ssid.ssid_number is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[number]   {{ wireless_ssid.ssid_number }}

{% else %}
    Skip    wireless_ssid.ssid_number is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//name{% if wireless_ssid.name is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[name]   {{ wireless_ssid.name }}

{% else %}
    Skip    wireless_ssid.name is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//splash_page{% if wireless_ssid.splash_page is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[splashPage]   {{ wireless_ssid.splash_page }}

{% else %}
    Skip    wireless_ssid.splash_page is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//per_client_bandwidth_limit_up{% if wireless_ssid.per_client_bandwidth_limit_up is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[perClientBandwidthLimitUp]   {{ wireless_ssid.per_client_bandwidth_limit_up }}

{% else %}
    Skip    wireless_ssid.per_client_bandwidth_limit_up is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//per_client_bandwidth_limit_down{% if wireless_ssid.per_client_bandwidth_limit_down is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[perClientBandwidthLimitDown]   {{ wireless_ssid.per_client_bandwidth_limit_down }}

{% else %}
    Skip    wireless_ssid.per_client_bandwidth_limit_down is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//per_ssid_bandwidth_limit_up{% if wireless_ssid.per_ssid_bandwidth_limit_up is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[perSsidBandwidthLimitUp]   {{ wireless_ssid.per_ssid_bandwidth_limit_up }}

{% else %}
    Skip    wireless_ssid.per_ssid_bandwidth_limit_up is not defined
{% endif %}
Verify {{ organization.name }}/networks/{{ network.name }}/wireless.ssids/{{ wireless_ssid.name }}//per_ssid_bandwidth_limit_down{% if wireless_ssid.per_ssid_bandwidth_limit_down is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/wireless/ssids/{number}   ['{{ organization.name }}', '{{ network.name }}', '{{ wireless_ssid.name }}']   wireless_ssid
    Should Be Equal As Strings   ${wireless_ssid}[perSsidBandwidthLimitDown]   {{ wireless_ssid.per_ssid_bandwidth_limit_down }}

{% else %}
    Skip    wireless_ssid.per_ssid_bandwidth_limit_down is not defined
{% endif %}

{% endfor %}

{% endfor %}
{% endfor %}
{% endfor %}
