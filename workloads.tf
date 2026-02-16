resource "google_compute_instance" "cli1" {
  name    = "${var.prefix}-cli1"
  zone    = "${var.region}-b"
  project = var.project_id

  machine_type = "e2-micro"
  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
    }
  }
  network_interface {
    subnetwork = module.cli1.subnets["${var.region}/${var.prefix}-cli1"].id
  }
  tags                    = ["ssh", "cli1"]
  metadata_startup_script = <<EOF
    apt update
    apt install iperf3 -y
  EOF
}

resource "google_compute_instance" "cli2" {
  name    = "${var.prefix}-cli2"
  zone    = "${var.region}-b"
  project = var.project_id

  machine_type = "e2-micro"
  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
    }
  }
  network_interface {
    subnetwork = google_compute_subnetwork.demo["dmz"].id
  }
  tags                    = ["ssh", "cli2"]
  metadata_startup_script = <<EOF
    apt update
    apt install iperf3 -y
    iperf3 -s -D
  EOF
}
