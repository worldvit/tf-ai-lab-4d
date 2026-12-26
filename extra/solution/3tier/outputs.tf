output "site_url" {
  value = "https://${var.domain_name}"
}

output "web_alb_dns" {
  value = aws_lb.web.dns_name
}

output "app_alb_dns" {
  value = aws_lb.app.dns_name
}

output "db_address" {
  value = aws_db_instance.main.address
}
