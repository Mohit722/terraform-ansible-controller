[controller]
${controller_ip} ansible_user=ubuntu ansible_ssh_private_key_file=/home/ubuntu/${keyfile}.pem

[nodes]
%{ for ip in demoservers ~}
${ip} ansible_user=ubuntu ansible_ssh_private_key_file=/home/ubuntu/${keyfile}.pem
%{ endfor ~}

