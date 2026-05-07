resourcename=test-cody-resource-group

echo 'Creating a cluster'
# Resource group
az group create \
  --name $resourcename \
  --location westus3

# AKS cluster
az aks create \
  --resource-group $resourcename \
  --name office-aks \
  --location westus3 \
  --node-count 1 \
  --node-vm-size Standard_A4_v2 \
  --vm-set-type VirtualMachineScaleSets \
  --load-balancer-sku standard \
  --network-plugin azure \
  --tier free \
  --generate-ssh-keys \
  --enable-cluster-autoscaler \
  --min-count 1 \
  --max-count 5 \
  --cluster-autoscaler-profile scan-interval=30s,scale-down-unneeded-time=5m,scale-down-delay-after-add=5m \
  --enable-gateway-api

# Fetch kubeconfig
az aks get-credentials \
  --resource-group $resourcename \
  --name office-aks \
  --file ~/.kube/config \
  --overwrite-existing