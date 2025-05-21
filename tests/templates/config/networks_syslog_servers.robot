
*** Settings ***
Library    String
Library    ../myutils.py

*** Test Cases ***
{% for domain in meraki.domains %}
{% for organization in domain.organizations %}
{% for network in organization.networks %}

{% set syslog_servers = network.syslog_servers %}
Verify {{ organization.name }}/networks/{{ network.name }}/syslog_servers{% if syslog_servers is defined %}
    [Setup]   Get Meraki Data   /networks/{networkId}/syslogServers   ['{{ organization.name }}', '{{ network.name }}', '{{ syslog_server.name }}']   syslog_servers
    ${evaluated}=    Evaluate    {{ syslog_servers }}
    ${validated}=    Validate Subset     ${syslog_servers}[servers]    ${evaluated}
    Should Be True   ${validated}

{% else %}
    Skip    syslog_servers is not defined
{% endif %}


{% endfor %}
{% endfor %}
{% endfor %}
