resource "kubernetes_namespace" "ns" {
  for_each = toset(var.namespaces)

  metadata {
    name = each.key
    labels = {
      managed_by = "terraform"
      ns_name    = each.key
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
