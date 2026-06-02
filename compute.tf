data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

resource "aws_launch_template" "blue_template" {
  name_prefix   = "cmtr-ouv17nh6-blue-template"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  vpc_security_group_ids = [
    data.aws_security_group.ssh.id,
    data.aws_security_group.http.id
  ]

  user_data = base64encode(<<-EOF
#!/bin/bash
dnf update -y
dnf install -y httpd

systemctl enable httpd
systemctl start httpd

echo "<h1>Blue Environment</h1>" > /var/www/html/index.html
EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "blue-instance"
    }
  }
}

resource "aws_launch_template" "green_template" {
  name_prefix   = "cmtr-ouv17nh6-green-template"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  vpc_security_group_ids = [
    data.aws_security_group.ssh.id,
    data.aws_security_group.http.id
  ]

  user_data = base64encode(<<-EOF
#!/bin/bash
dnf update -y
dnf install -y httpd

systemctl enable httpd
systemctl start httpd

echo "<h1>Green Environment</h1>" > /var/www/html/index.html
EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "green-instance"
    }
  }
}

resource "aws_autoscaling_group" "blue_asg" {
  name             = "cmtr-ouv17nh6-blue-asg"
  desired_capacity = 1
  max_size         = 1
  min_size         = 1

  vpc_zone_identifier = [
    data.aws_subnet.subnet1.id,
    data.aws_subnet.subnet2.id
  ]

  target_group_arns = [
    aws_lb_target_group.blue_tg.arn
  ]

  launch_template {
    id      = aws_launch_template.blue_template.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_group" "green_asg" {
  name             = "cmtr-ouv17nh6-green-asg"
  desired_capacity = 1
  max_size         = 1
  min_size         = 1

  vpc_zone_identifier = [
    data.aws_subnet.subnet1.id,
    data.aws_subnet.subnet2.id
  ]

  target_group_arns = [
    aws_lb_target_group.green_tg.arn
  ]

  launch_template {
    id      = aws_launch_template.green_template.id
    version = "$Latest"
  }
}