variable "kubeconfig_path" {
  description = "Path to kubeconfig file"
  type        = string
  default     = "~/.kube/config"
}

variable "namespaces" {
  description = "Namespaces where baseline NetworkPolicy will be applied"
  type        = list(string)
  default     = ["app", "backend", "paymonitoring"]
}
