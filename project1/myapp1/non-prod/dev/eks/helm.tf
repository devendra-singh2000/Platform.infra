module "aws-cluster-autoscaler" {
  source                  = "git::https://github.com/generic/terraform-aws-eks-generic-chart.git"
  helm_chart_name         = "aws-cluster-autoscaler"
  helm_chart_release_name = "cluster-autoscaler"
  helm_chart_version      = "9.29.3"
  helm_chart_repo         = "https://kubernetes.github.io/autoscaler"
  namespace               = "kube-system"
  settings = {
    "autoDiscovery.clusterName" : local.service_name_prefix
  }
}

module "kube-state-metrics" {
  source                  = "git::https://github.com/generic/terraform-aws-eks-generic-chart.git"
  helm_chart_name         = "kube-state-metrics"
  helm_chart_release_name = "kube-state-metrics"
  helm_chart_version      = "5.11.1"
  helm_chart_repo         = "https://prometheus-community.github.io/helm-charts"
  namespace               = "kube-system"
}

module "metrics-server" {
  source                  = "git::https://github.com/generic/terraform-aws-eks-generic-chart.git"
  helm_chart_name         = "metrics-server"
  helm_chart_release_name = "metrics-server"
  helm_chart_version      = "3.11.0"
  helm_chart_repo         = "https://kubernetes-sigs.github.io/metrics-server/"
  namespace               = "kube-system"
}


module "aws-node-termination-handler" {
  source                  = "git::https://github.com/generic/terraform-aws-eks-generic-chart.git"
  helm_chart_name         = "aws-node-termination-handler"
  helm_chart_release_name = "aws-node-termination-handler"
  helm_chart_version      = "0.21.0"
  helm_chart_repo         = "https://aws.github.io/eks-charts"
  namespace               = "kube-system"
}


module "prometheus-node-exporter" {
  source                  = "git::https://github.com/generic/terraform-aws-eks-generic-chart.git"
  helm_chart_name         = "prometheus-node-exporter"
  helm_chart_release_name = "prometheus-node-exporter"
  helm_chart_version      = "4.22.1"
  helm_chart_repo         = "https://prometheus-community.github.io/helm-charts"
  namespace               = "kube-system"
}

module "aws-load-balancer-controller" {
  source                  = "git::https://github.com/generic/terraform-aws-eks-generic-chart.git"
  helm_chart_name         = "aws-load-balancer-controller"
  helm_chart_release_name = "aws-load-balancer-controller"
  helm_chart_version      = "1.6.0"
  helm_chart_repo         = "https://aws.github.io/eks-charts"
  namespace               = "kube-system"
  settings = {
    "clusterName" : local.service_name_prefix
    "serviceAccount.create" : false
    "serviceAccount.name" : "aws-load-balancer-controller"
  }
}