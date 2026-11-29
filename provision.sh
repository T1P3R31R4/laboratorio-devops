#!/usr/bin/env bash

set -euo pipefail

ROLE="${1:-}"

configurar_controller() {
echo "=== Configurando Control Node ==="

echo "Instalando Ansible e Git..."
dnf install -y ansible-core git

echo "Preparando chave SSH..."
install -d -m 700 -o vagrant -g vagrant /home/vagrant/.ssh

install -m 600 -o vagrant -g vagrant \
  /tmp/ansible_key \
  /home/vagrant/.ssh/ansible_key

rm -f /tmp/ansible_key

echo "Control Node configurado!"
}

configurar_server() {
echo "=== Configurando App01 ==="

echo "Garantindo que o SSH esteja ativo..."
systemctl enable --now sshd

echo "Configurando chave publica SSH..."
install -d -m 700 -o vagrant -g vagrant /home/vagrant/.ssh

touch /home/vagrant/.ssh/authorized_keys

if ! grep -qF "$(cat /tmp/ansible_key.pub)" \
  /home/vagrant/.ssh/authorized_keys; then
  cat /tmp/ansible_key.pub \
    >> /home/vagrant/.ssh/authorized_keys
fi

chown vagrant:vagrant /home/vagrant/.ssh/authorized_keys
chmod 600 /home/vagrant/.ssh/authorized_keys

rm -f /tmp/ansible_key.pub

echo "App01 configurada para acesso remoto via SSH!"
}

instalar_sonarqube() {
echo "=== Instalando SonarQube na Control Node ==="
dnf install -y java-21-openjdk-devel wget unzip
if ! id sonarqube &>/dev/null; then
    useradd --system --create-home --shell /bin/bash sonarqube
fi
cd /opt
wget -O sonarqube.zip https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.11.0.134175.zip
unzip -q sonarqube.zip
mv sonarqube-26.11.0.134175 sonarqube
rm -f sonarqube.zip
chown -R sonarqube:sonarqube /opt/sonarqube
cat > /etc/sysctl.d/99-sonarqube.conf <<'EOF'
vm.max_map_count=524288
fs.file-max=131072
EOF
sysctl --system
cat > /etc/systemd/system/sonarqube.service <<'EOF'
[Unit]
Description=SonarQube Community Build
After=network.target

[Service]
Type=forking
User=sonarqube
Group=sonarqube
ExecStart=/opt/sonarqube/bin/linux-x86-64/sonar.sh start
ExecStop=/opt/sonarqube/bin/linux-x86-64/sonar.sh stop
LimitNOFILE=131072
LimitNPROC=8192
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable sonarqube
systemctl start sonarqube

echo "=== Instalacao do SonarQube concluida ==="
}

instalar_sonarscanner() {
echo "=== Instalando SonarScanner CLI ==="

cd /opt

wget -O sonarscanner.zip \
https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-8.0.1.6346-linux-x64.zip

unzip -q sonarscanner.zip

mv sonar-scanner-8.0.1.6346-linux-x64 /opt/sonar-scanner

rm -f sonarscanner.zip

ln -sf /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner

echo "=== SonarScanner instalado ==="

/opt/sonar-scanner/bin/sonar-scanner --version
}

instalar_jenkins() {
echo "=== Instalando Jenkins na Control Node ==="

dnf install -y java-21-openjdk-devel wget fontconfig

echo "Atualizando certificados SSL..."
dnf upgrade -y ca-certificates
update-ca-trust extract

wget -O /etc/yum.repos.d/jenkins.repo \
https://pkg.jenkins.io/rpm-stable/jenkins.repo

rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key

dnf install -y jenkins
systemctl daemon-reload
systemctl enable jenkins
systemctl start jenkins
firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --reload

echo "=== Instalacao do Jenkins concluida ==="
systemctl status jenkins --no-pager
}

case "$ROLE" in
    controller)
        dnf install -y firewalld
        systemctl enable --now firewalld

        configurar_controller

        if [[ ! -x /opt/sonarqube/bin/linux-x86-64/sonar.sh ]]; then
            instalar_sonarqube
        fi

        if [[ ! -x /opt/sonar-scanner/bin/sonar-scanner ]]; then
            instalar_sonarscanner
        fi

        instalar_jenkins

        firewall-cmd --permanent --add-port=9000/tcp
        firewall-cmd --reload

        systemctl enable --now sonarqube
        systemctl enable --now jenkins
        ;;

    server)
        dnf install -y python3 openssh-server
        configurar_server
        ;;

    *)
        echo "Papel invalido: $ROLE"
        exit 1
        ;;
esac

echo "Provisionamento concluido!"
