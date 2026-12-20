#!/bin/bash

export DEBIAN_FRONTEND=noninteractive
apt update
apt install -y openjdk-17-jdk git maven wget unzip

cd /tmp
if [ -f /vagrant/apache-tomcat-10.0.27.tar.gz ]; then
  cp /vagrant/apache-tomcat-10.0.27.tar.gz /tmp/
else
  wget --tries=5 --timeout=30 https://archive.apache.org/dist/tomcat/tomcat-10/v10.0.27/bin/apache-tomcat-10.0.27.tar.gz
fi
tar xzf apache-tomcat-10.0.27.tar.gz

id tomcat &>/dev/null || useradd --home-dir /usr/local/tomcat10 --shell /sbin/nologin tomcat
rm -rf /usr/local/tomcat10
mkdir -p /usr/local/tomcat10
cp -r /tmp/apache-tomcat-10.0.27/* /usr/local/tomcat10/
chown -R tomcat:tomcat /usr/local/tomcat10

cat > /etc/systemd/system/tomcat.service <<EOF
[Unit]
Description=Tomcat
After=network.target

[Service]
User=tomcat
Group=tomcat
WorkingDirectory=/usr/local/tomcat10
Environment=JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
Environment=CATALINA_HOME=/usr/local/tomcat10
Environment=CATALINA_BASE=/usr/local/tomcat10
ExecStart=/usr/local/tomcat10/bin/catalina.sh run
ExecStop=/usr/local/tomcat10/bin/shutdown.sh
RestartSec=10
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable tomcat

rm -rf /tmp/vprofile-project
git clone -b local https://github.com/hkhcoder/vprofile-project.git /tmp/vprofile-project
cd /tmp/vprofile-project

sed -i 's/^jdbc.password=.*/jdbc.password=512227/' src/main/resources/application.properties

export MAVEN_OPTS="-Xmx512m"
mvn install -DskipTests

systemctl stop tomcat
rm -rf /usr/local/tomcat10/webapps/ROOT*
cp target/vprofile-v2.war /usr/local/tomcat10/webapps/ROOT.war
chown tomcat:tomcat /usr/local/tomcat10/webapps/ROOT.war
systemctl start tomcat