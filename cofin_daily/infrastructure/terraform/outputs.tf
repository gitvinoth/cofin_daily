# CoFin Daily - Terraform Outputs

output "instance_public_ip" {
  description = "Public IP address of the Kubernetes instance"
  value       = oci_core_instance.cofin_daily_instance.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the Kubernetes instance"
  value       = oci_core_instance.cofin_daily_instance.private_ip
}

output "instance_id" {
  description = "OCID of the compute instance"
  value       = oci_core_instance.cofin_daily_instance.id
}

output "reserved_public_ip" {
  description = "Reserved public IP address"
  value       = oci_core_public_ip.cofin_daily_reserved_ip.ip_address
}

output "vcn_id" {
  description = "OCID of the Virtual Cloud Network"
  value       = oci_core_vcn.cofin_daily_vcn.id
}

output "subnet_id" {
  description = "OCID of the subnet"
  value       = oci_core_subnet.cofin_daily_subnet.id
}

output "ssh_connection_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh ubuntu@${oci_core_instance.cofin_daily_instance.public_ip}"
}

output "kubeconfig_command" {
  description = "Command to retrieve kubeconfig from the instance"
  value       = "scp ubuntu@${oci_core_instance.cofin_daily_instance.public_ip}:/home/ubuntu/.kube/config ~/.kube/config"
}

output "application_url" {
  description = "Application URL (configure DNS first)"
  value       = "https://cofin_daily.yourdomain.com"
}

output "setup_instructions" {
  description = "Next steps after infrastructure deployment"
  value       = <<-EOT
    
    ====================================================
    ✅ CoFin Daily Infrastructure Deployed Successfully!
    ====================================================
    
    Public IP: ${oci_core_instance.cofin_daily_instance.public_ip}
    
    Next Steps:
    
    1. Configure DNS:
       Point your domain to: ${oci_core_instance.cofin_daily_instance.public_ip}
       Example: cofin_daily.yourdomain.com -> ${oci_core_instance.cofin_daily_instance.public_ip}
    
    2. SSH to instance:
       ssh ubuntu@${oci_core_instance.cofin_daily_instance.public_ip}
    
    3. Get kubeconfig:
       scp ubuntu@${oci_core_instance.cofin_daily_instance.public_ip}:/home/ubuntu/.kube/config ~/.kube/config
    
    4. Verify Kubernetes:
       kubectl get nodes
    
    5. Deploy application:
       kubectl apply -f infrastructure/kubernetes/
    
    6. Check deployment:
       kubectl get pods -n cofin_daily
    
    ====================================================
  EOT
}
