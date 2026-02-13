terraform {

  required_providers {

    aws = {

      source  = "hashicorp/aws"

      version = "~> 5.0"

    }

  }

}



provider "aws" {
  region = "ap-south-1"
}

resource "aws_security_group" "ssh_sg" {
  name        = "allow-ssh"
  description = "Allow SSH Access"

  ingress {

    description = "SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]

  }

}

resource "aws_instance" "cpu_ec2" {
  ami  = "ami-053b12d3152c0cc71"
  instance_type = "t3.micro"
  vpc_security_group_ids = [aws_security_group.ssh_sg.id]
  tags = {

    Name = "Ubuntu-SSH-Stress-EC2"

  }
  user_data = <<-EOF

              #!/bin/bash

              apt update -y

              apt install stress -y

              EOF

}
resource "aws_cloudwatch_dashboard" "cpu_dashboard" {
  dashboard_name = "CPU-Stress-Dashboard"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        width  = 12
        height = 6
        properties = {
          title   = "CPU Utilization Line Graph"
          region  = "ap-south-1"
          view    = "timeSeries"
          stacked = false
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.cpu_ec2.id]

          ]
          period = 300
          stat   = "Average"
          yAxis = {
            left = {
              min = 0
              max = 100
            }

          }

        }

      }

    ]

  })

}


