# Security Group for SSH + outbound
resource "aws_security_group" "ansible_sg" {
  name        = "ansible-sg"
  description = "Allow SSH and all outbound"
  vpc_id      = "vpc-07b28c38eeccdd8c1" # replace with your VPC ID

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict to your IP for security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Upload public key to AWS
resource "aws_key_pair" "ansible_key" {
  key_name   = var.key_name
  public_key = file("${var.key_name}.pub")
}

# INVENTORY FILE
resource "local_file" "ansible_inventory" {
  content = templatefile("./templates/hosts.tpl", {
    keyfile       = var.key_name
    controller_ip = aws_instance.ansible_controller.public_ip
    demoservers   = aws_instance.ansible_nodes.*.public_ip
  })
  filename = "./ansible/hosts.cfg"
}

# CONTROLLER
resource "aws_instance" "ansible_controller" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.ansible_key.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.ansible_sg.id]

  user_data = <<-EOF
     #!/bin/bash
     sudo apt update
     sudo apt install -y ansible
  EOF

  depends_on = [
     aws_instance.ansible_nodes
  ]

  tags = {
    Name = "ANSIBLE CONTROLLER"
  }

  # Connection applies to all provisioners
  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("${var.key_name}")
    host        = self.public_ip
  }


  provisioner "file" {
    source      = "./${var.key_name}"
    destination = "/home/ubuntu/${var.key_name}.pem"
  }

  provisioner "remote-exec" {
    inline = ["chmod 400 /home/ubuntu/${var.key_name}.pem"]
  }

  # ✅ Create ansible.cfg automatically
  provisioner "remote-exec" {
    inline = [
      "echo '[defaults]' > /home/ubuntu/.ansible.cfg",
      "echo 'host_key_checking = False' >> /home/ubuntu/.ansible.cfg"
    ]
  }

  timeouts {
    create = "10m"
  }
}

# WORKER NODES
resource "aws_instance" "ansible_nodes" {
  count                       = var.server_count
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.ansible_key.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.ansible_sg.id]

  user_data = <<-EOF
     #!/bin/bash
     sudo apt update
     sudo apt install -y python3
  EOF

  tags = {
    Name = "ANSIBLE TARGET NODE-${count.index}"
  }
}

# Copy inventory file AFTER it's generated
resource "null_resource" "copy_inventory" {
  depends_on = [local_file.ansible_inventory, aws_instance.ansible_controller]

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("${var.key_name}")
    host        = aws_instance.ansible_controller.public_ip
  }

  provisioner "file" {
    source      = "./ansible/hosts.cfg"
    destination = "/home/ubuntu/hosts.cfg"
  }
}
