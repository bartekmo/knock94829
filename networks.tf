locals {
  network_names = [
    "ext",
    "fgcp",
    "int",
    "dmz"
    #    "hasync",
    #    "mgmt"
  ]

  cidrs = {
    ext  = "172.20.0.0/24"
    int  = "172.20.1.0/24"
    dmz  = "10.156.0.0/24"
    fgcp = "172.20.2.0/24"
    #    hasync = "172.20.2.0/24"
    #    mgmt = "172.20.3.0/24"
  }
}

#prepare the networks
resource "google_compute_network" "demo" {
  for_each = toset(local.network_names)

  name                    = "${var.prefix}-vpc-${each.value}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "demo" {
  for_each = toset(local.network_names)

  name          = "${var.prefix}-sb-${each.value}"
  region        = var.region
  network       = google_compute_network.demo[each.value].self_link
  ip_cidr_range = local.cidrs[each.value]
}

module "cli1" {
  source  = "terraform-google-modules/network/google"
  version = "~> 10.0"

  project_id                             = var.project_id
  network_name                           = "${var.prefix}-cli1"
  routing_mode                           = "GLOBAL"
  delete_default_internet_gateway_routes = true

  subnets = [{
    subnet_name   = "${var.prefix}-cli1"
    subnet_ip     = "192.168.1.0/24"
    subnet_region = var.region
  }]

  ingress_rules = [{
    name          = "${var.prefix}cli1-iap-ssh"
    source_ranges = ["0.0.0.0/0", "35.235.240.0/20"]
    allow = [{
      protocol = "tcp"
      ports    = ["22"]
    }]
  }]
}

resource "google_compute_network_peering" "cli1-int" {
  name                 = "${var.prefix}-peer-cli1-int"
  network              = module.cli1.network_id
  peer_network         = google_compute_network.demo["int"].id
  import_custom_routes = true
}

resource "google_compute_network_peering" "int-cli1" {
  name                 = "${var.prefix}-peer-int-cli1"
  network              = google_compute_network.demo["int"].id
  peer_network         = module.cli1.network_id
  export_custom_routes = true
}
