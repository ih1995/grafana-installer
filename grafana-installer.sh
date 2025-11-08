#! /bin/bash
# Programming and idea by : Iman Homayouni
# GitLab : http://gitlab.homayouni.info/
# Email : iman@homayouni.info
# Last update : Mon, 27 Oct 2025 17:46:25
# grafana-installer v1.0.1 [main branch]
# ---------------------------------------------------------------------------------------------------- #

# change dir to temp
cd /tmp/

# download check-root-privilege project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/check-root-privilege -b main

# run check-root-privilege script
bash /tmp/check-root-privilege/check-root-privilege.sh &> /dev/null
[ "$?" != "0" ] && echo 'Permission denied. use root user' && exit 1

# download find-os-version project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/find-os-version -b main

# run find-os-version script
bash /tmp/find-os-version/find-os-version.sh | grep -i jammy &> /dev/null
[ "$?" != "0" ] && echo 'Only jammy distribution [Linux Ubuntu 22.04] supported' && exit 1

# update apt-get header
apt-get update

# install some tools
apt-get install -y apt-transport-https net-tools

# remove old key file
rm -rf gpg.key &> /dev/null

# download gpg key file
wget https://packages.grafana.com/gpg.key

# import gpg key file to system
cat gpg.key | apt-key add -

# add grafana mirror to system
echo "deb https://packages.grafana.com/oss/deb stable main" > /etc/apt/sources.list.d/grafana.list

# update apt-get header
apt-get update

# install grafana packages
apt-get install -y grafana

# stop grafana service
systemctl stop grafana-server

# set perm for database
chown grafana:grafana /var/lib/grafana/grafana.db

# generate random password
password=$(head -c8 /dev/random | md5sum | head -c8)

# reset admin password
grafana-cli admin reset-admin-password "$password"

# print password in terminal
echo -e "[>] -------------------------------------------------------- [<]"
echo -e "[>] admin password is : $password"
echo -e "[>] You can access to grafana using : http://0.0.0.0:3000"
echo -e "[>] -------------------------------------------------------- [<]"

# enable and start grafana service
systemctl enable --now grafana-server