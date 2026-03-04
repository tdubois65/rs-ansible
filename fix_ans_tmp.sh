#!/bin/bash
# quick fix for breakage when troubleshooting rsync ansible wrapper

#servers=("dirserv-001.iad3.staging.cidm.rackspace.net" "dirserv-002.iad3.staging.cidm.rackspace.net" "dirserv-003.iad3.staging.cidm.rackspace.net" "dirserv-004.iad3.staging.cidm.rackspace.net")
servers=("dirserv-001.lon3.staging.cidm.rackspace.net" "dirserv-002.lon3.staging.cidm.rackspace.net" "dirserv-003.lon3.staging.cidm.rackspace.net" "dirserv-004.lon3.staging.cidm.rackspace.net")
servers=("idmsync-001.lon3.staging.cidm.rackspace.net")

read -s -p "Enter SSH Password: " sshpassword
echo

read -s -p "Enter SUDO Password: " sudopassword
echo

for server in "${servers[@]}"
do
  echo "Processing $server"
  
  sshpass -p $sshpassword ssh -o StrictHostKeyChecking=no $server << EOF
echo $sudopassword | sudo -S chown frock:lnx-cloud-cidm-admins /opt/forgerock
echo $sudopassword | sudo -S chmod 770 /opt/forgerock
echo $sudopassword | sudo -S mkdir -p /opt/forgerock/tmp
echo $sudopassword | sudo -S chown frock:lnx-cloud-cidm-admins /opt/forgerock/tmp
echo $sudopassword | sudo -S chmod 770 /opt/forgerock/tmp
EOF
done

