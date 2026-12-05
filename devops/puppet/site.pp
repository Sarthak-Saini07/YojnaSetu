# ==============================================================================
# YojnaSetu App Server - Standalone Puppet Compliance Manifest
# ==============================================================================
# Enforces baseline system compliance: Nginx web server, UFW firewall package,
# and an authorized access banner (/etc/motd).

# 1. Ensure Nginx package is installed
package { 'nginx':
  ensure => installed,
}

# 2. Ensure Nginx service is running and enabled on boot
service { 'nginx':
  ensure  => running,
  enable  => true,
  require => Package['nginx'],
}

# 3. Enforce custom login banner at /etc/motd
file { '/etc/motd':
  ensure  => file,
  content => "Authorized Access Only - Managed by Puppet - YojnaSetu App Node\n",
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
}

# 4. Ensure UFW firewall package is installed
package { 'ufw':
  ensure => installed,
}

