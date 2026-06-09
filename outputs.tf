output "eks_cluster_id" {
  description = "EKS cluster ID"
  value       = aws_eks_cluster.main.id
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "eks_cluster_arn" {
  description = "EKS cluster ARN"
  value       = aws_eks_cluster.main.arn
}

output "node_group_id" {
  description = "Node group ID"
  value       = aws_eks_node_group.main.id
}

output "kubeconfig_path" {
  description = "Path to kubeconfig file"
  value       = local_file.kubeconfig.filename
}

output "nginx_service_endpoint" {
  description = "Nginx LoadBalancer endpoint (wait 2-3 min for DNS)"
  value       = try(kubernetes_service.nginx.status[0].load_balancer[0].ingress[0].hostname, "Pending...")
}

output "eks_summary" {
  description = "EKS cluster summary"
  value = {
    cluster_name      = aws_eks_cluster.main.id
    cluster_version   = aws_eks_cluster.main.version
    node_group_name   = aws_eks_node_group.main.node_group_name
    desired_nodes     = var.node_desired_capacity
    instance_type     = var.node_instance_type
    namespace          = kubernetes_namespace.apps.metadata[0].name
    nginx_deployment  = "2 replicas"
    service_type      = "LoadBalancer"
  }
}