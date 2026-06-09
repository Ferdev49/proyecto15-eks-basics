# Proyecto 15: EKS Basics

Kubernetes administrado en AWS. Implementación completa de un cluster EKS con node groups, kubeconfig automático, y deployment de aplicación de ejemplo.

## Descripción

Este proyecto demuestra cómo provisionar y gestionar un cluster de Kubernetes en AWS usando EKS (Elastic Kubernetes Service). EKS elimina la complejidad de instalar y mantener el plano de control de Kubernetes, permitiendo enfocarse en desplegar aplicaciones.

La solución incluye:
- **Cluster EKS**: Kubernetes v1.28 completamente administrado
- **Node Group**: 2-4 nodos EC2 t3.medium con auto-scaling
- **VPC Dedicada**: Multi-AZ para alta disponibilidad
- **Kubeconfig**: Generado automáticamente para kubectl
- **Deployment**: Nginx de ejemplo con 2 réplicas
- **Service**: LoadBalancer expone la aplicación públicamente

### Casos de uso

- Aplicaciones containerizadas complejas
- Microservicios con múltiples servicios
- Workloads que requieren orquestación
- Ambientes que necesitan escalado automático

## Arquitectura
```text
┌─────────────────────────────────────────┐
│        AWS Account (us-east-1)          │
└────────┬────────────────────────────────┘
         │
┌────────┴──────────┐
▼                   ▼
┌─────────────────────────────────────┐
│         VPC (10.0.0.0/16)           │
├─────────────┬───────────────────────┤
│  Subnet 1   │   Subnet 2            │
│ (10.0.1/24) │  (10.0.2/24)          │
│  us-east-1a │  us-east-1b           │
└──────┬──────┴────────┬──────────────┘
       │               │
       ▼               ▼
┌──────────────┐  ┌──────────────┐
│  EKS Cluster │  │  EKS Cluster │
│   (Control   │  │   (Control   │
│    Plane)    │  │    Plane)    │
└──────────────┘  └──────────────┘
    │               │
┌───┴───────────────┴───┐
│  Shared Control Plane │
│   (AWS Managed)       │
└───────────┬───────────┘
            │
    ┌───────┴────────┐
    ▼                ▼
┌─────────┐      ┌─────────┐
│ Node 1  │      │ Node 2  │
│ t3.med  │      │ t3.med  │
│ Group:  │      │ Group:  │
│ 2-4     │      │ 2-4     │
└────┬────┘      └────┬────┘
     │                │
     └────────┬───────┘
              │
     ┌────────┴────────┐
     ▼                 ▼
┌────────────────────────┐
│  Kubernetes Namespace  │
│  "apps"                │
└────────┬───────────────┘
         │
    ┌────┴──────┐
    ▼           ▼
┌─────────┐ ┌──────────────┐
│  Nginx  │ │  LoadBalancer│
│  Deploy │ │   Service    │
│  (2     │ │  (Public IP) │
│replicas)│ │              │
└─────────┘ └──────────────┘
```

## Features

- **EKS Managed**: AWS maneja el plano de control (control plane)
- **Multi-AZ**: Nodos distribuidos en 2 zonas de disponibilidad
- **Auto-scaling**: Node group escala entre 2-4 nodos
- **Kubeconfig**: Generado automáticamente (kubeconfig.yaml)
- **Kubernetes Namespace**: Aislamiento de aplicaciones ("apps")
- **Nginx Deployment**: 2 replicas con health checks
- **LoadBalancer Service**: Acceso público automático
- **IAM Roles**: Permisos granulares para cluster y nodos

## Stack

| Componente | Tecnología | Propósito |
|-----------|-----------|----------|
| **Container Orchestration** | AWS EKS | Kubernetes administrado |
| **Control Plane** | AWS Managed | Kubernetes API, etcd, scheduler |
| **Worker Nodes** | EC2 t3.medium | Ejecución de pods |
| **Networking** | VPC, Security Groups | Aislamiento de red |
| **Load Balancing** | AWS NLB/ALB | Exposición de servicios |
| **IaC** | Terraform | Definición reproducible |
| **Config Management** | kubectl | Despliegue de aplicaciones |

## Deployment

### Requisitos
- Terraform ≥ 1.0
- AWS CLI v2 configurado
- kubectl (opcional, para debugging)

### Pasos

```bash
# 1. Inicializar
terraform init

# 2. Ver plan
terraform plan

# 3. Aplicar
terraform apply
# Escribe: yes

# 4. Obtener outputs
terraform output
```

### Tiempo de despliegue
- **Total**: ~10-15 minutos
- Control plane: ~3-5 min
- Node group: ~5-10 min
- Aplicación: ~1-2 min

## Acceso a Kubernetes

### Usar Kubeconfig generado

```bash
export KUBECONFIG=$(pwd)/kubeconfig.yaml

# Ver nodos
kubectl get nodes

# Ver deployments
kubectl get deployments -n apps

# Ver pods
kubectl get pods -n apps

# Ver servicios
kubectl get svc -n apps
```

### Obtener endpoint de Nginx

```bash
# Esperar 2-3 minutos a que DNS se propague
kubectl get svc nginx-lb -n apps -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

# O desde Terraform
terraform output nginx_service_endpoint
```

## Archivos

- `main.tf` - Recursos AWS (VPC, EKS, Node Groups, IAM, Kubernetes)
- `variables.tf` - Variables de configuración
- `outputs.tf` - Outputs (endpoints, kubeconfig, resumen)
- `providers.tf` - Providers (AWS, Kubernetes, Local)
- `terraform.tfvars` - Valores de variables
- `kubeconfig.yaml` - Archivo de configuración de kubectl (generado)

## Configuración

### Cambiar versión de Kubernetes

```hcl
# terraform.tfvars
cluster_version = "1.29"  # Cambiar versión
```

### Escalar nodos

```hcl
# terraform.tfvars
node_desired_capacity = 3  # Cambiar a 3 nodos
node_max_capacity     = 5  # Máximo 5
```

### Cambiar tipo de instancia

```hcl
# terraform.tfvars
node_instance_type = "t3.large"  # Más recursos
```

## Conceptos clave

### EKS vs Self-managed Kubernetes
- **EKS**: AWS maneja control plane, scales automáticamente
- **Self-managed**: Full control pero más responsabilidad

### Node Groups
- Grupos de EC2 instances que ejecutan pods
- Auto-scaling basado en demanda
- Multi-AZ para high availability

### Kubeconfig
- Archivo que kubectl usa para autenticarse
- Contiene endpoint del cluster
- AWS CLI maneja tokens automáticamente (exec plugin)

### Kubernetes Namespace
- Aislamiento lógico de recursos
- "apps" para aplicaciones de usuario
- "kube-system" para componentes de Kubernetes

### LoadBalancer Service
- Expone aplicación públicamente
- AWS crea un Network/Application Load Balancer
- 2-3 minutos para generar DNS público

## Monitoreo

### Ver logs de nodos
```bash
kubectl logs -n apps <pod-name>
```

### Describir pods
```bash
kubectl describe pod <pod-name> -n apps
```

### Ver eventos
```bash
kubectl get events -n apps
```

## Troubleshooting

### Pods en pending
```bash
kubectl describe pod <pod-name> -n apps
# Ver "Events" para razón
```

### LoadBalancer sin IP/DNS
```bash
# Esperar 2-3 minutos
kubectl get svc nginx-lb -n apps -w
```

### Acceso a cluster denegado
```bash
# Regenerar kubeconfig
aws eks update-kubeconfig --name proyecto15 --region us-east-1
```

## Cleanup

```bash
terraform destroy
# Escribe: yes

# Nota: EKS tardará 5-10 min en eliminarse
```

## Próximos pasos

- Desplegar aplicaciones propias
- Configurar autoscaling de pods (HPA)
- Implementar ingress para routing avanzado
- Usar ECR para imágenes privadas
- Implementar RBAC para control de acceso
- Monitorear con CloudWatch o Prometheus

## Referencias

- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [Terraform EKS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)