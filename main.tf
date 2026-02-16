provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}


module "fgt_ha" {
  #source = "./modules/terraform-google-fgt-ha-ap-lb"
  source = "git::github.com/40net-cloud/terraform-google-fgt-ha-ap-lb"

  prefix = var.prefix
  region = var.region
  zones  = ["${var.region}-b", "${var.region}-c"]
  image = {
    license = "byol"
    version = "7.2.10"
  }
  flex_tokens = [for serial in local.flex_serials : fortiflexvm_entitlements_vm_token.fgts[serial].token]
  labels = {
    owner : "bmoczulski"
    project : "knock94829"
  }
  frontends = ["app1"]
  subnets = [
    "${var.prefix}-sb-ext",
    "${var.prefix}-sb-fgcp",
    "${var.prefix}-sb-int",
    "${var.prefix}-sb-dmz"
  ]
  service_account = var.service_account
  oslogin_enable  = false
  mgmt_port       = "port2"
  ha_port         = "port2"

  fgt_config = <<EOF
    config router static
      edit 0
        set dst 192.168.1.0/24
        set gateway ${google_compute_subnetwork.demo["int"].gateway_address}
        set device port3
        set comment "CLI1 workloads"
      next
    end

    config firewall address
      edit "demo-cli1"
        set type dynamic
        set sdn "gcp"
        set filter "Tag=cli1"
      next
      edit "demo-cli2"
        set type dynamic
        set sdn "gcp"
        set filter "Tag=cli2"
      next
    end

    config firewall service custom
      edit "iperf3"
        set tcp-portrange 5201
      next
    end

    config firewall policy
    edit 0
        set name "cli1-to-cli2"
        set srcintf "port3"
        set dstintf "port4"
        set action accept
        set srcaddr "demo-cli1"
        set dstaddr "demo-cli2"
        set schedule "always"
        set service "iperf3" "SSH"
        set logtraffic all
    next
    edit 0
        set name "clients-out"
        set srcintf "any"
        set dstintf "port1"
        set action accept
        set srcaddr "demo-cli1" "demo-cli2"
        set dstaddr "all"
        set schedule "always"
        set service "ALL"
        set utm-status enable
        set av-profile "default"
        set application-list "default"
        set logtraffic all
        set nat enable
    next
    end

    config system admin
      edit admin
        config gui-dashboard
          edit 101
            set name Throughput
            set vdom root
            config widget
            edit 1
                set type tr-history
                set width 2
                set height 1
                set interface "port3"
            next
            edit 2
                set type tr-history
                set x-pos 1
                set width 2
                set height 1
                set interface "port4"
            end
          next
        end
      next
    end
  EOF

  depends_on = [
    google_compute_subnetwork.demo
  ]
}
