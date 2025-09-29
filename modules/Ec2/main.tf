data "aws_ami" "latest_amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "instances" {
  count                  = var.instance_count
  ami                    = data.aws_ami.latest_amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_ids[count.index % length(var.subnet_ids)]
  vpc_security_group_ids = [var.security_group_id]
  key_name               = var.key_name
  associate_public_ip_address = var.is_public

  tags = {
    Name        = "${var.instance_name}-${count.index + 1}"
    Environment = var.environment
  }



  provisioner "local-exec" {
    command = "echo '${var.instance_name}-ip${count.index + 1} ${var.is_public ? self.public_ip : self.private_ip}' >> ${path.root}/temp-ips.txt"
  }
}


