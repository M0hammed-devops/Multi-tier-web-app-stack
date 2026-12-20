Vagrant.configure("2") do |config|
  config.vm.box_check_update = false

  # ---------------------------------------------------------
  # Runs on EVERY VM: lets the machines find each other by name
  # (the grep guard stops duplicate lines on re-provision)
  # ---------------------------------------------------------
  config.vm.provision "shell", inline: <<-SHELL
    if ! grep -q "web01" /etc/hosts; then
      cat >> /etc/hosts <<EOF
192.168.56.11 web01
192.168.56.12 app01
192.168.56.13 rmq01
192.168.56.14 mc01
192.168.56.15 db01
EOF
    fi
  SHELL

  # ---------------------------------------------------------
  # Defined in startup order: backends first, front door last
  # ---------------------------------------------------------

  # DB01 - MariaDB
  config.vm.define "db01" do |db01|
    db01.vm.box = "eurolinux-vagrant/centos-stream-9"
    db01.vm.hostname = "db01"
    db01.vm.network "private_network", ip: "192.168.56.15"
    db01.vm.provider "virtualbox" do |vb|
      vb.memory = "600"
    end
    db01.vm.provision "shell", path: "scripts/mysql.sh"
  end

  # MC01 - Memcached
  config.vm.define "mc01" do |mc01|
    mc01.vm.box = "eurolinux-vagrant/centos-stream-9"
    mc01.vm.hostname = "mc01"
    mc01.vm.network "private_network", ip: "192.168.56.14"
    mc01.vm.provider "virtualbox" do |vb|
      vb.memory = "600"
    end
    mc01.vm.provision "shell", path: "scripts/memcache.sh"
  end

  # RMQ01 - RabbitMQ
  config.vm.define "rmq01" do |rmq01|
    rmq01.vm.box = "eurolinux-vagrant/centos-stream-9"
    rmq01.vm.hostname = "rmq01"
    rmq01.vm.network "private_network", ip: "192.168.56.13"
    rmq01.vm.provider "virtualbox" do |vb|
      vb.memory = "600"
    end
    rmq01.vm.provision "shell", path: "scripts/rabbitmq.sh"
  end

  # APP01 - Tomcat
  config.vm.define "app01" do |app01|
    app01.vm.box = "ubuntu/jammy64"
    app01.vm.hostname = "app01"
    app01.vm.network "private_network", ip: "192.168.56.12"
    app01.vm.provider "virtualbox" do |vb|
      vb.memory = "1024"
    end
    app01.vm.provision "shell", path: "scripts/tomcat.sh"
  end

  # WEB01 - Nginx
  config.vm.define "web01" do |web01|
    web01.vm.box = "ubuntu/jammy64"
    web01.vm.hostname = "web01"
    web01.vm.network "private_network", ip: "192.168.56.11"
    web01.vm.provider "virtualbox" do |vb|
      vb.memory = "800"
      vb.gui = false
    end
    web01.vm.provision "shell", path: "scripts/nginx.sh"
  end
end