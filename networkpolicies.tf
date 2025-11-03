# Default deny all ingress & egress for each namespace
resource "kubernetes_network_policy" "default_deny" {
  for_each = toset(var.namespaces)

  metadata {
    name      = "${each.key}-default-deny"
    namespace = each.key
  }

  spec {
    pod_selector {}
    policy_types = ["Ingress", "Egress"]
  }
}

# Allow app -> backend on TCP port 8080
resource "kubernetes_network_policy" "allow_app_to_backend" {
  metadata {
    name      = "allow-app-to-backend"
    namespace = "backend"
  }

  spec {
    pod_selector {
      match_labels = {
        role = "backend"
      }
    }

    ingress {
      from {
        namespace_selector {
          match_labels = {
            ns_name = "app"
          }
        }
        pod_selector {
          match_labels = {
            role = "app"
          }
        }
      }
      ports {
        port     = 8080
        protocol = "TCP"
      }
    }

    policy_types = ["Ingress"]
  }
}

# Allow egress to DNS (CoreDNS) from all namespaces
resource "kubernetes_network_policy" "allow_dns_egress" {
  for_each = toset(var.namespaces)

  metadata {
    name      = "allow-dns-egress"
    namespace = each.key
  }

  spec {
    pod_selector {}

    egress {
      to {
        namespace_selector {
          match_labels = {
            "kubernetes.io/metadata.name" = "kube-system"
          }
        }
        pod_selector {
          match_labels = {
            k8s-app = "kube-dns"
          }
        }
      }

      ports {
        port     = 53
        protocol = "UDP"
      }
      ports {
        port     = 53
        protocol = "TCP"
      }
    }

    policy_types = ["Egress"]
  }
}
