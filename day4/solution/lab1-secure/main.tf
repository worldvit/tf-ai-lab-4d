module "network" {
  source      = "./modules/network"
  name_prefix = "tfai-d4"
}

module "web" {
  source             = "./modules/web"
  name_prefix        = "tfai-d4"
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids
  extra_tags = {
    Course = "04"
    Day    = "4"
  }
}

output "alb_url" {
  value = "http://${module.web.alb_dns_name}"
}
