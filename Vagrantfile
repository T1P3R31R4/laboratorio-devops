Vagrant.configure("2") do |config|

  config.vm.box = "generic/rocky9"
  config.vm.define "controller" do |controller|

    controller.vm.hostname = "controller"

    controller.vm.synced_folder "src", "/home/vagrant/ci-project/src"
    controller.vm.synced_folder "tests", "/home/vagrant/ci-project/tests"
    controller.vm.network "private_network", ip: "192.168.56.20"
    controller.vm.network "forwarded_port", guest: 9000, host: 9000, host_ip: "127.0.0.1"
    controller.vm.network "forwarded_port", guest: 8080, host: 8080, host_ip: "127.0.0.1"

    controller.vm.provider "virtualbox" do |vb|
      vb.name = "DevOps-Controller"
      vb.memory = 5120
      vb.cpus = 2
    end

    controller.vm.provision "file", source: "keys/ansible_key", destination: "/tmp/ansible_key"
    controller.vm.provision "shell", path: "provision.sh", args: ["controller"]

  end

  config.vm.define "server01" do |server|

    server.vm.hostname = "server01"
    server.vm.network "private_network", ip: "192.168.56.21"

    server.vm.provider "virtualbox" do |vb|
      vb.name = "DevOps-Server01"
      vb.memory = 1024
      vb.cpus = 2
    end

    server.vm.provision "file", source: "keys/ansible_key.pub", destination: "/tmp/ansible_key.pub"
    server.vm.provision "shell", path: "provision.sh", args: ["server"]

  end

end