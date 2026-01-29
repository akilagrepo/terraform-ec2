data "aws_ssm_parameter" "al2_ami" {
  name = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"
}

resource "aws_instance" "web_ec2" {
  ami                    = data.aws_ssm_parameter.al2_ami.value
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = "singapore-key-new"

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install httpd -y
    sed -i 's/Listen 80/Listen 8082/' /etc/httpd/conf/httpd.conf
    systemctl restart httpd
    systemctl enable httpd
    echo "<h1>Welcome from Terraform EC2 on port 8082!</h1>" > /var/www/html/index.html
  EOF

  tags = {
    Name = "terraform-ec2"
  }
}
